# interactive_mustang_part.gd
# OPRAVA: Skript nyní dědí ze StaticBody3D, aby odpovídal typu uzlu ve scéně.
extends StaticBody3D

# Unikátní identifikátor pro tuto část (např. "hood", "trunk", "door_front_left").
@export var part_id: String = ""

# Pokud je true, tato část (typicky dveře) spustí mechaniku vstupu/výstupu.
@export var can_be_used_to_enter: bool = false

# Reference na hlavní ovladač vozidla, nastaví se automaticky při startu.
var vehicle_controller: VehicleBody3D = null


func _ready():
	# Zavoláme novou funkci, která bezpečně najde ovladač vozidla.
	vehicle_controller = find_vehicle_controller()
	if not is_instance_valid(vehicle_controller):
		push_error("Chyba: Skript na '%s' nenalezl rodičovský uzel typu VehicleBody3D!" % self.name)


# NOVÁ FUNKCE: Prochází strom scény směrem nahoru, dokud nenajde uzel s ovladačem.
func find_vehicle_controller() -> VehicleBody3D:
	var current_node = self.get_parent()
	while is_instance_valid(current_node):
		if current_node is VehicleBody3D:
			return current_node
		current_node = current_node.get_parent()
	return null


# Univerzální metoda volaná hráčovým RayCastem.
func interact(who_interacted):
	# Zkontrolujeme, zda máme platnou referenci na ovladač.
	if not is_instance_valid(vehicle_controller):
		print("Chyba: Ovladač vozidla nebyl nalezen nebo není platný!")
		return
	
	# Pokud tato část slouží pro vstup, zavoláme metodu pro interakci s hráčem.
	if can_be_used_to_enter:
		vehicle_controller.player_interaction(who_interacted)
	# Jinak se jedná o standardní otevíratelnou část.
	else:
		vehicle_controller.toggle_part_by_id(part_id)
