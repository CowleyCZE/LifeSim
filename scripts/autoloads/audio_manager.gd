# res://scripts/autoloads/audio_manager.gd
extends Node
# Hudba a SFX pool – bez class_name, s explicitními typy.

const MAX_MUSIC_VOLUME_DB: float = 0.0
const MAX_SFX_VOLUME_DB: float = 0.0
@export var sfx_pool_size: int = 16

var music_player: AudioStreamPlayer
var sfx_players: Array[AudioStreamPlayer] = []
var music_volume: float = 0.8
var sfx_volume: float = 1.0

func _ready() -> void:
	music_player = AudioStreamPlayer.new()
	music_player.bus = "Music"
	add_child(music_player)
	for i in range(sfx_pool_size):
		var p: AudioStreamPlayer = AudioStreamPlayer.new()
		p.bus = "SFX"
		add_child(p)
		sfx_players.append(p)

func _get_free_sfx_player() -> AudioStreamPlayer:
	for p in sfx_players:
		if not p.playing:
			return p
	return sfx_players[0]

func play_music(stream: AudioStream, fade_duration: float = 1.0) -> void:
	if music_player.stream == stream and music_player.playing:
		return
	var tween: Tween = create_tween()
	tween.tween_property(music_player, "volume_db", -80.0, fade_duration)
	tween.tween_callback(Callable(self, "_swap_music").bind(stream))
	tween.tween_property(music_player, "volume_db", linear_to_db(music_volume), fade_duration)

func _swap_music(stream: AudioStream) -> void:
	music_player.stream = stream
	music_player.play()

func play_sfx(stream: AudioStream, _at_pos: Vector3 = Vector3.ZERO) -> void:
	var p: AudioStreamPlayer = _get_free_sfx_player()
	p.stream = stream
	p.volume_db = linear_to_db(sfx_volume)
	p.play()
