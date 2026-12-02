extends Node
## Procedural score and ambience. Every sound in the game is generated locally
## (no external audio assets), so the mix stays consistent and license-clean.

const AUDIO_DIR := "res://assets/generated/audio/"
const LOOPING := {
	"rain_loop": true, "wind_loop": true, "water_loop": true, "drone_loop": true,
	"musicbox_loop": true, "heartbeat_loop": true, "clock_loop": true, "whisper_loop": true,
}

var _loops: Dictionary = {}
var _ambience: AudioStreamPlayer
var _rain: AudioStreamPlayer
var _wind: AudioStreamPlayer
var _water: AudioStreamPlayer
var _drone: AudioStreamPlayer
var _music: AudioStreamPlayer
var _heart: AudioStreamPlayer
var _clock: AudioStreamPlayer
var _whisper: AudioStreamPlayer
var _sfx_pool: Array[AudioStreamPlayer] = []
var _sfx_index := 0
var _boss_mode := false

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_make_buses()
	for key in LOOPING:
		_loops[key] = _load_loop(str(key))
	_ambience = _make_player("Ambience")
	_rain = _make_player("Ambience")
	_wind = _make_player("Ambience")
	_water = _make_player("Ambience")
	_drone = _make_player("Music")
	_music = _make_player("Music")
	_heart = _make_player("SFX")
	_clock = _make_player("SFX")
	_whisper = _make_player("SFX")
	_rain.stream = _loops.get("rain_loop")
	_wind.stream = _loops.get("wind_loop")
	_water.stream = _loops.get("water_loop")
	_drone.stream = _loops.get("drone_loop")
	_music.stream = _loops.get("musicbox_loop")
	_heart.stream = _loops.get("heartbeat_loop")
	_clock.stream = _loops.get("clock_loop")
	_whisper.stream = _loops.get("whisper_loop")
	for n in ["rain_loop", "wind_loop", "water_loop", "drone_loop", "musicbox_loop", "heartbeat_loop", "clock_loop", "whisper_loop"]:
		if _loops.get(n) == null:
			push_warning("Missing audio loop: " + n)
	_rain.volume_db = -60.0
	_wind.volume_db = -60.0
	_water.volume_db = -60.0
	_drone.volume_db = -60.0
	_music.volume_db = -60.0
	_heart.volume_db = -60.0
	_clock.volume_db = -60.0
	_whisper.volume_db = -60.0
	for p in [_rain, _wind, _water, _drone, _music, _heart, _clock, _whisper]:
		if p.stream != null:
			p.play()
	for i in range(14):
		var p := _make_player("SFX")
		p.stream = null
		_sfx_pool.append(p)

func _make_buses() -> void:
	for bus_name in ["Ambience", "Music", "SFX", "UI"]:
		if AudioServer.get_bus_index(bus_name) == -1:
			var idx := AudioServer.bus_count
			AudioServer.add_bus(idx)
			AudioServer.set_bus_name(idx, bus_name)
			AudioServer.set_bus_send(idx, "Master")
	AudioServer.set_bus_volume_db(AudioServer.get_bus_index("Ambience"), -5.0)
	AudioServer.set_bus_volume_db(AudioServer.get_bus_index("Music"), -6.0)
	AudioServer.set_bus_volume_db(AudioServer.get_bus_index("SFX"), -3.0)
	AudioServer.set_bus_volume_db(AudioServer.get_bus_index("UI"), -6.0)
	var master := AudioServer.get_bus_index("Master")
	if AudioServer.get_bus_effect_count(master) == 0:
		var comp := AudioEffectCompressor.new()
		comp.threshold = -12.0
		comp.ratio = 3.0
		comp.attack_us = 20.0
		comp.release_ms = 250.0
		AudioServer.add_bus_effect(master, comp)
	var sfx := AudioServer.get_bus_index("SFX")
	if AudioServer.get_bus_effect_count(sfx) == 0:
		var rev := AudioEffectReverb.new()
		rev.room_size = 0.55
		rev.damping = 0.65
		rev.wet = 0.16
		rev.dry = 0.92
		AudioServer.add_bus_effect(sfx, rev)

func _make_player(bus: String) -> AudioStreamPlayer:
	var p := AudioStreamPlayer.new()
	p.bus = bus
	p.process_mode = Node.PROCESS_MODE_ALWAYS
	add_child(p)
	return p

func _load_loop(name: String) -> AudioStreamWAV:
	var path := AUDIO_DIR + name + ".wav"
	if not ResourceLoader.exists(path):
		return null
	var base := load(path) as AudioStreamWAV
	if base == null:
		return null
	var s := base.duplicate() as AudioStreamWAV
	s.loop_mode = AudioStreamWAV.LOOP_FORWARD
	s.loop_begin = 0
	var bytes_per_frame := 4 if s.stereo else 2
	s.loop_end = int(s.data.size() / bytes_per_frame)
	return s

# ---------------------------------------------------------------- mix states
func title_ambience() -> void:
	_boss_mode = false
	_fade(_rain, -9.0, 2.0)
	_fade(_wind, -15.0, 2.0)
	_fade(_water, -26.0, 2.0)
	_fade(_drone, -26.0, 3.0)
	_fade(_music, -12.0, 4.0)
	_fade(_heart, -60.0, 1.0)
	_fade(_clock, -60.0, 1.0)
	_fade(_whisper, -60.0, 1.0)

func interior_ambience() -> void:
	_fade(_rain, -14.0, 3.0)
	_fade(_wind, -22.0, 3.0)
	_fade(_water, -40.0, 3.0)
	_fade(_drone, -20.0, 4.0)
	_fade(_music, -26.0, 5.0)
	_fade(_heart, -60.0, 1.0)
	_fade(_clock, -17.0, 4.0)
	_fade(_whisper, -60.0, 1.0)

func thirteenth_ambience() -> void:
	_fade(_rain, -28.0, 2.0)
	_fade(_wind, -34.0, 2.0)
	_fade(_drone, -10.0, 2.0)
	_fade(_music, -60.0, 3.0)
	_fade(_heart, -24.0, 3.0)
	_fade(_clock, -60.0, 1.0)
	_fade(_whisper, -26.0, 4.0)

func chapter_five_ambience() -> void:
	_boss_mode = true
	_fade(_rain, -12.0, 2.0)
	_fade(_wind, -16.0, 2.0)
	_fade(_drone, -10.0, 2.0)
	_fade(_music, -60.0, 3.0)
	_fade(_heart, -18.0, 4.0)
	_fade(_clock, -10.0, 2.0)
	_fade(_whisper, -20.0, 4.0)

func exterior_ambience() -> void:
	_fade(_rain, -6.0, 2.0)
	_fade(_wind, -14.0, 2.0)
	_fade(_water, -10.0, 3.0)
	_fade(_drone, -30.0, 3.0)
	_fade(_music, -60.0, 2.0)
	_fade(_heart, -22.0, 3.0)
	_fade(_clock, -60.0, 1.0)
	_fade(_whisper, -34.0, 2.0)

func midnight() -> void:
	_fade(_clock, -8.0, 1.0)
	_fade(_drone, -16.0, 2.0)
	_fade(_heart, -26.0, 2.0)
	play_sfx("thunder", -4.0)

func blackout(duration: float = 1.2) -> void:
	for p in [_rain, _wind, _water, _drone, _music, _heart, _clock, _whisper]:
		_fade(p, -60.0, duration)

func stop_music(fade: float = 2.0) -> void:
	_fade(_music, -60.0, fade)

func play_music(fade: float = 4.0) -> void:
	_fade(_music, -12.0, fade)

func ending_ambience() -> void:
	_fade(_rain, -8.0, 2.0)
	_fade(_wind, -18.0, 2.0)
	_fade(_water, -8.0, 2.0)
	_fade(_drone, -60.0, 4.0)
	_fade(_heart, -60.0, 1.0)
	_fade(_clock, -60.0, 1.0)
	_fade(_whisper, -60.0, 2.0)
	_fade(_music, -18.0, 4.0)

func _fade(p: AudioStreamPlayer, db: float, time: float) -> void:
	if p == null:
		return
	var tw := create_tween()
	tw.tween_property(p, "volume_db", db, maxf(0.05, time))

# ---------------------------------------------------------------- one-shots
func play_sfx(name: String, volume_db: float = 0.0, pitch: float = 1.0, bus: String = "SFX") -> AudioStreamPlayer:
	var path := AUDIO_DIR + name + ".wav"
	if not ResourceLoader.exists(path):
		return null
	var stream := load(path)
	if stream == null:
		return null
	var p := _sfx_pool[_sfx_index]
	_sfx_index = (_sfx_index + 1) % _sfx_pool.size()
	p.stop()
	p.stream = stream
	p.bus = bus
	p.volume_db = volume_db
	p.pitch_scale = pitch
	p.play()
	return p

func play_3d(name: String, pos: Vector3, volume_db: float = 0.0, max_dist: float = 22.0) -> void:
	var path := AUDIO_DIR + name + ".wav"
	if not ResourceLoader.exists(path):
		return
	var stream := load(path)
	if stream == null:
		return
	var p := AudioStreamPlayer3D.new()
	p.stream = stream
	p.bus = "SFX"
	p.volume_db = volume_db
	p.max_distance = max_dist
	p.unit_size = 3.0
	p.attenuation_model = AudioStreamPlayer3D.ATTENUATION_INVERSE_DISTANCE
	var scene := get_tree().current_scene
	if scene == null:
		return
	scene.add_child(p)
	p.global_position = pos
	p.finished.connect(p.queue_free)
	p.play()

func thunder() -> void:
	play_sfx("thunder", -9.0)

func creak() -> void:
	play_sfx("door_creak", -5.0, randf_range(0.9, 1.08))

func ui_click() -> void:
	play_sfx("page", -14.0, randf_range(1.1, 1.25), "UI")
