# File: res://scripts/player/player_register.gd
# Připojit na uzel: PlayerRegister (Node) uvnitř Player scény
# Registruje skutečného hráče (CharacterBody3D) do GameManageru

extends Node

func _ready() -> void:
	var player := _find_player_owner()
	if player != null:
		if Engine.has_singleton("GameManager"):
			GameManager.register_player(player)
		else:
			# Autoload může být dostupný i bez has_singleton, použij přímou cestu
			var gm := get_node_or_null("/root/GameManager")
			if gm:
				gm.call("register_player", player)

func _find_player_owner() -> CharacterBody3D:
	# Najdi rodiče typu CharacterBody3D (Player root)
	var n: Node = get_parent()
	while n:
		if n is CharacterBody3D and n.is_in_group("player"):
			return n
		n = n.get_parent()
	return null
