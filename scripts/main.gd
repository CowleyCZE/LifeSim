# Filename: main.gd
extends Node

@export var hud_path: NodePath
@export var naradi_menu_path: NodePath

var hud: Control
var naradi_menu: Node
var current_player: Node = null

func _ready() -> void:
	hud = get_node_or_null(hud_path) as Control
	naradi_menu = get_node_or_null(naradi_menu_path)
	var gm := get_node_or_null("/root/GameManager")
	if gm != null and gm.has_signal("player_spawned"):
		if not gm.is_connected("player_spawned", Callable(self, "_on_player_spawned")):
			gm.connect("player_spawned", Callable(self, "_on_player_spawned"))
	_connect_naradi_menu()

func _on_player_spawned(p: Node) -> void:
	if p == current_player:
		return
	_disconnect_player_signals()
	current_player = p
	if current_player == null:
		return
	if current_player.has_signal("entered_vehicle"):
		if not current_player.is_connected("entered_vehicle", Callable(self, "_on_entered_vehicle")):
			current_player.connect("entered_vehicle", Callable(self, "_on_entered_vehicle"))
	if current_player.has_signal("exited_vehicle"):
		if not current_player.is_connected("exited_vehicle", Callable(self, "_on_exited_vehicle")):
			current_player.connect("exited_vehicle", Callable(self, "_on_exited_vehicle"))
	# Pozor na název signálu – projekt používá "taskupdated"
	if current_player.has_signal("taskupdated"):
		if not current_player.is_connected("taskupdated", Callable(self, "_on_task_updated")):
			current_player.connect("taskupdated", Callable(self, "_on_task_updated"))

func _disconnect_player_signals() -> void:
	if current_player == null:
		return
	if current_player.has_signal("entered_vehicle"):
		if current_player.is_connected("entered_vehicle", Callable(self, "_on_entered_vehicle")):
			current_player.disconnect("entered_vehicle", Callable(self, "_on_entered_vehicle"))
	if current_player.has_signal("exited_vehicle"):
		if current_player.is_connected("exited_vehicle", Callable(self, "_on_exited_vehicle")):
			current_player.disconnect("exited_vehicle", Callable(self, "_on_exited_vehicle"))
	if current_player.has_signal("taskupdated"):
		if current_player.is_connected("taskupdated", Callable(self, "_on_task_updated")):
			current_player.disconnect("taskupdated", Callable(self, "_on_task_updated"))
	current_player = null

func _connect_naradi_menu() -> void:
	if naradi_menu == null:
		return
	if naradi_menu.has_signal("naradi_vybrano"):
		if not naradi_menu.is_connected("naradi_vybrano", Callable(self, "_on_naradi_vybrano")):
			naradi_menu.connect("naradi_vybrano", Callable(self, "_on_naradi_vybrano"))
	else:
		push_error("CHYBA [main.gd]: NaradiMenu nemá signál 'naradi_vybrano'!")

func _on_entered_vehicle(_vehicle: Node) -> void:
	# TODO: přepnutí kamer/HUD dle UI-UX
	pass

func _on_exited_vehicle() -> void:
	# TODO: návrat kamer/HUD
	pass

func _on_task_updated(_desc: String) -> void:
	# TODO: forward do HUD, pokud nechceš, aby si HUD napojoval hráče sám
	pass

func _on_naradi_vybrano(_tool: Node) -> void:
	# TODO: aplikace vybraného nářadí
	pass
