extends Node

const BGM_PATHS := {
	"forest": "res://assets/audio/bgm_forest.wav",
	"cave": "res://assets/audio/bgm_cave.wav",
	"ending": "res://assets/audio/bgm_ending.wav",
}

const SFX_PATHS := {
	"jump": "res://assets/audio/sfx_jump.wav",
	"duck": "res://assets/audio/sfx_duck.wav",
	"hurt": "res://assets/audio/sfx_hurt.wav",
	"heal": "res://assets/audio/sfx_heal.wav",
	"collect": "res://assets/audio/sfx_collect.wav",
	"roar": "res://assets/audio/sfx_roar.wav",
	"door_open": "res://assets/audio/sfx_door_open.wav",
	"wrong": "res://assets/audio/sfx_wrong.wav",
	"victory": "res://assets/audio/sfx_victory.wav",
}

var bgm_player: AudioStreamPlayer
var sfx_players: Array[AudioStreamPlayer] = []
var current_bgm_key: String = ""
var is_muted: bool = false
var _sfx_cache: Dictionary = {}


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	bgm_player = AudioStreamPlayer.new()
	bgm_player.volume_db = -8.0
	add_child(bgm_player)

	for i in range(8):
		var p := AudioStreamPlayer.new()
		p.volume_db = -3.0
		add_child(p)
		sfx_players.append(p)


func play_bgm(key: String) -> void:
	if current_bgm_key == key and bgm_player.playing:
		return
	if not BGM_PATHS.has(key):
		return
	var stream := load(BGM_PATHS[key]) as AudioStream
	if stream == null:
		return
	if stream is AudioStreamWAV:
		var wav := stream as AudioStreamWAV
		wav.loop_mode = AudioStreamWAV.LOOP_FORWARD
		wav.loop_begin = 0
		wav.loop_end = int(wav.data.size() / 2)
	current_bgm_key = key
	bgm_player.stream = stream
	bgm_player.volume_db = -80.0 if is_muted else -8.0
	bgm_player.play()


func stop_bgm() -> void:
	current_bgm_key = ""
	bgm_player.stop()


func play_sfx(key: String) -> void:
	if is_muted or not SFX_PATHS.has(key):
		return
	if not _sfx_cache.has(key):
		_sfx_cache[key] = load(SFX_PATHS[key])
	var stream := _sfx_cache[key] as AudioStream
	if stream == null:
		return
	for p in sfx_players:
		if not p.playing:
			p.stream = stream
			p.play()
			return
	sfx_players[0].stream = stream
	sfx_players[0].play()


func toggle_mute() -> bool:
	is_muted = not is_muted
	bgm_player.volume_db = -80.0 if is_muted else -8.0
	return is_muted


func _exit_tree() -> void:
	_sfx_cache.clear()
	if bgm_player:
		bgm_player.stop()
		bgm_player.stream = null
	for p in sfx_players:
		p.stop()
		p.stream = null
