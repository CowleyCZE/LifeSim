# Filename: skoda_105l_primitive.gd
extends Node3D # Pokud auto není VehicleBody3D, Node3D je v pořádku.
				# Pokud by mělo mít vlastní fyziku jízdy, bylo by VehicleBody3D.

# Exportované proměnné
@export_group("Part Angles")
@export var door_open_angle_y: float = deg_to_rad(60.0)  # Úhel otevření dveří (y osa)
@export var hood_open_angle_x: float = deg_to_rad(45.0)  # Úhel otevření kapoty (x osa)
@export var trunk_open_angle_x: float = deg_to_rad(45.0)  # Úhel otevření kufru (x osa)
@export var fuel_cap_open_angle_y: float = deg_to_rad(30.0)  # Úhel otevření víčka nádrže (y osa)

@export_group("Animation")
@export var rotation_speed: float = 5.0  # Rychlost otáčení částí (radiány/s)

# Odkazy na PIVOT uzly, které se budou otáčet
@onready var door_fl_pivot: Node3D = $Visuals/DoorFL_Pivot
@onready var door_fr_pivot: Node3D = $Visuals/DoorFR_Pivot
@onready var door_rl_pivot: Node3D = $Visuals/DoorRL_Pivot
@onready var door_rr_pivot: Node3D = $Visuals/DoorRR_Pivot
@onready var hood_pivot: Node3D = $Visuals/Hood_Pivot
@onready var trunk_pivot: Node3D = $Visuals/Trunk_Pivot
@onready var fuel_cap_pivot: Node3D = $Visuals/FuelCap_Pivot

# Odkaz na EnterArea pro detekci přítomnosti hráče pro nastupování
@onready var enter_detection_area: Area3D = $EnterArea

# Proměnné
var player_in_range: bool = false # True, pokud je hráč uvnitř enter_detection_area
# var player_node: Node = null # Uzel hráče, pokud je v dosahu (nastavuje se v _on_area_body_entered)
							   # Není nutně potřeba zde, pokud interact() dostává hráče jako parametr

# Slovníky pro správu stavů a rotací částí vozidla
# Klíče jsou logická ID částí (např. "DoorFL", "Hood") definovaná v Interactable_part.gd
var part_data: Dictionary = {}          # Data o částech (uzel pivotu, úhel otevření, osa, inverze)
var part_states: Dictionary = {}        # Stav otevření částí (true = otevřeno, false = zavřeno)
var target_rotations: Dictionary = {}   # Cílové rotace částí (Eulerovy úhly)
var current_rotations: Dictionary = {}  # Aktuální rotace částí (Eulerovy úhly)
var initial_rotations: Dictionary = {}  # Počáteční (zavřené) rotace částí (Eulerovy úhly)


func _ready() -> void:
	print("DEBUG [skoda_105l_primitive.gd] _ready: Inicializace vozidla Škoda 105L.")
	add_to_group("vehicle") # Přidání do skupiny pro snadnější identifikaci, např. hráčem

	# Nejprve naplnit part_data, aby ostatní části _ready mohly pracovat s daty
	_initialize_part_data()

	# Kontrola detekční oblasti pro nastupování
	if is_instance_valid(enter_detection_area):
		enter_detection_area.body_entered.connect(_on_enter_area_body_entered)
		enter_detection_area.body_exited.connect(_on_enter_area_body_exited)
		# Ujistěte se, že collision_mask enter_detection_area je nastavena v editoru tak,
		# aby detekovala hráče (např. vrstvu, na které je hráč).
		print("INFO [skoda_105l_primitive.gd]: Detekční oblast pro nastupování ($EnterArea) nastavena.")
	else:
		printerr("CHYBA [skoda_105l_primitive.gd]: $EnterArea nenalezena nebo není platná!")

	# Inicializace stavů a rotací pro každou část
	for part_id in part_data.keys():
		var data = part_data.get(part_id)
		if data and data.has("node"):
			var pivot_node: Node3D = data.node
			if is_instance_valid(pivot_node):
				part_states[part_id] = false # Všechny části začínají zavřené
				initial_rotations[part_id] = pivot_node.rotation # Uložit počáteční (zavřenou) rotaci
				current_rotations[part_id] = pivot_node.rotation
				target_rotations[part_id] = pivot_node.rotation # Cílová rotace je na začátku aktuální
				print("INFO [skoda_105l_primitive.gd]: Část '%s' inicializována, pivot: %s" % [part_id, pivot_node.name])
			else:
				printerr("CHYBA [skoda_105l_primitive.gd]: Pivot uzel pro část '%s' definovaný v part_data není platný!" % part_id)
		else:
			printerr("CHYBA [skoda_105l_primitive.gd]: Chybí data nebo uzel pro část '%s' v part_data po inicializaci." % part_id)


func _initialize_part_data() -> void:
	"""Naplní slovník part_data informacemi o jednotlivých částech vozidla."""
	part_data = {
		# Klíč (např. "DoorFL") se musí shodovat s 'part_id' nastaveným v Interactable_part.gd
		"DoorFL":  {"node": door_fl_pivot,  "open_angle": door_open_angle_y, "axis": Vector3.UP, "is_inverted": false},
		"DoorFR":  {"node": door_fr_pivot,  "open_angle": door_open_angle_y, "axis": Vector3.UP, "is_inverted": true}, # Pravé dveře se otáčejí opačně
		"DoorRL":  {"node": door_rl_pivot,  "open_angle": door_open_angle_y, "axis": Vector3.UP, "is_inverted": false},
		"DoorRR":  {"node": door_rr_pivot,  "open_angle": door_open_angle_y, "axis": Vector3.UP, "is_inverted": true}, # Pravé dveře se otáčejí opačně
		"Hood":    {"node": hood_pivot,     "open_angle": hood_open_angle_x, "axis": Vector3.RIGHT, "is_inverted": false}, # Otáčení kolem osy X
		"Trunk":   {"node": trunk_pivot,    "open_angle": trunk_open_angle_x, "axis": Vector3.RIGHT, "is_inverted": false}, # Otáčení kolem osy X
		"FuelCap": {"node": fuel_cap_pivot, "open_angle": fuel_cap_open_angle_y, "axis": Vector3.UP, "is_inverted": false}
	}

	# Ověření, že všechny pivoty byly správně načteny a přiřazeny
	for part_id in part_data.keys():
		var pivot_node_check = part_data[part_id].get("node", null)
		if not is_instance_valid(pivot_node_check):
			printerr("CHYBA [skoda_105l_primitive.gd]: Pivot uzel pro '%s' nebyl správně načten nebo přiřazen v _initialize_part_data! Zkontrolujte @onready var a cesty." % part_id)
		# else:
			# print("DEBUG [skoda_105l_primitive.gd]: Pivot pro '%s' je '%s'" % [part_id, pivot_node_check.name])


func _physics_process(delta: float) -> void:
	# Interpolace rotace částí
	for part_id in part_data.keys():
		var data = part_data.get(part_id)
		if data and data.has("node") and is_instance_valid(data.node) and \
		   current_rotations.has(part_id) and target_rotations.has(part_id):
			
			var part_pivot_node: Node3D = data.node
			var current_rot_val: Vector3 = current_rotations[part_id]
			var target_rot_val: Vector3 = target_rotations[part_id]

			# Lerp Eulerových úhlů může někdy způsobit problémy s gimbal lockem nebo neočekávaným chováním
			# při přechodu přes 180/-180 stupňů. Pro jednoduché otevírání by to mělo být v pořádku.
			# Pro složitější rotace zvažte použití Quaternion.slerp().
			if not current_rot_val.is_equal_approx(target_rot_val):
				current_rotations[part_id] = current_rot_val.lerp(target_rot_val, rotation_speed * delta)
				part_pivot_node.rotation = current_rotations[part_id]


func _on_enter_area_body_entered(body: Node) -> void:
	if body.is_in_group("player"):
		player_in_range = true
		# player_node = body # Uložíme referenci na hráče, pokud by byla potřeba
		print("DEBUG [skoda_105l_primitive.gd]: Hráč '%s' vstoupil do detekční oblasti vozidla ($EnterArea)." % body.name)


func _on_enter_area_body_exited(body: Node) -> void:
	if body.is_in_group("player"):
		player_in_range = false
		# player_node = null
		print("DEBUG [skoda_105l_primitive.gd]: Hráč '%s' opustil detekční oblast vozidla ($EnterArea)." % body.name)


# Tuto metodu volá hráč (jeho skript player.gd), když jeho interaction_raycast
# zasáhne hlavní CollisionShape3D tohoto auta.
func interact(interacting_player_node: Node) -> void:
	if not is_instance_valid(interacting_player_node) or not interacting_player_node.is_in_group("player"):
		printerr("[skoda_105l_primitive.gd] Interact voláno ne-hráčem nebo null uzlem.")
		return

	# Hráč musí být také v dosahu $EnterArea pro nastoupení
	if not player_in_range:
		print("INFO [skoda_105l_primitive.gd]: Hráč se pokusil nastoupit, ale není dostatečně blízko (mimo $EnterArea).")
		# Zde můžete přidat zpětnou vazbu hráči, např. zprávu na HUD "Get closer to enter"
		return

	if interacting_player_node.has_method("enter_vehicle"):
		# 'self' je tento uzel auta (Skoda105IPrimitive)
		interacting_player_node.enter_vehicle(self)
		print("INFO [skoda_105l_primitive.gd]: Hráč '%s' nastupuje do vozidla." % interacting_player_node.name)
	else:
		printerr("CHYBA [skoda_105l_primitive.gd]: Hráč '%s' nemá metodu 'enter_vehicle'!" % interacting_player_node.name)


# Tuto metodu volá skript Interactable_part.gd, který je na jednotlivých interaktivních částech auta.
func toggle_part(part_id: StringName) -> void:
	if not part_data.has(part_id):
		printerr("CHYBA [skoda_105l_primitive.gd]: Neznámá část ID '%s' při pokusu o přepnutí." % part_id)
		return

	var data = part_data[part_id]
	var part_pivot_node: Node3D = data.node # Toto je PIVOT uzel pro danou část
	
	if not is_instance_valid(part_pivot_node):
		printerr("CHYBA [skoda_105l_primitive.gd]: Pivot uzel pro část '%s' není platný v toggle_part." % part_id)
		return
	
	# Zkontrolujte, zda pro part_id existují záznamy ve slovnících stavů
	if not part_states.has(part_id) or \
	   not initial_rotations.has(part_id) or \
	   not target_rotations.has(part_id):
		printerr("CHYBA [skoda_105l_primitive.gd]: Chybí data o stavu, počáteční nebo cílové rotaci pro část '%s'." % part_id)
		return

	var is_currently_open: bool = part_states[part_id]
	var new_state_is_open: bool = not is_currently_open
	part_states[part_id] = new_state_is_open

	var closed_rotation_euler: Vector3 = initial_rotations[part_id]
	var new_target_rotation_euler: Vector3 = closed_rotation_euler # Výchozí cíl je zavřený stav

	if new_state_is_open:
		# Vypočítat otevřenou rotaci na základě zavřené rotace a specifikací části
		var open_angle_value: float = data.open_angle
		if data.is_inverted:
			open_angle_value = -open_angle_value
		
		var open_rotation_temp_euler: Vector3 = closed_rotation_euler # Vytvořit kopii pro modifikaci
		
		# Aplikovat rotaci na správnou osu
		match data.axis:
			Vector3.UP: # Otáčení kolem osy Y
				open_rotation_temp_euler.y += open_angle_value
			Vector3.RIGHT: # Otáčení kolem osy X
				open_rotation_temp_euler.x += open_angle_value
			Vector3.FORWARD: # Otáčení kolem osy Z (příklad, pokud by bylo potřeba)
				open_rotation_temp_euler.z += open_angle_value
			_:
				printerr("CHYBA [skoda_105l_primitive.gd]: Neznámá osa rotace pro část '%s'." % part_id)
				# V tomto případě se vrátíme k zavřené rotaci, aby se nic nerozbilo
				part_states[part_id] = false # Vrať stav na zavřeno
				new_target_rotation_euler = closed_rotation_euler
				target_rotations[part_id] = new_target_rotation_euler
				return

		new_target_rotation_euler = open_rotation_temp_euler
	
	target_rotations[part_id] = new_target_rotation_euler
	print("INFO [skoda_105l_primitive.gd]: Část '%s' přepnuta. Nový stav: %s. Cílová rotace: %s" % [part_id, "OTEVŘENO" if new_state_is_open else "ZAVŘENO", new_target_rotation_euler])
