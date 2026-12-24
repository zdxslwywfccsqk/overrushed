extends Node
## Autoload singleton (`SoundFX`) audio voice pool manager for OverRushed.
## Pre-builds all procedural SFX clips via `SfxLibrary` on `_ready()` and
## dispatches playback across a round-robin pool of `AudioStreamPlayer` voices.

const SfxLib = preload("res://src/audio/sfx_library.gd")

const POOL_SIZE: int = 12
const BASE_VOLUME_DB: float = -4.0
const PITCH_JITTER: float = 0.045

var muted: bool = false:
	set(value):
		muted = value
		if muted:
			stop_all()

var _clips: Dictionary = {}
var _pool: Array[AudioStreamPlayer] = []
var _pool_cursor: int = 0


# === LIFECYCLE ===

func _ready() -> void:
	_init_pool()
	_clips = SfxLib.build_all_clips()


# === PUBLIC PLAYBACK API ===

func play(sfx_name: String, volume_db: float = 0.0, pitch_scale: float = 1.0) -> void:
	if muted:
		return
	var stream: AudioStreamWAV = _clips.get(sfx_name, null) as AudioStreamWAV
	if stream == null:
		return
	var player: AudioStreamPlayer = _acquire_player()
	player.stream = stream
	player.volume_db = BASE_VOLUME_DB + volume_db
	var jitter: float = randf_range(-PITCH_JITTER, PITCH_JITTER)
	player.pitch_scale = maxf(0.25, pitch_scale + jitter)
	player.play()


func toggle_mute() -> bool:
	muted = not muted
	return muted


func set_muted(val: bool) -> void:
	muted = val


func stop_all() -> void:
	for player: AudioStreamPlayer in _pool:
		if player.playing:
			player.stop()


func has_clip(sfx_name: String) -> bool:
	return _clips.has(sfx_name)


# === VOICE POOL MANAGEMENT ===

func _init_pool() -> void:
	_pool.clear()
	for i: int in range(POOL_SIZE):
		var player: AudioStreamPlayer = AudioStreamPlayer.new()
		player.name = "SfxVoice%d" % i
		player.bus = &"Master"
		add_child(player)
		_pool.append(player)


func _acquire_player() -> AudioStreamPlayer:
	for i: int in range(POOL_SIZE):
		var idx: int = (_pool_cursor + i) % POOL_SIZE
		var player: AudioStreamPlayer = _pool[idx]
		if not player.playing:
			_pool_cursor = (idx + 1) % POOL_SIZE
			return player
	var stolen: AudioStreamPlayer = _pool[_pool_cursor]
	_pool_cursor = (_pool_cursor + 1) % POOL_SIZE
	return stolen
