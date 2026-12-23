class_name Hand
extends Node2D
## A close hand on the end of its arm, as in the author's sketches: a plain ball
## for Brandon and Ginny, a plain leaf for the grown-ups. No fingers, no thumb.
## Origin: the centre of the hand. The arm runs back along `arm_dir`.

enum Kind { ROUND, LEAF }

const BALL := 31.0
const WRIST := 12.5
const PEN := 4.6

var closed := false:         # around something: a leaf draws in, a ball stays a ball
	set(v):
		closed = v
		if is_inside_tree():
			create_tween().set_trans(Tween.TRANS_SINE).tween_property(self, "_shut", float(v), 0.22)
		else:
			_shut = float(v)
var tag := false             # the band on a farmed wrist

var _kind := Kind.ROUND
var _dir := Vector2.DOWN
var _len := 300.0
var _seed := 3
var _press := 0.0:           # 0 lifted .. 1 flat on the floor
	set(v):
		_press = v
		queue_redraw()
var _shut := 0.0:
	set(v):
		_shut = v
		queue_redraw()


func _init(kind := Kind.ROUND, arm_dir := Vector2(0, 1), arm_len := 300.0, size := 1.0, s := 3) -> void:
	_kind = kind
	_dir = arm_dir.normalized()
	_len = arm_len
	_seed = s
	var grown := 1.22 if kind == Kind.LEAF else 1.0
	scale = Vector2(size, size) * grown
	_len /= grown


## Hold something: it lies under the hand, and sticks out past it.
func grip(item: Node2D, at := Vector2.ZERO, angle := 0.0) -> void:
	item.show_behind_parent = true
	item.position = at
	item.rotation = angle
	item.scale /= scale.x
	add_child(item)
	closed = true


## A pencil, ready to draw. Its point is `reach()` away from the hand.
func grip_pencil(broken := 0) -> void:
	var p := Props.pencil(92.0 * scale.x, broken)
	grip(p, -_dir * 24.0, (-_dir).angle())


## From the centre of the hand to the tip of the pencil, or of the hand itself.
func reach() -> Vector2:
	return -_dir * scale.x * (70.0 if closed else BALL if _kind == Kind.ROUND else 50.0)


## The outline of a hand that points along -y: a long egg, narrow at the tip.
static func leaf(tip: float, r: float, heel: float) -> PackedVector2Array:
	var out := PackedVector2Array()
	for i in 33:
		var a := TAU * i / 32.0
		out.append(Vector2(r * sin(a) * (1.0 + 0.3 * cos(a)), lerpf(-tip, heel, 0.5 + 0.5 * cos(a))))
	return out


func _draw() -> void:
	var t := Tube.new()
	var turn := _dir.angle() - PI / 2
	var along := func(a: float, b: float) -> PackedVector2Array: return PackedVector2Array([_dir * a, _dir * lerpf(a, b, 0.5), _dir * b])
	var arm: PackedVector2Array = along.call(12.0, maxf(_len, 40.0))
	var sleeve := 1.28 if _kind == Kind.LEAF else 1.0
	var arm_r := Tube.taper(WRIST * sleeve, WRIST * 1.45 * sleeve, 3)
	t.add(arm, arm_r, Pen.INK, PEN, _seed, 0)
	t.add(arm, arm_r, Pen.PAPER, 0.0, 1, 0)
	if tag:
		var across := Vector2(-_dir.y, _dir.x) * WRIST * 1.15
		for y: float in [46.0, 60.0]:
			t.line(PackedVector2Array([_dir * y - across, _dir * (y + 2), _dir * y + across]), 3.8, Pen.INK, _seed)
	t.draw(self)
	var flat := Vector2(1.0 + 0.07 * _press, 1.0 - 0.09 * _press)
	var shape: PackedVector2Array
	if _kind == Kind.ROUND:
		shape = Pen.arc(Vector2.ZERO, Vector2(BALL, BALL * 0.94) * flat, 0.0, TAU, 30)
	else:
		shape = leaf(lerpf(50.0, 32.0, _shut), lerpf(20.0, 23.0, _shut), 30.0)
	for i in shape.size():
		shape[i] = shape[i].rotated(turn)
	Hand.blob(self, shape, PEN, _seed)


## A closed plain shape: paper inside, one pen line around it.
static func blob(on: CanvasItem, shape: PackedVector2Array, w: float, s: int, ink := Pen.INK, paper := Pen.PAPER) -> void:
	on.draw_colored_polygon(shape.slice(0, shape.size() - 1), paper)
	var t := Tube.new()
	t.line(shape, w, ink, s)
	t.draw(on)


## The hand comes down on whatever it is lying on, and lifts.
func tap(depth := 7.0) -> void:
	var tw := create_tween()
	tw.tween_property(self, "_press", 1.0, 0.05)
	tw.parallel().tween_property(self, "position:y", position.y + depth * 0.6, 0.05)
	tw.tween_property(self, "_press", 0.0, 0.14)
	tw.parallel().tween_property(self, "position:y", position.y, 0.14)


## The hand wanders over the floor, tracing something.
func trace(points: Array, sec: float) -> Tween:
	var tw := create_tween().set_trans(Tween.TRANS_SINE)
	for p: Vector2 in points:
		tw.tween_property(self, "position", p, sec / points.size())
	return tw
