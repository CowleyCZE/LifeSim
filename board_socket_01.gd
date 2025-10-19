extends Area3D

@onready var constructor = get_node("../../ShelfConstructor")
@onready var original_material: StandardMaterial3D = null

func _ready():
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)
	
	# Vytvoř highlight materiál
	var highlight_mat = StandardMaterial3D.new()
	highlight_mat.emission = Color.GREEN
	highlight_mat.emission_energy = 0.3

func _on_body_entered(body: Node3D):
	if body is RigidBody3D and body == constructor.held_part:
		constructor.snap_target = self
		print("Socket aktivní: ", name)
		# Zobraz highlight
		_show_highlight(true)

func _on_body_exited(body: Node3D):
	if body is RigidBody3D and body == constructor.held_part:
		constructor.snap_target = null
		print("Socket neaktivní: ", name)
		# Skryj highlight
		_show_highlight(false)

func _show_highlight(_show: bool):
	# Zde by bylo zvýraznění socketu (volitelné)
	pass
