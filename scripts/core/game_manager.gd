# File: res://scripts/core/game_manager.gd
# Autoload: GameManager
# Zajišťuje, že existuje přesně jedna instance hráče, emituje playerspawned

extends Node

signal player_spawned(player: Node)

@export var player_scene: PackedScene

var _player: Node = null

func _ready() -> void:
	ensure_player()

func ensure_player() -> void:
	# Pokud už máme validního hráče, nic neděláme
	if is_instance_valid(_player):
		return
	# Hledej existujícího hráče ve skupině "player"
	var existing := get_tree().get_first_node_in_group("player")
	if existing != null:
		_player = existing
		_activate_player_camera(_player)
		player_spawned.emit(_player)
		return
	# Pokud ve scéně žádný hráč není a máme scénu hráče, spawn pouze pak
	if player_scene != null and get_tree().current_scene:
		var inst := player_scene.instantiate()
		get_tree().current_scene.add_child(inst)
		_player = inst
		_activate_player_camera(_player)
		player_spawned.emit(_player)

func register_player(p: Node) -> void:
	if p == null:
		return
	_player = p
	_activate_player_camera(_player)
	player_spawned.emit(_player)

func get_player() -> Node:
	return _player

func _activate_player_camera(p: Node) -> void:
	if p == null:
		return
	var cam := p.get_node_or_null("CameraHolder/camera")
	if cam:
		cam.current = true
