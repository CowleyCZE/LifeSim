# res://scripts/player/hand_mount.gd
extends Node3D
class_name HandMount
# Komponenta pro držení dílu/nástroje v ruce hráče.

# Aktuálně držená část (díl/nástroj)
var held_part: Node3D = null

# Kotevní bod pro připojení (může být přímo tento uzel)
@export var attach_anchor: NodePath

func attach_part(part: Node3D) -> void:
	if part == null:
		return
	# Odpoj z původního parenta a připoj k anchoru nebo k sobě
	var anchor: Node = self
	if attach_anchor != NodePath():
		var maybe_anchor := get_node_or_null(attach_anchor)
		if maybe_anchor != null:
			anchor = maybe_anchor
	if part.get_parent() != null:
		part.get_parent().remove_child(part)
	anchor.add_child(part)
	part.transform = Transform3D.IDENTITY
	held_part = part

func detach_part() -> Node3D:
	if held_part == null:
		return null
	var out := held_part
	held_part = null
	# Necháváme part u parenta; volající rozhodne, kam ho dále zařadit.
	return out

func has_part() -> bool:
	return held_part != null
