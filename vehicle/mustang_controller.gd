extends VehicleBody3D
# Tento skript je připojen k uzlu VehicleBody3D a zajišťuje řízení, interakci a animace.

# --- Konfigurace vozidla ---
@export var engine_power: float = 200.0
@export var max_steering_angle: float = 30.0

# --- Odkazy na uzly ---
@onready var wheel_front_left: VehicleWheel3D = $WheelFrontLeft
@onready var wheel_front_right: VehicleWheel3D = $WheelFrontRight
@onready var wheel_rear_left: VehicleWheel3D = $WheelRearLeft
@onready var wheel_rear_right: VehicleWheel3D = $WheelRearRight
@onready var vehicle_camera: Camera3D = $VehicleCamera
@onready var player_exit_point: Marker3D = $PlayerExitPoint
@onready var animation_player: AnimationPlayer = $MUSTANG_render/AnimationPlayer

# --- Interní proměnné ---
var player_in_car: CharacterBody3D = null  # Bez pevné vazby na globální třídu Player

# Stavy animací pro kapotu a kufr
var is_hood_open: bool = false
var is_trunk_open: bool = false

func _physics_process(delta: float) -> void:
	# Pokud v autě nesedí žádný hráč, neděláme nic (vynulujeme síly)
	if not is_instance_valid(player_in_car):
		steering = 0.0
		engine_force = 0.0
		return

	# Získání vstupu z hráče, pokud má metodu; jinak fallback na Input Map
	var control_input: Vector2 = Vector2.ZERO
	if player_in_car.has_method("get_vehicle_controls"):
		control_input = player_in_car.call("get_vehicle_controls") as Vector2
	else:
		var steer: float = 0.0
		steer -= 1.0 if Input.is_action_pressed("steer_left") else 0.0
		steer += 1.0 if Input.is_action_pressed("steer_right") else 0.0
		var throttle: float = 0.0
		throttle += 1.0 if Input.is_action_pressed("gas") else 0.0
		throttle -= 1.0 if Input.is_action_pressed("brake") else 0.0
		control_input = Vector2(steer, throttle)

	var steer_input: float = control_input.x
	var engine_input: float = control_input.y

	# Aplikace vstupu
	steering = lerp(steering, steer_input * deg_to_rad(max_steering_angle), 5.0 * delta)
	engine_force = engine_input * engine_power

# --- Interakce s vozidlem (vstup/výstup) ---

# Voláno z interaktivních částí (např. dveře)
func player_interaction(player_node: CharacterBody3D) -> void:
	if not is_instance_valid(player_in_car):
		# Vstup do vozidla
		player_in_car = player_node
		if player_in_car.has_method("enter_vehicle"):
			player_in_car.call("enter_vehicle", self)
		if is_instance_valid(vehicle_camera):
			vehicle_camera.make_current()
		# Signál pro HUD, pokud hráč emituje
		if player_in_car.has_signal("entered_vehicle"):
			player_in_car.emit_signal("entered_vehicle", self)
		print("INFO [mustang_controller.gd]: Hráč vstoupil do vozidla.")
	else:
		# Výstup z vozidla
		var exit_pos: Vector3 = player_exit_point.global_transform.origin if is_instance_valid(player_exit_point) else global_transform.origin + Vector3(0, 1, -2)
		var exit_rot: Vector3 = player_exit_point.global_transform.basis.get_euler() if is_instance_valid(player_exit_point) else Vector3.ZERO
		if player_in_car.has_method("exit_vehicle"):
			player_in_car.call("exit_vehicle", exit_pos, exit_rot)
		# Signál pro HUD, pokud hráč emituje
		if player_in_car.has_signal("exited_vehicle"):
			player_in_car.emit_signal("exited_vehicle", player_in_car)
		player_in_car = null
		print("INFO [mustang_controller.gd]: Hráč opustil vozidlo.")

# --- Animace částí karoserie (kapota/kufr) ---

func toggle_part_by_id(part_id: String) -> void:
	if not is_instance_valid(animation_player):
		printerr("CHYBA [mustang_controller.gd]: AnimationPlayer nenalezen!")
		return

	match part_id:
		"hood":
			if is_hood_open:
				animation_player.play_backwards("hood_open")
			else:
				animation_player.play("hood_open")
			is_hood_open = not is_hood_open
			print("INFO [mustang_controller.gd]: Kapota (hood) přepnuta.")
		"trunk":
			if is_trunk_open:
				animation_player.play_backwards("Open_Trunk")
			else:
				animation_player.play("Open_Trunk")
			is_trunk_open = not is_trunk_open
			print("INFO [mustang_controller.gd]: Kufr (trunk) přepnut.")
		_:
			print("VAROVÁNÍ [mustang_controller.gd]: Neznámý part_id: ", part_id)
