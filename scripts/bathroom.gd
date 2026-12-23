extends StoryScene
## Scene 1.1: the morning routine, from the author's bathroom drawing.
## Sink, Mirror, Cabinet and Door, in any order; wash before leaving.

const RUNNING := preload("res://art/bathroom.png")
const DRY := preload("res://art/bathroom_dry.png")
const MIRROR_LINES := {
	2: "You look tired. You looked tired yesterday too.",
	3: "You thought someone was standing behind you. There's nobody.",
	6: "You slept all night. That hasn't happened in a long time.",
}
## After the empty seat, without a pill.
const LATER_LINES := {
	7: "I can't look at myself for long.",
	8: "I shave without looking.",
	12: "I didn't sleep.",
	13: "I've stopped shaving.",
}

var washed := false

var _off := Vector2.ZERO
var _s := 1.0
var _spots: Array[Dictionary] = []
var _outlines: Array[Sketch] = []
var _sel := 0
var _live := false
var _looking := false        # his face in the mirror fills the screen
var _asking_pill := false
var _pill_asked := false
var _drawing := Sprite2D.new()
var _water := AudioStreamPlayer.new()
var _beat := 1


func build() -> void:
	_beat = GameState.beat()
	fades_in = _beat != 1
	var ts := DRY.get_size()
	_s = minf(1180.0 / ts.x, 560.0 / ts.y)
	_off = Vector2((1280.0 - ts.x * _s) / 2.0, 16)
	# Both drawings share the same canvas; only the water strokes differ.
	_drawing.texture = DRY
	_drawing.centered = false
	_drawing.scale = Vector2(_s, _s)
	put(_drawing, _off)
	# Keep the opening rush, then loop the steady part before the sample fades.
	var flow := preload("res://audio/water.wav").duplicate() as AudioStreamWAV
	flow.loop_mode = AudioStreamWAV.LOOP_FORWARD
	flow.loop_begin = roundi(flow.mix_rate * 0.1)
	flow.loop_end = roundi(flow.mix_rate * 1.3)
	_water.stream = flow
	_water.volume_db = -10.0
	add_child(_water)
	# Rectangles are in the drawing's own pixels.
	_spots = [
		{"id": "mirror", "r": _r(118, 62, 388, 246), "label": "Mirror"},
		{"id": "sink", "r": _r(40, 252, 440, 436), "label": "Turn tap on"},
		{"id": "cabinet", "r": _r(468, 56, 600, 208), "label": "Cabinet"},
		{"id": "door", "r": _r(612, 170, 684, 443), "label": "Door"},
	]
	# The drawing has no door yet: one crooked stroke per side.
	var door := Sketch.new(11)
	var d: Rect2 = (_spots[3]["r"] as Rect2).grow(-8)
	door.box(d, Pen.tone(0.8), {"w": 0.8})
	door.ellipse(d.position + d.size * Vector2(0.78, 0.55), Vector2(5, 5), Pen.tone(0.8), {"neat": true, "w": 0.6, "rough": 0.2})
	world.add_child(door)
	for i in _spots.size():
		var o := Sketch.new(20 + i)
		o.box((_spots[i]["r"] as Rect2).grow(6), Pen.OCHRE, {"w": 0.55})
		o.visible = false
		world.add_child(o)
		_outlines.append(o)
	_sel = 1


func _r(x0: float, y0: float, x1: float, y1: float) -> Rect2:
	return Rect2(_off + Vector2(x0, y0) * _s, Vector2(x1 - x0, y1 - y0) * _s)


func run() -> void:
	Sound.loop("room", -22.0)
	var morning := "Morning." if _beat >= 13 else "Day %d. Morning." % GameState.day
	if _beat == 1 and GameState.refusals == 0:
		# Black. A tap drips, unevenly. The first letters land in time with it.
		for gap: float in [0.8, 1.3, 0.7]:
			await wait(gap)
			Sound.play("drip", -6.0)
		await wait(0.9)
		main.mutter(morning, "", {"beats": [0.0, 1.1, 0.6, 1.2, 0.5]})
		await wait(1.4)
	else:
		main.mutter(morning)
	if not fades_in:
		main.fade_in(1.6)
	_live = true
	_refresh()


func _refresh() -> void:
	for i in _outlines.size():
		_outlines[i].visible = _live and i == _sel
	if not _live:
		want = {}
		main.set_prompt("")
	elif _asking_pill:
		want = {"type": "pill"}
		main.set_prompt("Y   take one          N   leave it")
	else:
		want = {"type": "bathroom", "sel": _sel, "ids": _spots.map(func(s): return s["id"]), "washed": washed, "asked": _pill_asked}
		main.set_prompt("←  →   choose          E   %s" % _spots[_sel]["label"])


func on_direction(dir: Vector2i) -> void:
	if _live and not _asking_pill and not _looking and dir.x != 0:
		_sel = posmod(_sel + dir.x, _spots.size())
		_refresh()


func on_interact() -> void:
	if _live and not _asking_pill and not _looking:
		_act()


func _unhandled_input(e: InputEvent) -> void:
	if e is InputEventMouse and _live and not _asking_pill and not _looking:
		var over := -1
		for i in _spots.size():
			if (_spots[i]["r"] as Rect2).has_point(get_global_mouse_position()):
				over = i
		if over >= 0 and over != _sel:
			_sel = over
			_refresh()
		# A click counts only on a spot.
		if e is InputEventMouseButton and over < 0:
			return
	if _asking_pill and (e.is_action_pressed("answer_yes") or e.is_action_pressed("answer_no")):
		_answer_pill(e.is_action_pressed("answer_yes"))
		return
	# Don't spend a tap or a trip through the door just finishing a caption.
	var click: bool = e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT
	if _live and not _asking_pill and not _looking and (e.is_action_pressed("interact") or click):
		var target: String = _spots[_sel]["id"]
		if target == "sink" or (target == "door" and _may_leave()):
			main.caption.complete()
	super(e)


func _set_tap(on: bool) -> void:
	_drawing.texture = RUNNING if on else DRY
	_water.playing = on
	_spots[1]["label"] = "Turn tap off" if on else "Turn tap on"


func _act() -> void:
	match _spots[_sel]["id"]:
		"sink":
			_set_tap(_drawing.texture == DRY)
			if not washed:
				washed = true
				main.mutter("That's cold.")
		"mirror":
			_look_in_the_mirror()
			return
		"cabinet":
			Sound.play("click", -10.0)
			if not GameState.seat_seen:
				main.mutter("Antidepressants. You don't need those. You're fine.")
			elif _pill_asked:
				main.mutter("I leave it shut.")
			else:
				_asking_pill = true
				main.mutter("The pills. Take one?", "", {"keep": true})
		"door":
			if _may_leave():
				_set_tap(false)
				_live = false
				_refresh()
				main.next()
				return
			main.mutter("Wash your face first. Same as every day.")
	_refresh()


## The routine holds until the empty seat. After it he does not care about his face.
func _may_leave() -> bool:
	return washed or GameState.seat_seen


func _answer_pill(yes: bool) -> void:
	_asking_pill = false
	_pill_asked = true
	main.caption.stays = false
	if yes:
		GameState.take_pill()
		if GameState.pills >= 3:
			_live = false
			_refresh()
			main.ending("still_lines")
			return
		main.mutter("I take one without water. Everything goes a bit quieter.")
	else:
		main.mutter("Not today. I shut the cabinet.")
	_refresh()


## The mirror takes the whole screen until he looks away.
func _look_in_the_mirror() -> void:
	_looking = true
	want = {}
	main.set_prompt("")
	for o in _outlines:
		o.hide()
	var v := CloseViews.MirrorView.new(_beat)
	add_child(v)
	appear(v, 0.45)
	await wait(0.5)
	main.caption_y = main.CAPTION_LOW - 34.0
	main.mutter(_mirror_line())
	v.meet_his_eyes()
	await press("look away")
	main.caption.clear()
	vanish(v, 0.35)
	await wait(0.35)
	v.queue_free()
	main.caption_y = main.CAPTION_RECT.position.y
	_looking = false
	_refresh()


func _mirror_line() -> String:
	if GameState.seat_seen:
		return "I look calm. I look like there's nobody in there." if GameState.pills > 0 else LATER_LINES.get(_beat, LATER_LINES[7])
	return MIRROR_LINES.get(_beat, "God, your eyes. Don't look at them.")
