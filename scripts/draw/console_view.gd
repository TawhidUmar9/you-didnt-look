class_name ConsoleView
extends Node2D
## The metal console: three knobs, a needle each, levers, small lamps, a slot.
## Part two uses the same console when it was new, with one needle for all three.

signal turned(index: int)
signal all_green

const PANEL := Rect2(190, 120, 900, 420)
const KNOB_Y := 420.0
const SLOT := Rect2(490, 498, 300, 16)
const GREEN := Color("#93A08F")     # hardly a colour: two greys that lean apart
const RED := Color("#A58A84")
const SLIPS_TO := 0.4                # row C falls no further than this

var labels: Array = ["ROW A", "ROW B", "ROW C"]
var values: Array[float] = [0.12, 0.8, 0.3]
var zones: Array[Vector2] = [Vector2(0.55, 0.72), Vector2(0.28, 0.45), Vector2(0.62, 0.80)]
var single_needle := false
var needle := 0.1                    # for the single needle: shown position, 0..1
var live := false                    # accepts the player's hands
var selected := 0
var only := -1                       # when 0 or more, the one knob that turns
var powered := true
var slipping := 0.0                  # how fast row C falls towards AWAKE when nobody turns it

var _shown: Array[float] = [0.12, 0.8, 0.3]
var _needle_shown := 0.1
var _outlines: Array[Sketch] = []
var _dyn := Node2D.new()
var _held_for := 0.0
var _drag := -1
var _t := 0.0
var _tick := 0.0


func _init(names: Array = ["ROW A", "ROW B", "ROW C"], one_needle := false, worn := true) -> void:
	labels = names
	single_needle = one_needle
	var s := Sketch.new(401)
	add_child(s)
	s.fill_box(PANEL)
	s.box(PANEL)
	s.box(PANEL.grow(-16), Pen.tone(0.45), {"w": 0.6})
	for c: Vector2 in [Vector2(222, 152), Vector2(1058, 152), Vector2(222, 508), Vector2(1058, 508)]:
		s.ellipse(c, Vector2(6, 6), Pen.tone(0.7), {"neat": true, "w": 0.5, "rough": 0.3})
	if worn:
		# A hundred and fifty years of hands.
		s.hatch(Rect2(214, 440, 90, 70), Pen.tone(0.28), 13.0, 0.5, {"w": 0.4})
		s.hatch(Rect2(980, 150, 84, 60), Pen.tone(0.28), 12.0, 0.5, {"w": 0.4})
		s.path(Pen.curve([Vector2(700, 470), Vector2(742, 486), Vector2(792, 474)]), Pen.tone(0.4), {"neat": true, "w": 0.4})
	for i in 3:
		var k := knob_at(i)
		s.ellipse(k, Vector2(39, 39), Pen.INK, {"neat": true})
		for m in 9:
			var a := deg_to_rad(-225.0 + 270.0 * m / 8.0)
			s.line(k + Vector2.from_angle(a) * 49, k + Vector2.from_angle(a) * 57, Pen.tone(0.6), {"neat": true, "w": 0.45, "rough": 0.3})
		var l := UiStyle.label(labels[i], UiStyle.mono(), 21)
		l.size = Vector2(180, 26)
		l.position = k + Vector2(-90, 62)
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		add_child(l)
		var o := Sketch.new(420 + i)
		o.box(Rect2(k - Vector2(76, 68), Vector2(152, 160)), Pen.OCHRE, {"w": 0.55})
		o.hide()
		add_child(o)
		_outlines.append(o)
	if single_needle:
		_dial(s, Vector2(640, 306), 118.0)
	else:
		# A plate that says what he is turning.
		_word("DOSAGE BY ROW", Vector2(640, 158), 20, 0.85)
		for i in 3:
			_dial(s, dial_at(i), 82.0)
			_word("AWAKE", dial_at(i) + Vector2(-74, 16), 14, 0.6)
			_word("ASLEEP", dial_at(i) + Vector2(74, 16), 14, 0.6)
	# Levers between the knobs, for hands that know them.
	for x: float in [492.0, 788.0]:
		s.box(Rect2(x - 6, 372, 13, 86), Pen.tone(0.6), {"w": 0.55, "rough": 0.6})
		s.box(Rect2(x - 19, 392, 39, 17), Pen.INK, {"w": 0.7, "rough": 0.6})
	s.fill_box(SLOT, Color("#0c0c0e"))
	s.box(SLOT, Pen.INK, {"w": 0.8})
	_dyn.draw.connect(_draw_moving)
	add_child(_dyn)


func _word(text: String, at: Vector2, size: int, strength: float) -> void:
	var l := UiStyle.label(text, UiStyle.mono(), size, Pen.tone(strength))
	l.size = Vector2(260, 24)
	l.position = at - Vector2(130, 12)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	add_child(l)


func knob_at(i: int) -> Vector2:
	return Vector2(344 + i * 296, KNOB_Y - 14)


func dial_at(i: int) -> Vector2:
	return Vector2(344 + i * 296, 278)


func _dial(s: Sketch, c: Vector2, r: float) -> void:
	s.path(Pen.arc(c, Vector2(r, r), PI * 1.04, PI * 1.96))
	s.line(c + Vector2(-r, 0), c + Vector2(r, 2))


func set_values(v: Array[float]) -> void:
	values = v.duplicate()
	_shown = v.duplicate()


func is_green(i: int) -> bool:
	return values[i] >= zones[i].x and values[i] <= zones[i].y


func turn(i: int, by: float) -> void:
	if only >= 0 and i != only:
		return
	var v := clampf(values[i] + by, 0.0, 1.0)
	if is_equal_approx(v, values[i]):
		return
	values[i] = v
	_tick += absf(by)
	if _tick > 0.04:
		_tick = 0.0
		# In part two every sound is the stamp, and it never changes pitch.
		if single_needle:
			Sound.play("tap_stamp", -22.0)
		else:
			Sound.play("click", -18.0, 0.9 + 0.3 * v)
	turned.emit(i)


func select(i: int) -> void:
	selected = posmod(i, 3) if only < 0 else only


func _process(delta: float) -> void:
	_t += delta
	for i in 3:
		_shown[i] = lerpf(_shown[i], values[i], 1.0 - exp(-7.0 * delta))
	_needle_shown = lerpf(_needle_shown, needle, 1.0 - exp(-4.0 * delta))
	for i in 3:
		_outlines[i].visible = live and i == selected
	if live:
		var dir := Input.get_axis("move_down", "move_up")
		if dir != 0.0:
			turn(selected, dir * 0.42 * delta)
		var held := _drag == 2 or (dir != 0.0 and selected == 2)
		if slipping > 0.0 and not held and values[2] > SLIPS_TO:
			values[2] = maxf(SLIPS_TO, values[2] - slipping * delta)
		if not single_needle:
			var ok := is_green(0) and is_green(1) and is_green(2)
			_held_for = _held_for + delta if ok else 0.0
			if _held_for > 0.45:
				live = false
				all_green.emit()
	_dyn.queue_redraw()


func _unhandled_input(e: InputEvent) -> void:
	if not live:
		return
	if e.is_action_pressed("move_left"):
		select(selected - 1)
	elif e.is_action_pressed("move_right"):
		select(selected + 1)
	elif e is InputEventMouseButton:
		var i := _knob_under(get_global_mouse_position())
		if e.button_index == MOUSE_BUTTON_LEFT:
			_drag = i if e.pressed else -1
			if i >= 0:
				select(i)
		elif e.pressed and i >= 0 and e.button_index in [MOUSE_BUTTON_WHEEL_UP, MOUSE_BUTTON_WHEEL_DOWN]:
			select(i)
			turn(selected, 0.04 if e.button_index == MOUSE_BUTTON_WHEEL_UP else -0.04)
	elif e is InputEventMouseMotion and _drag >= 0:
		turn(_drag, (e.relative.x - e.relative.y) * 0.004)


func _knob_under(p: Vector2) -> int:
	for i in 3:
		if p.distance_to(to_global(knob_at(i))) < 74.0 * global_scale.x:
			return i
	return -1


## Everything that moves: knob marks, needles, the coloured ends of each dial, lamps.
func _draw_moving() -> void:
	for i in 3:
		var a := deg_to_rad(-225.0 + 270.0 * _shown[i])
		var k := knob_at(i)
		_dyn.draw_line(k + Vector2.from_angle(a) * 8, k + Vector2.from_angle(a) * 33, Pen.INK, 6.0)
	if single_needle:
		_draw_dial(Vector2(640, 306), 118.0, _needle_shown, Vector2(0.72, 1.0))
		var lit := powered and _needle_shown > 0.72
		_lamp(Vector2(820, 190), lit)
	else:
		for i in 3:
			_draw_dial(dial_at(i), 82.0, _shown[i], zones[i])
			_lamp(dial_at(i) + Vector2(104, -64), powered and is_green(i))


func _draw_dial(c: Vector2, r: float, v: float, zone: Vector2) -> void:
	var angle := func(x: float) -> float: return PI * (1.06 + 0.88 * x)
	var dim := 1.0 if powered else 0.35
	_dyn.draw_arc(c, r - 15, angle.call(0.0), angle.call(1.0), 24, Color(RED, 0.75 * dim), 5.0)
	_dyn.draw_arc(c, r - 15, angle.call(zone.x), angle.call(zone.y), 16, Pen.PAPER, 8.0)
	_dyn.draw_arc(c, r - 17, angle.call(zone.x), angle.call(zone.y), 16, Color(GREEN, dim), 15.0)
	var a: float = angle.call(clampf(v, 0.0, 1.0) if powered else 0.0)
	if powered and GameState.wobble > 0.0:
		a += 0.012 * sin(_t * 9.0 + c.x)
	_dyn.draw_line(c, c + Vector2.from_angle(a) * (r - 12), Pen.INK, 4.5)
	_dyn.draw_circle(c, 7.0, Pen.INK)


func _lamp(at: Vector2, on: bool) -> void:
	_dyn.draw_circle(at, 8.0, Pen.tone(0.85) if on else Pen.PAPER)
	_dyn.draw_arc(at, 9.0, 0, TAU, 14, Pen.tone(0.8), 3.0)
