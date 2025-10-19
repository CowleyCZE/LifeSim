# res://scripts/ui/hud.gd
extends Control

@export var status_label_path: NodePath
@export var task_label_path: NodePath

var status_label: Label
var task_label: Label
var current_player: Node = null

func _ready() -> void:
	if status_label_path != NodePath():
		status_label = get_node(status_label_path) as Label
	if task_label_path != NodePath():
		task_label = get_node(task_label_path) as Label
	if status_label:
		status_label.text = "Status: Walking"
	# Bezpečné připojení na GameManager.player_spawned (jednou)
	var gm := get_node_or_null("/root/GameManager")
	if gm != null and gm.has_signal("player_spawned"):
		if not gm.is_connected("player_spawned", Callable(self, "_on_player_spawned")):
			gm.connect("player_spawned", Callable(self, "_on_player_spawned"))

func _exit_tree() -> void:
	_disconnect_from_current_player()

func _disconnect_from_current_player() -> void:
	if current_player != null and is_instance_valid(current_player):
		if current_player.is_connected("taskupdated", Callable(self, "_on_task_updated")):
			current_player.disconnect("taskupdated", Callable(self, "_on_task_updated"))
	current_player = null

func _on_player_spawned(p: Node) -> void:
	# Zabrání duplicitě pro stejnou instanci
	if p == current_player:
		return
	# Odpoj starého hráče a připoj nového, pokud má signál
	_disconnect_from_current_player()
	current_player = p
	if current_player != null and current_player.has_signal("taskupdated"):
		if not current_player.is_connected("taskupdated", Callable(self, "_on_task_updated")):
			current_player.connect("taskupdated", Callable(self, "_on_task_updated"))

func _on_task_updated(desc: String) -> void:
	if task_label:
		task_label.text = "Task: %s" % desc
