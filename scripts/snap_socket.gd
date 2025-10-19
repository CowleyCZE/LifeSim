#res://scripts/snap_socket.gd
extends Area3D
# Bezpečné snímání "held_part" ze ShelfConstructor autoloadu.
# Kontroluje existenci autoloadu i daných vlastností, aby se předešlo chybě:
# Invalid access to property or key 'held_part' on a base object of type 'Node3D'.

@onready var shelf_constructor: Node = get_node_or_null("/root/ShelfConstructor")

func _ready() -> void:
	monitoring = true
	monitorable = true

	if not body_entered.is_connected(_on_body_entered):
		body_entered.connect(_on_body_entered)
	if not body_exited.is_connected(_on_body_exited):
		body_exited.connect(_on_body_exited)

func _on_body_entered(body: Node3D) -> void:
	if shelf_constructor == null:
		return
	# Ověř, že autoload má vlastnost "held_part" a "snap_target"
	if _has_property(shelf_constructor, "held_part") and _has_property(shelf_constructor, "snap_target"):
		var held: Node3D = shelf_constructor.get("held_part") as Node3D
		if body == held:
			shelf_constructor.set("snap_target", self)

func _on_body_exited(body: Node3D) -> void:
	if shelf_constructor == null:
		return
	if _has_property(shelf_constructor, "held_part") and _has_property(shelf_constructor, "snap_target"):
		var held: Node3D = shelf_constructor.get("held_part") as Node3D
		var current_target: Object = shelf_constructor.get("snap_target")
		if current_target == self and body == held:
			shelf_constructor.set("snap_target", null)

func _has_property(obj: Object, prop_name: String) -> bool:
	if obj == null:
		return false
	var props: Array = obj.get_property_list()
	for info in props:
		var d: Dictionary = info
		if d.get("name", "") == prop_name:
			return true
	return false
