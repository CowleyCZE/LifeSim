# Filename: interactable_part.gd
extends StaticBody3D # Nebo Area3D, pokud je to jen detekční zóna

@export var part_id : StringName = &"" # MUSÍ být nastaveno v Inspektorovi (např. "DoorFL")

var car_node # Uložíme si referenci na auto

func _ready():
	# Najdeme hlavní uzel auta prohledáváním hierarchie směrem nahoru
	var current_node = self
	while current_node:
		# Zkontrolujte, zda má rodič skript 'skoda_105l_primitive.gd'
		# nebo zda má metodu 'toggle_part', což je specifičtější
		if current_node.has_method("toggle_part"): # Předpokládáme, že jen auto má tuto metodu
			car_node = current_node
			break
		current_node = current_node.get_parent()

	if not is_instance_valid(car_node):
		printerr("Part %s: Error - Car node with 'toggle_part' method not found for %s. Check scene structure and script attachment." % [part_id, get_path()])

func interact(_player_node): # Parametr začíná '_' protože zde není přímo použit
	if not is_instance_valid(car_node):
		printerr("Part %s: Error - Car node reference is not valid." % part_id)
		return

	#print("Part %s: Owner (car node) found: %s" % [part_id, car_node]) # Debug

	if car_node.has_method("toggle_part"):
		if part_id == &"":
			printerr("Part Error: 'part_id' is not set in the Inspector for this part: %s!" % get_path())
			return
		#print("Part %s: Calling toggle_part on car." % part_id) # Debug
		car_node.toggle_part(part_id) # Volání metody auta
	else:
		# Tato chyba by se již neměla objevit, pokud _ready proběhlo správně
		printerr("Part %s: Error - car_node '%s' does not have method 'toggle_part'!" % [part_id, car_node])
