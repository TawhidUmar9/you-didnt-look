extends Node
## Development only. Plays the game by itself, with real key events, by reading
## what the current scene is asking for (StoryScene.want).
##
##   godot --path . -- --autotest [options]
##
##   --plan=NAME     good, recalibrate, routine, refuse_once, lens, blank, still, ledger,
##                   patient (leaves every plate, and never hurries Ginny or the roof),
##                   asleep (does not prick his own tube)
##   --from=P,B,S    start at part P, beat B, step S (state is filled in to match)
##   --until=ID      stop when this scene starts
##   --stop=P,B,S    stop at part P, beat B, step S
##   --pad           play with a controller: stick to hold, buttons to press
##   --speed=N       time scale (default 12)
##   --log=FILE      write every line shown on screen
##   --shots=DIR     save a picture every --every=SECONDS of game time
##
## Exits with code 0 when the plan reaches its ending, 1 when it gets stuck.

const STUCK_SECONDS := 150.0

var main: Node
var plan := "good"
var until := ""
var stop := ""
var log_file := ""
var shots := ""
var every := 3.0
var pad := false

var _t := 0.0
var _since_change := 0.0
var _mark := ""
var _scene := ""
var _next_shot := 0.6
var _shot := 0
var _held := {}
var _think := 0.0
var _last_break := -1.0
var _done := false
var _times := {}


func _ready() -> void:
	main = get_parent()
	process_mode = Node.PROCESS_MODE_ALWAYS
	var speed := 12.0
	var from := ""
	for a in OS.get_cmdline_user_args():
		var kv := a.trim_prefix("--").split("=", true, 1)
		var v := kv[1] if kv.size() > 1 else ""
		match kv[0]:
			"plan": plan = v
			"from": from = v
			"until": until = v
			"stop": stop = v
			"speed": speed = float(v)
			"log": log_file = v
			"shots": shots = v
			"every": every = float(v)
			"pad": pad = true
	Engine.time_scale = speed
	if shots != "":
		DirAccess.make_dir_recursive_absolute(shots)
	GameState.reset()
	if from == "":
		main.start_part()
		return
	var p := from.split(",")
	GameState.start_at(int(p[0]), int(p[1]), int(p[2]) if p.size() > 2 else 0)
	main.goto_scene(StoryFlow.current())


func _process(delta: float) -> void:
	if _done:
		return
	_t += delta
	_since_change += delta
	_think -= delta
	var id := String(main.current.name) if main.current else ""
	if id != _scene:
		if _scene != "":
			print("  %-18s %6.1f s" % [_scene, _t - _times.get("start", 0.0)])
		_times["start"] = _t
		_scene = id
		var here := "%d,%d,%d" % [GameState.part, GameState.beat(), GameState.step]
		if id != "" and (id == until or here == stop):
			_finish(0)
			return
	var mark := "%s|%d|%s" % [id, main.transcript.size(), str(main.current.want.get("type", "")) if main.current else ""]
	if mark != _mark:
		_mark = mark
		_since_change = 0.0
	if shots != "" and _t >= _next_shot:
		_next_shot = _t + every
		_save_shot()
	if main._can_restart:
		_finish(0)
		return
	if _since_change > STUCK_SECONDS:
		printerr("STUCK in %s, want = %s" % [id, main.current.want if main.current else {}])
		_finish(1)
		return
	if _think <= 0.0 and main.current:
		_think = 0.12
		_act(main.current.want)


func _act(want: Dictionary) -> void:
	var type: String = want.get("type", "")
	if _last_break >= 0.0 and type != "still":
		if _t - _last_break < 10.0 or main._prompt.visible:
			printerr("Ginny's wait ended early or left the hint on screen")
			_finish(1)
			return
		_last_break = -1.0
	if type not in ["walk", "climb", "climb_down", "knobs", "raise", "try_knobs", "hold", "hold_walk", "pull"]:
		_release_all()
	if plan == "asleep" and want.get("can_stop", false) and type in ["press", "walk"]:
		_release_all()
		return
	match type:
		"press":
			_tap(KEY_E)
		"any":
			# A player can't see `want`. Wait for the first lamp, then use a non-Interact button.
			if main.current.get("lamps_lit") >= (4 if plan == "patient" else 1):
				_tap(KEY_RIGHT)
			elif _since_change > (45.0 if plan == "patient" else 12.0):
				printerr("No lamp to end the roof")
				_finish(1)
		"hold":
			# The "blank" plan walks away from everything it is allowed to.
			if want.get("can_stop", false) and plan in ["blank", "patient"]:
				_release_all()
				_tap(KEY_RIGHT)
			else:
				_hold(KEY_E)
		"hold_walk":
			_hold(KEY_E)
			if want["x"] - want["at"] > 4.0:
				_hold(KEY_RIGHT, true)
		"pull":
			if pad:
				_hold(KEY_Q)
				_hold(KEY_R, true)
			else:
				_hold(KEY_LEFT)
				_hold(KEY_RIGHT, true)
		"walk":
			var d: float = want["x"] - want.get("at", want["x"])
			if absf(d) < 4.0:
				_release_all()
			else:
				_hold(KEY_RIGHT if d > 0 else KEY_LEFT)
		"climb":
			_hold(KEY_UP)
		"climb_down":
			_hold(KEY_DOWN)
		"bathroom":
			_bathroom(want)
		"pill":
			_tap(KEY_Y if plan == "still" else KEY_N)
		"knobs":
			_knobs(want["console"])
		"raise":
			_hold(KEY_UP)
		"try_knobs":
			_try_knobs(want["console"])
		"lever":
			var low := plan not in ["routine"] and not (plan == "refuse_once" and GameState.refusals == 0)
			if (want["panel"] as LeverPanel).low != low:
				_tap(KEY_DOWN if low else KEY_UP)
			else:
				_tap(KEY_E)
		"lens":
			# "lens" is the plan that gets caught: it presses in the light.
			if want["lit"] == (plan == "lens"):
				_tap(KEY_E)
		"choice":
			_choice(want["options"])
		"still":
			# Keep trying even after she can't pull back any farther, then heed the hint.
			if plan == "patient":
				pass
			elif _since_change < 3.0:
				_last_break = _t
				_think = 0.5
				_tap(KEY_E)
			elif not main._prompt.visible or main._prompt.text == "":
				printerr("No hint to wait after interrupting Ginny")
				_finish(1)


func _bathroom(want: Dictionary) -> void:
	# Try the door first, then look at everything once, wash, and leave.
	var target := "door"
	var seen: Dictionary = main.current.get_meta("seen", {})
	# After the empty seat the door opens without a wash, so it comes last.
	var order := ["mirror", "cabinet", "sink", "door"] if GameState.seat_seen else ["door", "mirror", "cabinet", "sink"]
	for id: String in order:
		if not seen.has(id):
			target = id
			break
	if main.caption.is_typing():
		return
	var ids: Array = want["ids"]
	if ids[want["sel"]] == target:
		seen[target] = true
		main.current.set_meta("seen", seen)
		_think = 1.0
		_tap(KEY_E)
	else:
		_tap(KEY_RIGHT)


func _knobs(c: ConsoleView) -> void:
	_release_all()
	for i in 3:
		# A row that slips has to go well into the green, not only over the edge.
		var short: bool = i == 2 and c.slipping > 0.0 and c.values[i] < 0.68
		if not c.is_green(i) or short:
			if c.selected != i:
				_tap(KEY_RIGHT)
			else:
				_hold(KEY_UP if c.values[i] < (c.zones[i].x + c.zones[i].y) / 2 else KEY_DOWN)
				_think = 0.03
			return


func _try_knobs(c: ConsoleView) -> void:
	var i := int(_t / 1.7) % 3
	if c.selected != i:
		_release_all()
		_tap(KEY_RIGHT)
	else:
		_release_all()
		_hold(KEY_UP if int(_t / 5.1) % 2 == 0 else KEY_DOWN)


func _choice(options: Array) -> void:
	var c: Choice = main._choice
	if not is_instance_valid(c):
		return
	var pick := 0
	if options.has("LEAVE BLANK") and plan == "blank":
		pick = 2
	elif options.has("RECALIBRATION") and plan == "recalibrate":
		pick = 1
	elif options.has("REFUSE") and plan == "ledger":
		pick = 1
	if c._sel != pick:
		_tap(KEY_RIGHT)
	else:
		_tap(KEY_E)


# ---- keys ------------------------------------------------------------------

func _key(k: Key, down: bool) -> void:
	var e := InputEventKey.new()
	e.keycode = k
	e.physical_keycode = k
	e.pressed = down
	Input.parse_input_event(e)


const BUTTONS := {
	KEY_E: JOY_BUTTON_A, KEY_Y: JOY_BUTTON_Y, KEY_N: JOY_BUTTON_B, KEY_LEFT: JOY_BUTTON_DPAD_LEFT,
	KEY_RIGHT: JOY_BUTTON_DPAD_RIGHT, KEY_UP: JOY_BUTTON_DPAD_UP, KEY_DOWN: JOY_BUTTON_DPAD_DOWN,
	KEY_Q: JOY_BUTTON_LEFT_SHOULDER, KEY_R: JOY_BUTTON_RIGHT_SHOULDER,
}


func _button(b: JoyButton, down: bool) -> void:
	var e := InputEventJoypadButton.new()
	e.button_index = b
	e.pressed = down
	Input.parse_input_event(e)


func _stick(k: Key, down: bool) -> void:
	var e := InputEventJoypadMotion.new()
	e.axis = JOY_AXIS_LEFT_X if k in [KEY_LEFT, KEY_RIGHT] else JOY_AXIS_LEFT_Y
	e.axis_value = 0.0 if not down else (-0.9 if k in [KEY_LEFT, KEY_UP] else 0.9)
	Input.parse_input_event(e)


func _tap(k: Key) -> void:
	if pad:
		_button(BUTTONS[k], true)
		_button(BUTTONS[k], false)
		return
	_key(k, true)
	_key(k, false)


func _hold(k: Key, also := false) -> void:
	if _held.has(k):
		return
	if not also:
		_release_all()
	_held[k] = true
	_set_held(k, true)


func _set_held(k: Key, down: bool) -> void:
	if not pad:
		_key(k, down)
	elif k in [KEY_LEFT, KEY_RIGHT, KEY_UP, KEY_DOWN]:
		_stick(k, down)
	else:
		_button(BUTTONS[k], down)


func _release_all() -> void:
	for k: Key in _held.keys():
		_set_held(k, false)
	_held.clear()


# ---- results ---------------------------------------------------------------

func _save_shot() -> void:
	await RenderingServer.frame_post_draw
	var img := get_viewport().get_texture().get_image()
	if every > 0.35:
		img.resize(640, 360, Image.INTERPOLATE_LANCZOS)
	img.save_jpg("%s/%04d_%s.jpg" % [shots, _shot, _scene], 0.88)
	_shot += 1


func _finish(code: int) -> void:
	_done = true
	_release_all()
	if log_file != "":
		var f := FileAccess.open(log_file, FileAccess.WRITE)
		f.store_string("\n".join(main.transcript) + "\n")
		f.close()
	print("AUTOTEST %s plan=%s scene=%s time=%.0f s guilt=%.2f numb=%.2f day=%d strikes=%d" % [
		"OK" if code == 0 else "FAILED", plan, _scene, _t, GameState.guilt, GameState.numb, GameState.day, GameState.lens_strikes])
	print("FOUND %s, chapter %d" % [Progress._found, Progress.reached()])
	main.quit_game(code)
