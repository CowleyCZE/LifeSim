# res://scripts/ui/ui_scaler.gd
extends Node
class_name UIScaler

@export var reference_resolution: Vector2 = Vector2(1920, 1080) # explicitně typované
@export var ui_root: Control

func _ready() -> void:
	get_viewport().size_changed.connect(_on_resize)
	_apply_scaling()

func _on_resize() -> void:
	_apply_scaling()

func _apply_scaling() -> void:
	if ui_root == null:
		return
	var sz: Vector2 = get_viewport().get_visible_rect().size
	var scale: float = min(sz.x / reference_resolution.x, sz.y / reference_resolution.y) # typ float
	ui_root.scale = Vector2(scale, scale)
