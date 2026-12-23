extends Node
## All sound. One-shot effects and slow-fading loops. Autoloaded as Sound.
## Every file is audio/<name>.wav; replace a file to replace the sound.

const VOICES := 20

var settings_path := "user://settings.cfg"
var volume := 0.9:
	set(v):
		volume = clampf(v, 0.0, 1.0)
		AudioServer.set_bus_volume_db(0, linear_to_db(maxf(volume, 0.0001)))
		AudioServer.set_bus_mute(0, volume <= 0.001)

var carried: Array[String] = []  # loops that play on through the next scene change
var heard: Array[String] = []   # names of effects played, for the test run

var _pool: Array[AudioStreamPlayer] = []
var _next := 0
var _streams := {}
var _loops := {}


func _ready() -> void:
	for i in VOICES:
		var p := AudioStreamPlayer.new()
		add_child(p)
		_pool.append(p)
	var cfg := ConfigFile.new()
	volume = cfg.get_value("sound", "volume", 0.9) if cfg.load(settings_path) == OK else 0.9


func save_volume() -> void:
	var cfg := ConfigFile.new()
	cfg.load(settings_path)      # keep the other settings
	cfg.set_value("sound", "volume", volume)
	cfg.save(settings_path)


func _stream(id: String) -> AudioStream:
	if not _streams.has(id):
		var path := "res://audio/%s.wav" % id
		if not ResourceLoader.exists(path):
			push_error("Missing sound: %s" % path)
			return null
		_streams[id] = load(path)
	return _streams[id]


func play(id: String, db := 0.0, pitch := 1.0) -> void:
	var s := _stream(id)
	if s == null:
		return
	if GameState.autotest:
		heard.append(id)
	var p := _pool[_next]
	_next = (_next + 1) % VOICES
	p.stream = s
	p.volume_db = db
	p.pitch_scale = pitch
	p.play()


## Fade a loop in, or change its volume.
func loop(id: String, db := -8.0, sec := 1.5) -> void:
	var p: AudioStreamPlayer = _loops.get(id)
	if p == null:
		var s := _stream("loop_" + id)
		if s == null:
			return
		p = AudioStreamPlayer.new()
		p.stream = s
		p.volume_db = -60.0
		p.finished.connect(p.play)
		add_child(p)
		p.play()
		_loops[id] = p
	_fade(p, db, sec)


func stop(id: String, sec := 1.0) -> void:
	var p: AudioStreamPlayer = _loops.get(id)
	if p == null:
		return
	_loops.erase(id)
	_fade(p, -60.0, sec).tween_callback(p.queue_free)


func stop_all(sec := 1.0) -> void:
	for id: String in _loops.keys():
		if id not in carried:
			stop(id, sec)
	carried.clear()


## Cut everything dead, mid-sound.
func cut() -> void:
	carried.clear()
	for p in _pool:
		p.stop()
		p.stream = null
	stop_all(0.02)


func _fade(p: AudioStreamPlayer, db: float, sec: float) -> Tween:
	if p.has_meta("fade") and is_instance_valid(p.get_meta("fade")):
		(p.get_meta("fade") as Tween).kill()
	var tw := create_tween()
	tw.tween_property(p, "volume_db", db, sec)
	p.set_meta("fade", tw)
	return tw


## Two slow, low taps with silence around them: "I am here". Always this sound.
func here(db := 0.0) -> void:
	tap_here(db)
	await get_tree().create_timer(0.35, false).timeout
	tap_here(db)


func tap_here(db := 0.0) -> void:
	play("tap_here", db)
