class_name Puppet
extends Node2D
## One of the author's characters as a jointed figure: a head, a body, two arms
## that reach, and two legs that walk. As plain as the author's sketches: one
## outline for each part, empty eyes, no fingers. What tells them apart is his
## three spikes of hair, Brandon's flat bald head and band, Ginny's cloud of hair
## and twin tails, the daughter's chubby cheeks.
##
## Origin: bottom centre. Everything is drawn in "units": 100 is one head wide.
## Sides are as seen on screen: LEFT is the viewer's left.

enum Breath { HERD, OWN, HELD }
enum { LEFT, RIGHT }

## Everyone on the drug breathes at this rate (radians a second), all in phase.
const HERD_RATE := 0.9
const SIDE := [-1.0, 1.0]

## unit: how wide the head is on screen at size 1. h: shoulders above the ground.
## t: length of the body. sh, hip: half widths. arm: upper and lower. r: arm radius.
## rest: where a hanging hand is, from the shoulder. mouth: from the neck.
const WHO := {
	"player": {"unit": 130.0, "h": 153.0, "t": 92.0, "sh": 45.0, "hip": 51.0, "arm": [44.0, 42.0], "r": 8.2, "leg": 10.0,
		"rest": Vector2(9, 82), "mouth": Vector2(0, -15), "eyes": [Vector2(-19, -45), Vector2(19, -45)]},
	"brandon": {"unit": 100.0, "h": 128.0, "t": 74.0, "sh": 36.0, "hip": 33.0, "arm": [43.0, 43.0], "r": 6.4, "leg": 7.0,
		"rest": Vector2(5, 76), "mouth": Vector2(0, -15), "eyes": [Vector2(-18, -55), Vector2(18, -55)]},
	"ginny": {"unit": 100.0, "h": 129.0, "t": 78.0, "sh": 37.0, "hip": 45.0, "arm": [38.0, 37.0], "r": 6.6, "leg": 7.0,
		"rest": Vector2(12, 68), "mouth": Vector2(0, -12), "eyes": [Vector2(-17, -50), Vector2(17, -50)]},
	"daughter": {"unit": 80.0, "h": 134.0, "t": 84.0, "sh": 36.0, "hip": 56.0, "arm": [38.0, 38.0], "r": 7.0, "leg": 8.0,
		"rest": Vector2(16, 66), "mouth": Vector2(0, -15), "eyes": [Vector2(-17, -55), Vector2(17, -55)]},
	"stranger": {"unit": 100.0, "h": 134.0, "t": 80.0, "sh": 45.0, "hip": 42.0, "arm": [43.0, 41.0], "r": 8.0, "leg": 9.0,
		"rest": Vector2(5, 78), "mouth": Vector2(0, -15), "eyes": [Vector2(-18, -50), Vector2(18, -50)]},
	"inspector": {"unit": 82.0, "h": 298.0, "t": 176.0, "sh": 64.0, "hip": 70.0, "arm": [74.0, 70.0], "r": 14.0, "leg": 17.0,
		"rest": Vector2(10, 138), "mouth": Vector2(0, -14), "eyes": [Vector2(-18, -42), Vector2(18, -42)]},
}
const SHADE := Color("#2a2a2e")
const SILHOUETTE := Color("#303036")

var kind := ""
var breath := Breath.OWN
var rate := 1.9            # radians a second, for Breath.OWN
var use_guilt := false     # the scientist breathes faster with guilt
var blinks := true
var shake := 0.0           # pixels of tremble, for one figure only
var walking := false       # set by whoever moves him, or noticed from the movement
var climbing := false      # hands and feet on a ladder
var running := false       # longer steps, bent elbows
var facing := 0.0          # -1 left .. 1 right, while he stands still
var mouth := 0.0           # 0 closed .. 1 open
var gaze := Vector2.ZERO   # -1..1, where the eyes are turned
var asleep := false:
	set(v):
		asleep = v
		_layout()
var legs := false:         # draw him down to his feet
	set(v):
		legs = v
		_rebuild()
var pocket_pencil := false:
	set(v):
		pocket_pencil = v
		_rebuild()

var _smile := 0.0
var _smile_tween: Tween
var _who := ""
var _spec: Dictionary
var _covered := false
var _k := 1.0
var _w := 1.0              # pen weight, in units, for this size
var _silhouette := false

var _pivot := Node2D.new()
var _legs := Node2D.new()
var _body := Node2D.new()
var _head := Node2D.new()
var _tails := Node2D.new()
var _skull := Node2D.new()
var _face := Node2D.new()
var _eyes_open: Sketch
var _eyes_shut: Sketch
var _look_node := Node2D.new()
var _band := Node2D.new()
var _hair := Node2D.new()
var _arms: Array[Node2D] = []
var _grips: Array[Node2D] = []
var _hands: Array[Node2D] = []

var _phase := 0.0
var _t := 0.0
var _blink_at := 2.0
var _blink_end := 0.0
var _shake_t := 0.0
var _shake_v := Vector2.ZERO
var _head_shift := Vector2.ZERO
var _head_tilt := 0.0

var _pose := [Vector2.ZERO, Vector2.ZERO]     # where a posed hand is, in units
var _blend := [0.0, 0.0]                      # 0 at rest .. 1 posed
var _arm_tween: Array = [null, null]
var _hand_at := [Vector2.ZERO, Vector2.ZERO]  # where each hand ended up
var _step := 0.0
var _stride := 0.0         # 0 standing .. 1 walking
var _turn := 0.0
var _last_pos := Vector2.INF
var _still_for := 1.0
var _drawn_key := []


func _init(art := "player", size := 1.0) -> void:
	add_child(_pivot)
	for n: Node2D in [_legs, _body, _head]:
		_pivot.add_child(n)
	for n: Node2D in [_tails, _skull, _face, _hair]:
		_head.add_child(n)
	_face.add_child(_look_node)
	_head.add_child(_band)
	_look_node.draw.connect(_draw_look)
	_legs.draw.connect(_draw_legs)
	for i in 2:
		var arm := Node2D.new()
		arm.draw.connect(_draw_arm.bind(i))
		_pivot.add_child(arm)
		_arms.append(arm)
		var grip := Node2D.new()
		arm.add_child(grip)
		_grips.append(grip)
		var k := Node2D.new()
		k.draw.connect(_draw_hand.bind(i))
		arm.add_child(k)
		_hands.append(k)
	_k = size
	set_art(art)


## "player", "daughter", "stranger", "inspector", and for the farmed: "brandon"
## and "ginny_covered" with the band over the eyes, "brandon_eyes" and "ginny" without.
func set_art(art: String, size := -1.0) -> void:
	var was := _covered and _who != ""
	kind = art
	if size > 0.0:
		_k = size
	_who = art.trim_suffix("_eyes").trim_suffix("_covered")
	_covered = art in ["brandon", "ginny_covered", "stranger"]
	_spec = WHO[_who]
	_rebuild()
	# The band is pushed up off the face, or pulled down over it.
	if is_inside_tree() and was != _covered:
		_band.show()
		_band.position.y = -34.0 if _covered else 0.0
		_band.modulate.a = 1.0
		var tw := create_tween().set_trans(Tween.TRANS_SINE)
		tw.tween_property(_band, "position:y", 0.0 if _covered else -40.0, 0.28)
		if not _covered:
			tw.tween_property(_band, "modulate:a", 0.0, 0.12)


## A tall shape without a face, as Brandon sees people through the drug.
func as_silhouette(on := true) -> void:
	_silhouette = on
	_rebuild()


func look(shift: Vector2, tilt := 0.0, sec := 0.6) -> void:
	var tw := create_tween().set_parallel().set_trans(Tween.TRANS_SINE)
	tw.tween_property(self, "_head_shift", shift, sec)
	tw.tween_property(self, "_head_tilt", tilt, sec)
	# The eyes get there first.
	tw.tween_property(self, "gaze", Vector2(clampf(shift.x / 12.0, -1, 1), clampf(shift.y / 10.0, -1, 1)), sec * 0.5)


## Keep the tired eyes, head and posture. He gets a mouth, and it lifts a little.
func soften(amount: float, sec := 1.4) -> void:
	if _smile_tween:
		_smile_tween.kill()
	_smile_tween = create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	_smile_tween.tween_property(self, "_smile", amount, sec)


# ---- arms ------------------------------------------------------------------

## Reach for a point, in units from the bottom centre (x right, y up is negative).
func arm(side: int, to: Vector2, sec := 0.6) -> Tween:
	if _blend[side] <= 0.001:
		_pose[side] = _rest(side)
	_blend[side] = 1.0
	return _tween_arm(side, _pose[side], to, sec)


## Reach for a point given in the space this figure stands in.
func arm_to(side: int, point: Vector2, sec := 0.6) -> Tween:
	return arm(side, units(point), sec)


## Put a hand somewhere at once.
func set_arm(side: int, to: Vector2) -> void:
	if _arm_tween[side]:
		_arm_tween[side].kill()
	_blend[side] = 1.0
	_pose[side] = to
	_layout()


## Let it hang again.
func arm_rest(side: int, sec := 0.6) -> Tween:
	if _arm_tween[side]:
		_arm_tween[side].kill()
	var tw := create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	tw.tween_method(func(v: float): _blend[side] = v, _blend[side], 0.0, sec)
	_arm_tween[side] = tw
	return tw


## Both hands go to the band over the eyes, and come down again.
func hands_to_band() -> void:
	var y: float = -_spec["h"] + (-56.0 if _who != "ginny" else -49.0)
	for i in 2:
		arm(i, Vector2(SIDE[i] * 49.0, y + 10.0), 0.22)
	await get_tree().create_timer(0.62, false).timeout
	for i in 2:
		arm_rest(i, 0.55)


## The hand comes down on something, and lifts.
func tap_hand(side: int, depth := 7.0) -> void:
	var from: Vector2 = _pose[side]
	if _arm_tween[side]:
		_arm_tween[side].kill()
	var tw := create_tween()
	tw.tween_method(func(v: Vector2): _pose[side] = v, from, from + Vector2(0, depth), 0.05)
	tw.tween_method(func(v: Vector2): _pose[side] = v, from + Vector2(0, depth), from, 0.14)
	_arm_tween[side] = tw


## Put something in a hand. It goes wherever the hand goes. `at`: where its own
## origin is from the hand, in units, before it is turned by `angle`.
func hold(side: int, item: Node2D, at := Vector2.ZERO, angle := 0.0) -> void:
	drop(side)
	if item.get_parent():
		item.get_parent().remove_child(item)
	item.position = at
	# Things keep their own size, whatever the size of the figure.
	item.scale /= maxf(art_scale(), 0.01)
	var turned := Node2D.new()
	turned.rotation = angle
	turned.add_child(item)
	_grips[side].add_child(turned)
	_drawn_key = []


func turn_held(side: int, angle: float) -> void:
	if _grips[side].get_child_count() > 0:
		(_grips[side].get_child(0) as Node2D).rotation = angle


func drop(side: int) -> void:
	for c in _grips[side].get_children():
		_grips[side].remove_child(c)
		c.queue_free()
	_drawn_key = []


## Arms in front of whatever is drawn after him: a table he sits at.
func arms_over(on := true) -> void:
	for a in _arms:
		a.z_index = 1 if on else 0


## Where a hand is, in the space this figure stands in.
func hand_at(side: int) -> Vector2:
	return position + _hand_at[side] * art_scale()


## A point of that space, in units.
func units(p: Vector2) -> Vector2:
	return (p - position) / art_scale()


func _tween_arm(side: int, from: Vector2, to: Vector2, sec: float) -> Tween:
	if _arm_tween[side]:
		_arm_tween[side].kill()
	var tw := create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	tw.tween_method(func(v: Vector2): _pose[side] = v, from, to, maxf(sec, 0.01))
	_arm_tween[side] = tw
	return tw


## Where a hand hangs, or swings.
func _rest(side: int) -> Vector2:
	var s: float = SIDE[side]
	var sh := _shoulder(side)
	var r: Vector2 = _spec["rest"]
	if climbing:
		return Vector2(s * 15.0, sh.y - 26.0 + 24.0 * sin(_step + (0.0 if side == LEFT else PI)))
	# The farmed ones stand with their hands folded in front of them.
	if _covered and _stride < 0.05:
		return Vector2(s * 1.0, sh.y + r.y - 4.0)
	var at := sh + Vector2(s * r.x, r.y)
	if _stride > 0.01:
		var swing := sin(_step + (0.0 if side == LEFT else PI))
		var big := 1.6 if running else 1.0
		at.x += -swing * 25.0 * big * _stride * signf(_turn if absf(_turn) > 0.05 else 1.0) + 6.0 * _turn * _stride
		at.y -= (absf(swing) * 7.0 * big + (24.0 if running else 0.0)) * _stride
	return at


func _shoulder(side: int) -> Vector2:
	return Vector2(SIDE[side] * (_spec["sh"] + _spec["r"] * 0.5 - 5.0 * absf(_turn) * _stride), -_spec["h"] - _lift() + _spec["r"] + 3.0)


func _lift() -> float:
	return _spec["t"] * 0.028 * sin(_phase)


# ---- sizes -----------------------------------------------------------------

func art_scale() -> float:
	return _k * _spec["unit"] / 100.0


## From the bottom of the body up to the shoulders.
func shoulder_height() -> float:
	return _spec["h"] * art_scale()


func head_top() -> Vector2:
	return Vector2(0, -(_spec["h"] + 140.0) * art_scale())


## Where the mouth is, in the space this figure stands in.
func mouth_point() -> Vector2:
	return position + (Vector2(0, -_spec["h"]) + _spec["mouth"] + _head_shift * 0.45) * art_scale()


## Two people breathing as one.
func breathe_with(other: Puppet) -> void:
	_phase = other._phase
	rate = other.rate


static func herd_breath() -> float:
	return sin(Time.get_ticks_msec() / 1000.0 * HERD_RATE)


# ---- every frame -----------------------------------------------------------

func _process(delta: float) -> void:
	_t += delta
	match breath:
		Breath.HERD:
			_phase = Time.get_ticks_msec() / 1000.0 * HERD_RATE
		Breath.OWN:
			var g := GameState.shown_guilt() if use_guilt else 0.0
			var n := GameState.shown_numb() if use_guilt else 0.0
			_phase += delta * lerpf(rate + g * 3.4, HERD_RATE, n)
		Breath.HELD:
			pass
	if shake > 0.0:
		_shake_t += delta
		if _shake_t > 0.06:
			_shake_t = 0.0
			_shake_v = Vector2(randf_range(-1, 1), randf_range(-1, 1)) * minf(shake, 0.55)
	else:
		_shake_v = Vector2.ZERO
	if _t > _blink_at:
		_blink_end = _t + 0.13
		_blink_at = _t + randf_range(2.2, 5.5)
	_feel_the_ground(delta)
	_layout()


## Steps follow the distance covered, so that the feet do not slide.
func _feel_the_ground(delta: float) -> void:
	var moved := Vector2.ZERO if _last_pos == Vector2.INF else position - _last_pos
	_last_pos = position
	if moved.length() > 120.0:
		moved = Vector2.ZERO        # a cut, not a step
	var going := absf(moved.x) > 0.02 or (climbing and absf(moved.y) > 0.02)
	_still_for = 0.0 if going or walking else _still_for + delta
	var walk := _still_for < 0.09
	_stride = move_toward(_stride, 1.0 if walk else 0.0, delta * 7.0)
	var reach := (30.0 if running else 19.0) * art_scale()
	if climbing:
		_step += absf(moved.y) * PI / (46.0 * art_scale())
	elif going:
		_step += absf(moved.x) * PI / (2.0 * reach)
	elif walking:
		_step += delta * 8.0
	var toward := facing
	if walk and absf(moved.x) > 0.02 and not climbing:
		toward = signf(moved.x)
	elif walk and not climbing:
		toward = _turn
	_turn = lerpf(_turn, toward, 1.0 - exp(-9.0 * delta))


func _layout() -> void:
	if _spec.is_empty():
		return
	var k := art_scale()
	var h: float = _spec["h"]
	var lift := _lift()
	var bob := absf(cos(_step)) * (3.4 if running else 2.0) * _stride if not climbing else 0.0
	_pivot.position = _shake_v + Vector2(0, -bob * k)
	_pivot.scale = Vector2(k, k)
	# The body swells upward from the hips. The head rides on the shoulders.
	var hip: float = -(h - _spec["t"]) if legs else 0.0
	_body.position.y = hip
	_body.scale = Vector2(1.0, 1.0 + lift / (h + hip))
	_body.rotation = _turn * _stride * (0.09 if running else 0.03)
	var neck := Vector2(_turn * _stride * (12.0 if running else 4.0), -h - lift)
	_head.position = neck + _head_shift * 0.45 / maxf(k, 0.4)
	_head.rotation = _head_tilt + _turn * _stride * (0.05 if running else 0.0)
	_face.position = Vector2(8.5 * _turn, 0) + gaze * Vector2(5.0, 4.0)
	_hair.position.x = 2.5 * _turn
	_tails.rotation = -0.05 * _turn * _stride * (2.0 if running else 1.0) + 0.012 * sin(_phase * 0.7) - _head_tilt * 0.6
	var shut := asleep or (blinks and _t < _blink_end)
	if _eyes_open:
		_eyes_open.visible = not shut and not _covered and not _silhouette
		_eyes_shut.visible = shut and not _covered and not _silhouette
	# The far arm goes behind the body when he walks.
	for i in 2:
		var behind: bool = _stride > 0.3 and _blend[i] < 0.5 and SIDE[i] * _turn > 0.25 and not climbing
		var want := _body.get_index() if behind else -1
		if behind and _arms[i].get_index() > _body.get_index():
			_pivot.move_child(_arms[i], want)
		elif not behind and _arms[i].get_index() < _body.get_index():
			_pivot.move_child(_arms[i], -1)
	for i in 2:
		_hand_at[i] = _rest(i).lerp(_pose[i], smoothstep(0.0, 1.0, _blend[i]))
	var key := [_hand_at[0].snapped(Vector2(0.3, 0.3)), _hand_at[1].snapped(Vector2(0.3, 0.3)), snappedf(lift, 0.2), snappedf(_turn, 0.04), snappedf(_stride, 0.05)]
	if key != _drawn_key:
		_drawn_key = key
		for a in _arms:
			a.queue_redraw()
		for n in _hands:
			n.queue_redraw()
	if legs:
		_legs.queue_redraw()
	_look_node.queue_redraw()


# ---- drawing: limbs --------------------------------------------------------

func _ink() -> Color:
	return SILHOUETTE if _silhouette else Pen.INK


func _paper() -> Color:
	return SILHOUETTE if _silhouette else (SHADE if _who == "inspector" else Pen.PAPER)


## Two bones and a target. The elbow goes out and down, the knee goes forward.
static func _joint(a: Vector2, b: Vector2, l1: float, l2: float, toward: Vector2) -> Vector2:
	var d := clampf(a.distance_to(b), absf(l1 - l2) + 0.5, l1 + l2 - 0.5)
	var dir := (b - a).normalized() if a.distance_to(b) > 0.01 else Vector2.DOWN
	var along := (l1 * l1 - l2 * l2 + d * d) / (2.0 * d)
	var out := sqrt(maxf(l1 * l1 - along * along, 0.0))
	var side := Vector2(-dir.y, dir.x)
	if side.dot(toward) < 0.0:
		side = -side
	return a + dir * along + side * out


func _draw_arm(i: int) -> void:
	var s: float = SIDE[i]
	var r: float = _spec["r"]
	var a := _shoulder(i)
	var b: Vector2 = _hand_at[i]
	var bones: Array = _spec["arm"]
	var far := a.distance_to(b)
	var stretch := clampf(far / (bones[0] + bones[1]) * 1.02, 1.0, 1.5)
	var elbow := _joint(a, b, bones[0] * stretch, bones[1] * stretch, Vector2(s, 0.55) if not climbing else Vector2(s, 0.0))
	var pts := Tube.limb(a, elbow, b)
	var radii := Tube.taper(r * 1.1, r * 0.82, pts.size())
	var dir := (b - elbow).normalized()
	var w := _w * 4.3
	var t := Tube.new()
	t.add(pts, radii, _ink(), w, 3 + i, 1)
	t.add(pts, radii, _paper(), 0.0, 1, 1)
	t.draw(_arms[i])
	if _who == "ginny":
		# A puffed sleeve: one circle on the shoulder.
		Hand.blob(_arms[i], _ring(a + Vector2(s * 4.0, 5), Vector2(12.5, 15)), w, 12, _ink(), _paper())
	_grips[i].position = b + dir * r * 0.7
	_hands[i].set_meta("at", [b, dir])


static func _ring(c: Vector2, r: Vector2) -> PackedVector2Array:
	return Pen.arc(c, r, 0.0, TAU, 24)


## A ball, or a leaf for the grown-ups. Drawn over whatever it holds.
func _draw_hand(i: int) -> void:
	if not _hands[i].has_meta("at"):
		return
	var m: Array = _hands[i].get_meta("at")
	var b: Vector2 = m[0]
	var dir: Vector2 = m[1]
	var r: float = _spec["r"]
	var shape: PackedVector2Array
	if _who in ["player", "inspector"]:
		var held := _grips[i].get_child_count() > 0
		shape = Hand.leaf(r * (2.2 if held else 3.4), r * 1.05, r * 0.7)
		for n in shape.size():
			shape[n] = b + shape[n].rotated(dir.angle() + PI / 2)
	else:
		shape = _ring(b + dir * r * 0.7, Vector2(r, r) * 1.6)
	Hand.blob(_hands[i], shape, _w * 4.3, 20 + i, _ink(), _paper())


func _draw_legs() -> void:
	if not legs:
		return
	var hip_y: float = -(_spec["h"] - _spec["t"]) - 6.0
	var len := -hip_y
	var r: float = _spec["leg"]
	var w := _w * 4.3
	var way := _turn if absf(_turn) > 0.05 else 0.0
	var stride := (30.0 if running else 19.0) * _stride
	var t := Tube.new()
	# The far leg first.
	var order := [LEFT, RIGHT] if way < 0.0 else [RIGHT, LEFT]
	for i: int in order:
		var s: float = SIDE[i]
		var p := _step + (PI if i == LEFT else 0.0)
		var hip := Vector2(s * (_spec["hip"] * 0.42) * (1.0 - 0.45 * _stride), hip_y)
		var foot := Vector2(hip.x + s * 2.0, -4.0)
		if climbing:
			foot.y -= 14.0 + 14.0 * sin(p)
		else:
			foot += Vector2(sin(p) * stride * signf(way), -maxf(0.0, cos(p)) * (17.0 if running else 9.0) * _stride)
		var knee := _joint(hip, foot, len * 0.505, len * 0.505, Vector2(way if way != 0.0 else s * 0.4, -0.05))
		if not climbing:
			knee = hip.lerp(foot, 0.5).lerp(knee, _stride)      # straight while standing
		var pts := Tube.limb(hip, knee, foot)
		var radii := Tube.taper(r * 1.15, r * 0.9, pts.size())
		t.add(pts, radii, _ink(), w, 33 + i, 2)
		t.add(pts, radii, _paper(), 0.0, 1, 2)
	t.draw(_legs)


# ---- drawing: body and head ------------------------------------------------

func _o(w := 1.0, rough := 0.5) -> Dictionary:
	return {"neat": true, "w": _w * w, "rough": rough}


static func _v(a: Array) -> PackedVector2Array:
	var out := PackedVector2Array()
	for i in range(0, a.size(), 2):
		out.append(Vector2(a[i], a[i + 1]))
	return out


## A smooth closed or open shape through a list of numbers.
static func _curve(a: Array) -> PackedVector2Array:
	var pts: Array = []
	for i in range(0, a.size(), 2):
		pts.append(Vector2(a[i], a[i + 1]))
	return Pen.curve(pts)


func _rebuild() -> void:
	if _spec.is_empty():
		return
	var k := art_scale()
	_w = clampf(5.4 * pow(k, 0.62), 2.7, 9.0) / (5.0 * k)
	for n: Node2D in [_body, _tails, _skull, _hair, _band]:
		for c in n.get_children():
			c.queue_free()
	for e: Sketch in [_eyes_open, _eyes_shut]:
		if e:
			e.queue_free()
	for c in _face.get_children():
		if c != _look_node:
			c.queue_free()
	_eyes_open = Sketch.new(12)
	_eyes_shut = Sketch.new(13)
	_face.add_child(_eyes_open)
	_face.add_child(_eyes_shut)
	_face.move_child(_look_node, -1)
	_build_body()
	match _who:
		"player": _head_player()
		"brandon", "stranger": _head_brandon()
		"ginny": _head_ginny()
		"daughter": _head_daughter()
		"inspector": _head_inspector()
	if _covered:
		_build_band()
		_band.position.y = 0.0
		_band.modulate.a = 1.0
		_band.show()
	elif _who in ["brandon", "ginny"]:
		_build_band()
		_band.modulate.a = 0.0
	if _silhouette:
		_band.hide()
	_drawn_key = []
	_legs.queue_redraw()
	_layout()


func _sketch(on: Node2D, s: int) -> Sketch:
	var sk := Sketch.new(s)
	on.add_child(sk)
	return sk


## Body: from the shoulders to the hips, or down behind whatever hides the rest.
## Its own origin is the hip line.
func _build_body() -> void:
	var s := _sketch(_body, 1)
	var len: float = _spec["t"] if legs else _spec["h"]
	var sh: float = _spec["sh"]
	var hip: float = _spec["hip"]
	var ink := _ink()
	var top := -len
	match _who:
		"player":
			# A coat, too big for him. The pocket shows only while there is a pencil in it.
			var hem := 12.0 if legs else 6.0
			var shape := _curve([-sh + 5, top - 1, -sh - 3, top + 7, -sh - 4, top + 34, -hip, top + len * 0.62, -hip - 2, hem])
			var other := _curve([hip + 2, hem, hip, top + len * 0.62, sh + 4, top + 34, sh + 3, top + 7, sh - 5, top - 1])
			var all := shape.duplicate()
			all.append_array(other)
			s.fill(all, _paper())
			s.path(shape, ink, _o())
			s.path(other, ink, _o())
			s.line(Vector2(-sh + 4, top), Vector2(sh - 4, top), ink, _o())
			if legs:
				s.path(_v([-hip - 2, hem, -4, hem + 3]), ink, _o())
				s.path(_v([5, hem + 3, hip + 2, hem]), ink, _o())
			if pocket_pencil and not _silhouette:
				var pocket := Vector2(-32, top + 34)
				s.path(PackedVector2Array([pocket + Vector2(9, 4), pocket + Vector2(11, -16)]), Pen.OCHRE, _o(1.3, 0.1))
				s.path(PackedVector2Array([pocket, pocket + Vector2(1, 19), pocket + Vector2(20, 19), pocket + Vector2(20, 0), pocket]), ink, _o(0.65, 0.3))
		"brandon", "stranger":
			# A thin shift, square at the shoulders.
			var hem := 8.0 if legs else 6.0
			var side_l := _curve([-sh, top, -sh + 1, top + len * 0.4, -hip, top + len * 0.7, -hip - 3, hem])
			var side_r := _curve([hip + 3, hem, hip, top + len * 0.7, sh - 1, top + len * 0.4, sh, top])
			var all := side_l.duplicate()
			all.append_array(side_r)
			s.fill(all, _paper())
			s.path(side_l, ink, _o())
			s.path(side_r, ink, _o())
			s.line(Vector2(-sh - 1, top), Vector2(sh + 1, top - 1), ink, _o())
			if legs:
				s.line(Vector2(-hip - 3, hem), Vector2(hip + 3, hem), ink, _o())
		"ginny":
			var hem := 8.0 if legs else 6.0
			var side_l := _curve([-sh, top, -sh + 2, top + 26, -hip + 2, top + len * 0.72, -hip - 5, hem])
			var side_r := _curve([hip + 5, hem, hip - 2, top + len * 0.72, sh - 2, top + 26, sh, top])
			var all := side_l.duplicate()
			all.append_array(side_r)
			s.fill(all, _paper())
			s.path(side_l, ink, _o())
			s.path(side_r, ink, _o())
			s.line(Vector2(-sh, top), Vector2(sh, top - 1), ink, _o())
			if legs:
				s.path(_curve([-hip - 5, hem, -14, hem + 4, 14, hem + 4, hip + 5, hem]), ink, _o())
		"daughter":
			# Round.
			var belly := _curve([-30, top + 1, -44, top + 32, -hip, top + 70, -hip + 6, top + 108, -26, 4, 26, 4, hip - 6, top + 108, hip, top + 70, 44, top + 32, 30, top + 1])
			s.fill(belly, _paper())
			s.path(belly, ink, _o())
		"inspector":
			# A long dark coat with the crest on it.
			var hem := 46.0 if legs else 6.0
			var shape := _curve([-sh + 8, top, -sh - 4, top + 12, -sh - 4, top + 60, -hip + 8, top + 112, -hip - 8, hem])
			var other := _curve([hip + 8, hem, hip - 8, top + 112, sh + 4, top + 60, sh + 4, top + 12, sh - 8, top])
			var all := shape.duplicate()
			all.append_array(other)
			s.fill(all, _paper())
			s.path(shape, ink, _o())
			s.path(other, ink, _o())
			s.line(Vector2(-sh + 8, top), Vector2(sh - 8, top), ink, _o())
			s.line(Vector2(-hip - 8, hem), Vector2(hip + 8, hem), ink, _o())
			if _silhouette:
				return
			var c := Props.crest(0.17, ink, _w * 0.8)
			c.position = Vector2(36, top + 34)
			_body.add_child(c)


func _outline(s: Sketch, pts: PackedVector2Array) -> void:
	s.fill(pts, _paper())
	pts.append(pts[0])
	s.path(pts, _ink(), _o(1.05, 0.55))


## A pair of eyes: empty circles or ovals, and for some a short line under each.
func _eyes(size: Vector2, bags: bool) -> void:
	var ink := _ink()
	for e: Vector2 in _spec["eyes"]:
		_eyes_open.path(Pen.arc(e, size, -2.2, TAU - 2.1, 18), ink, _o(0.95, 0.4))
		_eyes_shut.path(_curve([e.x - size.x, e.y + 1, e.x, e.y + 4.5, e.x + size.x, e.y + 1]), ink, _o(0.95, 0.3))
		if bags:
			for part: Sketch in [_eyes_open, _eyes_shut]:
				part.path(_curve([e.x - size.x * 0.7, e.y + size.y + 7, e.x, e.y + size.y + 8.5, e.x + size.x * 0.75, e.y + size.y + 5.5]), ink, _o(0.85, 0.3))


func _head_player() -> void:
	var ink := _ink()
	var s := _sketch(_skull, 3)
	_outline(s, _curve([-43, 1, -48, -20, -50, -50, -46, -82, -24, -92, 0, -95, 24, -92, 46, -82, 50, -50, 48, -20, 43, 1, 0, 3, -43, 1]))
	# Three spikes of hair, blown the same way.
	var hair := _sketch(_hair, 2)
	for spike: Array in [
			[[-33, -76, -25, -106, 0, -138], [0, -138, 2, -112, -11, -76]],
			[[11, -76, 26, -102, 50, -124], [50, -124, 47, -100, 33, -76]],
			[[-13, -76, 0, -112, 29, -147], [29, -147, 28, -112, 12, -76]]]:
		var up := _curve(spike[0])
		var down := _curve(spike[1])
		var all := up.duplicate()
		all.append_array(down)
		hair.fill(all, _paper())
		hair.path(up, ink, _o(1.0, 0.4))
		hair.path(down, ink, _o(1.0, 0.4))
	if _silhouette:
		return
	_eyes(Vector2(13.0, 12.0), true)


func _head_brandon() -> void:
	var ink := _ink()
	var s := _sketch(_skull, 3)
	if _who == "stranger":
		_outline(s, _curve([-40, 1, -45, -14, -47, -50, -46, -84, -36, -103, 0, -112, 36, -103, 46, -84, 47, -50, 45, -14, 40, 1, 0, 3, -40, 1]))
	else:
		_outline(s, _curve([-41, 1, -45, -20, -47, -55, -46, -92, -36, -108, 0, -115, 36, -108, 46, -92, 47, -55, 45, -20, 41, 1, 0, 3, -41, 1]))
	if _silhouette:
		return
	if _who == "stranger":
		# Short flat hair, so that nobody takes him for the boy.
		s.path(_curve([-44, -88, 0, -82, 44, -88]), ink, _o(0.85))
	else:
		# Bald: one line for the light on top.
		s.path(Pen.arc(Vector2(0, -99), Vector2(27, 6), 0.25, PI - 0.25, 12), ink, _o(0.85))
	_cheeks(34.0, -24.0)
	_eyes(Vector2(9.0, 15.0), false)


## Hollow cheeks: one short line each.
func _cheeks(x: float, y: float) -> void:
	var f := _sketch(_face, 4)
	for side: float in SIDE:
		f.path(Pen.arc(Vector2(side * x, y), Vector2(5, 9), PI / 2, PI * 1.5, 8) if side > 0.0 else Pen.arc(Vector2(side * x, y), Vector2(5, 9), -PI / 2, PI / 2, 8), _ink(), _o(0.85, 0.3))


func _head_ginny() -> void:
	var ink := _ink()
	# Twin tails: one plain strand on each side of her face, down to the shoulders.
	for x: float in SIDE:
		var tail := PackedVector2Array([Vector2(x * 48, -86), Vector2(x * 49, -58), Vector2(x * 49, -30), Vector2(x * 50, -4)])
		var radii := PackedFloat32Array([7.0, 8.0, 8.0, 7.0])
		var hank := Node2D.new()
		var t := Tube.new()
		t.add(tail, radii, ink, _w * 4.6, 40)
		t.add(tail, radii, _paper())
		hank.set_meta("tube", t)      # or nobody would keep it
		hank.draw.connect(t.draw.bind(hank))
		_tails.add_child(hank)
	var s := _sketch(_skull, 3)
	_outline(s, _curve([-38, 1, -39, -30, -39, -60, -38, -90, 0, -92, 38, -90, 39, -60, 39, -30, 38, 1, 0, 3, -38, 1]))
	# Three soft bumps on top.
	var h := _sketch(_hair, 5)
	var bumps := [[Vector2(-29, -95), 19.0], [Vector2(29, -95), 19.0], [Vector2(0, -107), 25.0]]
	for b: Array in bumps:
		h.path(Pen.arc(b[0], Vector2(b[1], b[1]), 0.0, TAU, 24), ink, _o(1.05, 0.4))
	for b: Array in bumps:
		h.fill(Pen.arc(b[0], Vector2(b[1], b[1]) - Vector2(1.5, 1.5) * _w, 0.0, TAU, 24).slice(0, 24), _paper())
	h.fill(_v([-38, -92, 38, -92, 38, -79, -38, -79]), _paper())
	h.path(Pen.arc(Vector2(0, -84), Vector2(41, 7), 0.0, PI, 16), ink, _o(0.95, 0.3))
	if _silhouette:
		return
	_cheeks(29.0, -16.0)
	_eyes(Vector2(11.0, 11.0), true)


func _head_daughter() -> void:
	var ink := _ink()
	# One tail, tied at the side and falling past her cheek.
	var tail := _curve([-34, -104, -56, -102, -66, -80, -68, -52])
	var hank := Node2D.new()
	var t := Tube.new()
	t.add(tail, Tube.taper(4.0, 9.0, tail.size()), ink, _w * 4.6, 41)
	t.add(tail, Tube.taper(4.0, 9.0, tail.size()), _paper())
	hank.set_meta("tube", t)
	hank.draw.connect(t.draw.bind(hank))
	_tails.add_child(hank)
	var s := _sketch(_skull, 3)
	# Narrow at the top, and all cheek at the bottom.
	_outline(s, _curve([-34, 2, -52, -8, -57, -24, -48, -42, -40, -62, -39, -98, 0, -104, 39, -98, 40, -62, 48, -42, 57, -24, 52, -8, 34, 2, 0, 6, -34, 2]))
	# Her hair lies on top like a cap.
	var cap := Pen.arc(Vector2(0, -88), Vector2(43, 33), PI, TAU, 20)
	cap.append_array(Pen.arc(Vector2(0, -88), Vector2(43, 9), 0.0, PI, 14))
	s.fill(cap, _paper())
	cap.append(cap[0])
	s.path(cap, ink, _o(1.0, 0.4))
	if _silhouette:
		return
	_eyes(Vector2(11.0, 14.0), false)


func _head_inspector() -> void:
	var ink := _ink()
	var s := _sketch(_skull, 3)
	_outline(s, _curve([-38, 1, -46, -12, -48, -44, -47, -80, 47, -80, 48, -44, 46, -12, 38, 1, 0, 3, -38, 1]))
	var cap := _curve([-52, -74, -66, -104, -56, -120, 0, -136, 56, -120, 66, -104, 52, -74])
	s.fill(cap, _paper())
	s.path(cap, ink, _o())
	var h := _sketch(_hair, 5)
	var brim := _curve([-56, -78, 0, -84, 56, -78, 48, -60, 0, -56, -48, -60, -56, -78])
	h.fill(brim, SILHOUETTE if _silhouette else Pen.PAPER)
	h.path(brim, ink, _o())
	if _silhouette:
		return
	_eyes(Vector2(7.0, 7.0), false)


## The eye cover: a hatched band.
func _build_band() -> void:
	var s := _sketch(_band, 6)
	var y := -56.0 if _who != "ginny" else -49.0
	var ink := _ink()
	var x := 48.0 if _who != "ginny" else 40.0
	var shape := _curve([-x, y - 13, 0, y - 11, x, y - 13])
	var low := _curve([x, y + 13, 0, y + 15, -x, y + 13])
	var all := shape.duplicate()
	all.append_array(low)
	s.fill(all, _paper())
	for i in 9:
		var at := lerpf(-x + 7.0, x - 7.0, i / 8.0)
		s.line(Vector2(at - 4, y + 11), Vector2(at + 4, y - 10), ink, _o(0.8, 0.4))
	s.path(shape, ink, _o(1.0, 0.35))
	s.path(low, ink, _o(1.0, 0.35))
	s.line(Vector2(-x, y - 13), Vector2(-x, y + 13), ink, _o(0.9, 0.2))
	s.line(Vector2(x, y - 13), Vector2(x, y + 13), ink, _o(0.9, 0.2))


## The mouth. In the sketches a face at rest has none, except the daughter's: it
## is there when somebody speaks, eats or smiles.
func _draw_look() -> void:
	if _spec.is_empty():
		return
	var at: Vector2 = _spec["mouth"]
	var t := Tube.new()
	var w := _w * 4.0
	if _silhouette:
		# No face. Only, when it speaks, a mouth.
		if mouth > 0.02:
			var gap := PackedVector2Array([at + Vector2(-8, 0), at + Vector2(8, 0)])
			t.add(gap, Tube.taper(2.0 + 7.0 * mouth, 2.0 + 7.0 * mouth, 2), Pen.PAPER)
			t.draw(_look_node)
		return
	if mouth > 0.02:
		var hole := PackedVector2Array([at + Vector2(-4, 0), at + Vector2(4, 0)])
		var r := Tube.taper(1.0 + 6.0 * mouth, 1.0 + 6.0 * mouth, 2)
		t.add(hole, r, Pen.INK, w)
		t.add(hole, r, Color("#0f0f12"))
	elif _who == "daughter" or _smile > 0.02:
		var line := PackedVector2Array()
		var bend := 5.0 if _who == "daughter" else 4.0 * _smile
		var wide := 12.0 if _who == "daughter" else 11.0 * clampf(_smile * 2.0, 0.0, 1.0)
		for i in 7:
			var f := i / 6.0 * 2.0 - 1.0
			line.append(at + Vector2(f * wide, -bend * f * f))
		t.line(line, w * 0.95, Pen.INK, 8)
	t.draw(_look_node)


## Open and shut the mouth a few times, for a sound that is not a word.
func murmur(times: int, sec := 0.28, wide := 0.8) -> void:
	var tw := create_tween()
	for i in times:
		tw.tween_property(self, "mouth", wide, sec * 0.5)
		tw.tween_property(self, "mouth", 0.0, sec * 0.5)


## Up and down, with the mouth shut.
func chew(times := 3) -> Tween:
	var tw := create_tween().set_trans(Tween.TRANS_SINE)
	for i in times:
		tw.tween_property(self, "mouth", 0.16, 0.17)
		tw.tween_property(self, "mouth", 0.0, 0.17)
		tw.tween_interval(0.06)
	return tw
