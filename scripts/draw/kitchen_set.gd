class_name KitchenSet
extends Node2D
## The kitchen, drawn by code: a table, two chairs, a cup of pencils, a child's
## drawings on every wall, a window, a light switch, the front door.

const TABLE_Y := 470.0            # where plates stand
const LEFT_X := 430.0             # her place
const RIGHT_X := 800.0            # his place
const WINDOW := Rect2(560, 118, 170, 150)
const SWITCH := Vector2(1002, 330)
const DOOR := Rect2(1060, 196, 118, 392)

var him: Puppet
var her: Puppet                   # the daughter; only ever his memory
var table: Sketch
var plate_left: Node2D
var plate_right: Node2D
var steak_left: Node2D
var steak_right: Node2D
var steam: Steam
var cup: Node2D
var drawing: Page                 # her drawing, on the table
var chair_left: Node2D
var chair_right: Node2D
var chair_left_in: Node2D         # pushed in, unused
var fork: Node2D                  # lying on the table, when nobody holds it
var her_drawing := true
var wall_pages: Array[Page] = []

var _view: Node2D
var _night: Polygon2D
var _rain: Rain
var _tip: Array[Vector2] = [Vector2.ZERO, Vector2.ZERO]    # the ends of his knife and fork
var _turn: Array[float] = [0.0, 0.0]
var _morsel: Sketch
var _holding := false
var _t := 0.0


func _init() -> void:
	_build_room()
	chair_left = _add(Props.chair(0.86), Vector2(LEFT_X, 470))
	chair_right = _add(Props.chair(0.95), Vector2(RIGHT_X, 470))
	chair_left_in = _add(Props.chair(0.86, true), Vector2(LEFT_X, 470))
	chair_left_in.hide()
	her = Puppet.new("daughter", 0.82)
	her.rate = 1.4
	_add(her, Vector2(LEFT_X, 486))
	him = Puppet.new("player", 0.82)
	him.use_guilt = true
	him.legs = true
	him.pocket_pencil = GameState.has_pencil
	_add(him, Vector2(RIGHT_X, 520))
	_build_table()
	plate_left = _add(Props.plate(0.85), Vector2(LEFT_X + 96, TABLE_Y + 4))
	steak_left = _add(Props.steak(0, 0.8), Vector2(LEFT_X + 96, TABLE_Y))
	plate_right = _add(Props.plate(), Vector2(RIGHT_X - 6, TABLE_Y + 6))
	steak_right = _add(Props.steak(), Vector2(RIGHT_X - 6, TABLE_Y + 2))
	steam = Steam.new()
	_add(steam, Vector2(RIGHT_X - 6, TABLE_Y - 12))
	cup = _add(Props.pencil_cup(5), Vector2(628, TABLE_Y - 6))
	drawing = Page.new(["hers"], true, true)
	drawing.scale = Vector2(0.27, 0.15)
	drawing.rotation = -0.05
	_add(drawing, Vector2(LEFT_X - 32, TABLE_Y + 6))
	fork = Props.fork(0.9)
	fork.rotation = 0.9
	_add(fork, Vector2(RIGHT_X + 88, TABLE_Y - 2))
	# She draws the same line, over and over.
	her.arms_over()
	her.hold(Puppet.RIGHT, Props.pencil(50), Vector2(10, 0), 2.35)
	her.look(Vector2(-3, 9), -0.05, 0.01)
	take_up()


func _add(n: Node2D, at: Vector2) -> Node2D:
	n.position = at
	add_child(n)
	return n


func _build_room() -> void:
	var s := Sketch.new(301)
	add_child(s)
	s.line(Vector2(78, 62), Vector2(1204, 66), Pen.tone(0.75))
	s.line(Vector2(80, 60), Vector2(76, 592), Pen.tone(0.75))
	s.line(Vector2(1202, 62), Vector2(1206, 590), Pen.tone(0.75))
	s.line(Vector2(76, 588), Vector2(1206, 592), Pen.tone(0.75))
	# The window. Through it: the fence and the wall. No sky.
	_view = Node2D.new()
	add_child(_view)
	var v := Sketch.new(302)
	_view.add_child(v)
	v.hatch(WINDOW.grow(-6), Pen.tone(0.26), 15.0, 0.4, {"w": 0.4, "neat": true})
	v.line(WINDOW.position + Vector2(4, 108), WINDOW.position + Vector2(166, 104), Pen.tone(0.6), {"w": 0.5})
	v.line(WINDOW.position + Vector2(4, 126), WINDOW.position + Vector2(166, 124), Pen.tone(0.6), {"w": 0.5})
	for i in 4:
		v.line(WINDOW.position + Vector2(22 + i * 42, 90), WINDOW.position + Vector2(20 + i * 42, 146), Pen.tone(0.65), {"w": 0.6})
	_night = Polygon2D.new()
	_night.polygon = PackedVector2Array([WINDOW.position, Vector2(WINDOW.end.x, WINDOW.position.y), WINDOW.end, Vector2(WINDOW.position.x, WINDOW.end.y)])
	_night.color = Color(0.05, 0.05, 0.06, 0.72)
	_night.hide()
	add_child(_night)
	var f := Sketch.new(303)
	add_child(f)
	f.box(WINDOW)
	f.line(Vector2(WINDOW.get_center().x, WINDOW.position.y), Vector2(WINDOW.get_center().x + 2, WINDOW.end.y), Pen.INK, {"w": 0.7})
	# A child's drawings on every wall, all of them yellow at the edges.
	var kinds := ["home", "person", "tree", "scrawl", "person", "home", "tree", "person", "scrawl"]
	var places := [Vector2(140, 160), Vector2(232, 128), Vector2(326, 176), Vector2(168, 292), Vector2(266, 282),
		Vector2(498, 142), Vector2(812, 140), Vector2(904, 176), Vector2(966, 130)]
	for i in kinds.size():
		var p := Page.new([kinds[i]], true, true)
		p.scale = Vector2(0.165, 0.165)
		p.rotation = 0.09 * Pen.rnd(i, 17)
		p.modulate = Color(1, 1, 1, 0.75)
		_add(p, places[i])
		wall_pages.append(p)
	# Light switch and front door.
	f.box(Rect2(SWITCH - Vector2(13, 19), Vector2(26, 38)), Pen.INK, {"w": 0.6, "rough": 0.5})
	f.line(SWITCH + Vector2(0, -8), SWITCH + Vector2(0, 2), Pen.INK, {"w": 0.9, "neat": true, "rough": 0.2})
	f.box(DOOR)
	f.ellipse(Vector2(DOOR.position.x + 18, 404), Vector2(6, 6), Pen.INK, {"neat": true, "w": 0.7, "rough": 0.2})


func _build_table() -> void:
	table = Sketch.new(304)
	add_child(table)
	table.fill(PackedVector2Array([Vector2(292, 446), Vector2(938, 446), Vector2(996, 506), Vector2(234, 506)]))
	table.fill_box(Rect2(236, 500, 758, 90))
	table.line(Vector2(292, 446), Vector2(938, 448))
	table.line(Vector2(938, 446), Vector2(998, 506))
	table.line(Vector2(996, 506), Vector2(234, 508))
	table.line(Vector2(234, 506), Vector2(292, 446))
	table.line(Vector2(236, 528), Vector2(994, 526), Pen.tone(0.8), {"w": 0.8})
	for x: float in [262.0, 966.0]:
		table.line(Vector2(x, 528), Vector2(x + 2, 622))
		table.line(Vector2(x + 22, 528), Vector2(x + 20, 620), Pen.tone(0.8), {"w": 0.8})


# ---- eating ----------------------------------------------------------------

const UTENSIL := 44.0             # from his hand to the neck of the fork, in units
const REST := [[Vector2(718, 404), -0.16], [Vector2(916, 404), 0.16]]      # upright in his hands
const STEAK := Vector2(822, 466)


## He sits at the plate, knife and fork in his hands.
func take_up() -> void:
	_holding = true
	fork.hide()
	him.arms_over()
	var f := Props.fork(0.9)
	_morsel = Sketch.new(75)
	_morsel.fill(PackedVector2Array([Vector2(-8, -40), Vector2(6, -43), Vector2(9, -30), Vector2(-6, -27)]))
	_morsel.path(PackedVector2Array([Vector2(-8, -40), Vector2(6, -43), Vector2(9, -30), Vector2(-6, -27), Vector2(-8, -40)]), Pen.INK, {"neat": true, "w": 0.7, "rough": 0.3})
	_morsel.hide()
	f.add_child(_morsel)
	him.hold(Puppet.LEFT, Props.knife(0.9), Vector2(0, -UTENSIL))
	him.hold(Puppet.RIGHT, f, Vector2(0, -UTENSIL))
	for i in 2:
		_aim(i, REST[i][0], REST[i][1])


## Both hands empty again, and the fork back on the table.
func put_down() -> void:
	if not _holding:
		return
	_holding = false
	for i in 2:
		him.drop(i)
		him.arm_rest(i, 0.5)
	fork.show()
	him.arms_over(false)


## Put the end of the knife (LEFT) or the fork (RIGHT) at `tip`. His arm follows.
func _aim(side: int, tip: Vector2, angle: float) -> void:
	_tip[side] = tip
	_turn[side] = angle
	var length := UTENSIL * him.art_scale() + 28.0
	him.set_arm(side, him.units(tip - Vector2(sin(angle), -cos(angle)) * length))
	him.turn_held(side, angle)


func _move(side: int, tip: Vector2, angle: float, sec: float) -> Tween:
	var from := _tip[side]
	var was := _turn[side]
	var tw := create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	tw.tween_method(func(v: float): _aim(side, from.lerp(tip, v), lerpf(was, angle, v)), 0.0, 1.0, sec)
	return tw


## How much of the steak is gone, 0 to 3.
func set_cuts(n: int) -> void:
	var at := steak_right.position
	var i := steak_right.get_index()
	steak_right.queue_free()
	steak_right = Props.steak(n)
	steak_right.position = at
	add_child(steak_right)
	move_child(steak_right, i)
	if n >= 3:
		steam.strength = 0.35


## The fork goes in, the knife goes back and forth, and a piece comes away.
## `left`: how many cuts the steak shows afterwards.
func cut(left: int, db := -10.0) -> void:
	var at := STEAK - Vector2(14.0 * (left - 1), 0)
	him.look(Vector2(0, 7), 0.0, 0.4)
	_move(Puppet.RIGHT, at, -2.25, 0.42)
	await _move(Puppet.LEFT, at + Vector2(-16, -2), 2.2, 0.42).finished
	Sound.play("fork", db, randf_range(0.95, 1.05))
	for i in 3:
		await _move(Puppet.LEFT, at + Vector2(-16.0 + (9.0 if i % 2 == 0 else -7.0), 2), 2.2, 0.13).finished
	set_cuts(left)
	_morsel.show()
	_move(Puppet.LEFT, REST[0][0], REST[0][1], 0.5)


## How far the fork has come from the plate (0) to his mouth (1). It shakes a
## little on the way, less when he has taken something for it.
func lift(done: float) -> void:
	var from := STEAK
	var to := him.mouth_point() + Vector2(6, 0)
	var arc := sin(PI * done) * Vector2(34, 6)
	var nerves := sin(PI * minf(done * 1.1, 1.0)) * 4.0 * (1.0 - GameState.shown_numb()) * GameState.shown_guilt()
	var shiver := Vector2(Pen.noise(_t * 5.0, 3), Pen.noise(_t * 5.0, 9)) * nerves
	_aim(Puppet.RIGHT, from.lerp(to, done) + arc + shiver, lerpf(-2.25, -1.15, smoothstep(0.0, 0.8, done)))
	him.mouth = 0.62 * smoothstep(0.72, 0.95, done)


## The piece is gone. The fork goes back to its place while he chews.
func swallow(quiet := false) -> void:
	_morsel.hide()
	him.mouth = 0.0
	him.look(Vector2(0, 3), 0.0, 0.5)
	_move(Puppet.RIGHT, REST[1][0], REST[1][1], 0.6)
	await get_tree().create_timer(0.2, false).timeout
	if not quiet:
		Sound.play("fork_down", -26.0, 1.2)
	# Nobody has to wait for him to finish chewing.
	him.chew(3).finished.connect(func(): him.look(Vector2.ZERO, 0.0, 0.4))
	await get_tree().create_timer(0.45, false).timeout


## The fork goes back down with the piece still on it.
func give_up() -> void:
	him.mouth = 0.0
	him.look(Vector2(0, 5), 0.0, 0.5)
	await _move(Puppet.RIGHT, STEAK, -2.25, 0.6).finished
	_morsel.hide()
	set_cuts(0)
	_move(Puppet.RIGHT, REST[1][0], REST[1][1], 0.5)


## One whole mouthful, from the plate to the last chew.
func bite(left: int, db := -10.0, quiet := false) -> void:
	await cut(left, db)
	await get_tree().create_timer(0.12, false).timeout
	var up := create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	up.tween_method(lift, 0.0, 1.0, 0.75)
	await up.finished
	await get_tree().create_timer(0.08, false).timeout
	await swallow(quiet)


## Two hands flat on the table, for a morning without a plate to hide behind.
static func hands_on_table(p: Puppet, spread := 58.0) -> void:
	p.arms_over()
	p.set_arm(Puppet.LEFT, p.units(Vector2(p.position.x - spread, TABLE_Y + 8)))
	p.set_arm(Puppet.RIGHT, p.units(Vector2(p.position.x + spread, TABLE_Y + 8)))


func _process(delta: float) -> void:
	_t += delta
	if her.visible and her_drawing:
		her.set_arm(Puppet.LEFT, her.units(Vector2(LEFT_X - 66, TABLE_Y + 6)))
		her.set_arm(Puppet.RIGHT, her.units(Vector2(LEFT_X + 4 + 13.0 * sin(_t * 2.3), TABLE_Y - 14 + 5.0 * sin(_t * 3.7))))


func set_night(on := true) -> void:
	_night.visible = on


## Rain on the window.
func set_rain(on := true) -> void:
	if on and _rain == null:
		_rain = Rain.new(WINDOW.grow(-5), 46, 0.8)
		_rain.on_glass = true
		add_child(_rain)
		move_child(_rain, _night.get_index() + 1)
	if _rain:
		_rain.visible = on


## No daughter, no second plate. One chair, or hers pushed in under the table.
func empty_her_place(show_chair := false) -> void:
	her.hide()
	plate_left.hide()
	steak_left.hide()
	chair_left.hide()
	chair_left_in.visible = show_chair


func dust() -> void:
	var i := cup.get_index()
	var at := cup.position
	cup.queue_free()
	cup = Props.pencil_cup(4, true)
	cup.position = at
	add_child(cup)
	move_child(cup, i)


## The last morning: the window shows the sky over a low fence, and a pale moon.
func open_sky() -> void:
	for c in _view.get_children():
		c.queue_free()
	var sky := Sketch.new(310)
	_view.add_child(sky)
	sky.fill_box(WINDOW, Color("#3a3a3e"))
	var moon := Moon.new(21, 1.0)
	moon.strength = 0.75
	moon.position = WINDOW.position + Vector2(122, 44)
	_view.add_child(moon)
	var low := Sketch.new(311)
	_view.add_child(low)
	low.line(WINDOW.position + Vector2(4, 118), WINDOW.position + Vector2(166, 114), Pen.tone(0.7), {"w": 0.5})
	low.line(WINDOW.position + Vector2(4, 132), WINDOW.position + Vector2(166, 130), Pen.tone(0.7), {"w": 0.5})
	for i in 4:
		low.line(WINDOW.position + Vector2(22 + i * 42, 102), WINDOW.position + Vector2(20 + i * 42, 146), Pen.tone(0.75), {"w": 0.6})
