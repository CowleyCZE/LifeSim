# Filename: collectible_item.gd
extends StaticBody3D

# Exportované proměnné
@export var item_name: String = "Item"  # Název předmětu pro identifikaci
@export var interact_sound: AudioStream = null  # Zvuk při sebrání předmětu

# Odkazy na uzly
@onready var interactionicity: AudioStreamPlayer3D = $Interactionicity

func _ready() -> void:
	print("DEBUG [collectible_item.gd] _ready: Inicializace předmětu: ", item_name)
	
	# Kontrola AudioStreamPlayer3D
	if interactionicity:
		print("INFO [collectible_item.gd]: AudioStreamPlayer3D nalezen.")
		if interact_sound:
			interactionicity.stream = interact_sound
		else:
			print("VAROVÁNÍ [collectible_item.gd]: Interact_sound není nastaven!")
	else:
		printerr("CHYBA [collectible_item.gd]: Interactionicity nenalezen!")

func interact(interacting_node: Node) -> void:
	if not interacting_node.is_in_group("player"):
		return
	
	if interacting_node.has_method("can_collect_item") and interacting_node.can_collect_item():
		if interacting_node.has_method("collect_item"):
			interacting_node.collect_item(self)
			# Přehrání zvuku
			if interactionicity and interact_sound:
				interactionicity.stream = interact_sound
				interactionicity.play()
			# Skrytí nebo deaktivace předmětu
			hide()
			set_physics_process(false)
			set_process(false)
			collision_layer = 0
			collision_mask = 0
			print("INFO [collectible_item.gd]: Předmět ", item_name, " sebrán hráčem.")
		else:
			printerr("CHYBA [collectible_item.gd]: Hráč nemá metodu collect_item!")
	else:
		print("DEBUG [collectible_item.gd]: Hráč nemůže sebrat předmět (má jiný předmět).")
