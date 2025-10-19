# res://scripts/autoloads/save_manager.gd
extends Node
# Save/Load – explicitní typy v souladu s režimem warnings-as-errors a s TDD.

const SAVE_PATH: String = "user://savegame.save"
const SAVE_VERSION: float = 1.0

signal save_completed
signal load_completed
signal save_failed(error: String)

func save_game() -> void:
	var data: Dictionary = _collect_save_data()
	var f: FileAccess = FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if f != null:
		f.store_var(data)
		f.close()
		save_completed.emit()
	else:
		save_failed.emit("Failed to open save file")

func load_game() -> bool:
	if not FileAccess.file_exists(SAVE_PATH):
		return false
	var f: FileAccess = FileAccess.open(SAVE_PATH, FileAccess.READ)
	if f == null:
		save_failed.emit("Failed to open save file")
		return false
	var data: Dictionary = f.get_var() as Dictionary # bezpečné přetypování
	f.close()
	if data.is_empty():
		save_failed.emit("Save is empty or corrupted")
		return false
	var version: float = data.get("version", 0.0)
	if version != SAVE_VERSION:
		save_failed.emit("Save version mismatch")
		return false
	_apply_save_data(data)
	load_completed.emit()
	return true

func _collect_save_data() -> Dictionary:
	return {
		"version": SAVE_VERSION,
		"player": _get_player_data(),
		"economy": _get_economy_data(),
		"world": _get_world_state(),
		"progress": _get_progress_data(),
		"timestamp": Time.get_unix_time_from_system(),
	}

func _get_player_data() -> Dictionary:
	var p: Node = GameManager.player
	if p == null:
		return {}
	var pos: Variant = p.get("global_position") # explicitně Variant z cizího uzlu
	return { "position": pos }

func _get_economy_data() -> Dictionary:
	return {}

func _get_world_state() -> Dictionary:
	return {}

func _get_progress_data() -> Dictionary:
	return {}

func _apply_save_data(data: Dictionary) -> void:
	if data.has("player"):
		var p: Node = GameManager.player
		if p != null:
			var pd: Dictionary = data["player"]
			if pd.has("position"):
				var pos: Variant = pd["position"]
				if p.has_method("set_global_position"):
					p.call("set_global_position", pos)
