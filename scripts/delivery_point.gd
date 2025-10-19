# Filename: delivery_point.gd
extends StaticBody3D

# Exportované proměnné
@export var point_name: String = "DeliveryPoint"  # Název doručovacího bodu pro identifikaci
@export var interact_sound: AudioStream = null  # Zvuk při doručení předmětu

# Odkazy na uzly
@onready var interactionicity: AudioStreamPlayer3D = $DeliveryPoint/Interactionicity

func _ready() -> void:
	print("DEBUG [delivery_point.gd] _ready: Inicializace doručovacího bodu: ", point_name)
	
	# Kontrola AudioStreamPlayer3D
	if interactionicity:
		print("INFO [delivery_point.gd]: AudioStreamPlayer3D nalezen.")
		if interact_sound:
			interactionicity.stream = interact_sound
		else:
			print("VAROVÁNÍ [delivery_point.gd]: Interact_sound není nastaven!")
	else:
		printerr("CHYBA [delivery_point.gd]: Interactionicity nenalezen!")

func interact(interacting_node: Node) -> void:
	if not interacting_node.is_in_group("player"):
		return
	
	if interacting_node.has_method("has_collected_item") and interacting_node.has_collected_item():
		if interacting_node.has_method("deliver_item"):
			interacting_node.deliver_item()
			# Přehrání zvuku
			if interactionicity and interact_sound:
				interactionicity.stream = interact_sound
				interactionicity.play()
			print("INFO [delivery_point.gd]: Předmět doručen na bod: ", point_name)
		else:
			printerr("CHYBA [delivery_point.gd]: Hráč nemá metodu deliver_item!")
	else:
		print("DEBUG [delivery_point.gd]: Hráč nemá předmět k doručení.")
