class_name SteakView
extends CloseViews.View
## The plate, close, from where he sits: fork on the left, knife on the right, and
## nobody in the picture. The cut goes along CUT; the piece left of it comes away.

const CENTRE := Vector2(650, 350)
const MEAT := Color("#2b2a2d")
const CUT := [Vector2(-96, -124), Vector2(-112, -40), Vector2(-100, 44), Vector2(-124, 128)]

var _plate := Node2D.new()       # everything that comes nearer
var _piece := Node2D.new()
var _edges: Array[Sketch] = []   # the two sides of the cut
var _steam := Steam.new()
var _fork: Node2D
var _knife: Node2D


func _init() -> void:
	super()
	add_child(_plate)
	_plate.position = CENTRE
	var s := Sketch.new(951)
	_plate.add_child(s)
	s.fill(Pen.arc(Vector2.ZERO, Vector2(520, 282), 0, TAU, 48).slice(0, 48), Color("#1d1d21"))
	s.ellipse(Vector2.ZERO, Vector2(520, 282))
	s.ellipse(Vector2(0, 4), Vector2(404, 206), Pen.tone(0.5), {"neat": true, "w": 0.7})
	var whole := Sketch.new(952)
	_plate.add_child(whole)
	var right := [Vector2(20, -150), Vector2(150, -142), Vector2(262, -86), Vector2(286, 6), Vector2(226, 92), Vector2(96, 118), Vector2(-20, 142)]
	_meat(whole, CUT, right)
	# The fat along the top, and the bone.
	whole.path(Pen.curve([Vector2(-74, -100), Vector2(26, -124), Vector2(140, -114), Vector2(232, -68), Vector2(254, 2)]), Pen.tone(0.7), {"neat": true, "w": 0.6})
	whole.ellipse(Vector2(150, -20), Vector2(34, 27), Pen.INK, {"neat": true, "w": 0.8})
	whole.ellipse(Vector2(151, -19), Vector2(14, 11), Pen.tone(0.7), {"neat": true, "w": 0.5})
	for i in 3:
		whole.line(Vector2(-56 + i * 58, 74 - i * 5), Vector2(-14 + i * 58, -30 - i * 5), Pen.tone(0.45), {"neat": true, "w": 0.8})
	_plate.add_child(_piece)
	var part := Sketch.new(953)
	_piece.add_child(part)
	var back := CUT.duplicate()
	back.reverse()
	_meat(part, back, [Vector2(-210, 104), Vector2(-284, 36), Vector2(-276, -52), Vector2(-206, -112)])
	part.line(Vector2(-208, 56), Vector2(-168, -46), Pen.tone(0.45), {"neat": true, "w": 0.8})
	for on: Node2D in [whole, _piece]:
		var e := Sketch.new(954)
		e.path(Pen.curve(CUT), Pen.INK, {"neat": true, "rough": 0.5})
		e.reveal = 0.0
		on.add_child(e)
		_edges.append(e)
	_steam.scale = Vector2(3.4, 2.9)
	_steam.position = Vector2(40, -60)
	_plate.add_child(_steam)
	_fork = _build_fork()
	_fork.position = Vector2(-760, 560)
	_fork.rotation = 0.95
	_plate.add_child(_fork)
	_knife = _build_knife()
	_knife.position = Vector2(560, 640)
	_knife.rotation = -0.62
	_plate.add_child(_knife)


## One lump of meat: `cut_side` closes it without a line, `round_side` is its edge.
func _meat(s: Sketch, cut_side: Array, round_side: Array) -> void:
	var edge: Array = [cut_side[0]]
	edge.append_array(round_side)
	edge.append(cut_side[-1])
	var line := Pen.curve(edge)
	var all := line.duplicate()
	var closing := Pen.curve(cut_side)
	closing.reverse()
	all.append_array(closing.slice(1, closing.size() - 1))
	s.fill(all, MEAT)
	s.path(line, Pen.INK, {"neat": true})


## Origin: the tips of the prongs. The handle runs down and out of the picture.
func _build_fork() -> Node2D:
	var s := Sketch.new(955)
	s.fill(PackedVector2Array([Vector2(-32, 96), Vector2(32, 96), Vector2(14, 150), Vector2(11, 900), Vector2(-11, 900), Vector2(-14, 150)]))
	for x: float in [-32.0, 0.0, 32.0]:
		s.line(Vector2(x, 0), Vector2(x, 96), Pen.INK, {"neat": true, "rough": 0.3})
	for side: float in [-1.0, 1.0]:
		s.path(PackedVector2Array([Vector2(side * 32, 90), Vector2(side * 31, 112), Vector2(side * 24, 134), Vector2(side * 14, 150), Vector2(side * 11, 172), Vector2(side * 11, 900)]), Pen.INK, {"neat": true, "rough": 0.2})
	return s


## Origin: near the point of the blade.
func _build_knife() -> Node2D:
	var s := Sketch.new(956)
	var blade := Pen.curve([Vector2(16, 330), Vector2(20, 120), Vector2(12, 10), Vector2(-4, -26), Vector2(-16, 30), Vector2(-17, 330)])
	s.fill(blade, Color("#242428"))
	s.path(blade, Pen.INK, {"neat": true, "rough": 0.4})
	s.fill_box(Rect2(-21, 330, 42, 600))
	s.sides([Vector2(-21, 930), Vector2(-21, 330), Vector2(21, 330), Vector2(21, 930)], Pen.INK, {"neat": true, "rough": 0.4}, false)
	return s


func _move(node: Node2D, at: Vector2, sec: float, angle := INF) -> Tween:
	var tw := create_tween().set_parallel().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	tw.tween_property(node, "position", at, sec)
	if angle != INF:
		tw.tween_property(node, "rotation", angle, sec)
	return tw


func _wait(sec: float) -> void:
	await get_tree().create_timer(sec, false).timeout


## Nothing moves but the steam, and the picture coming nearer. It goes on coming
## nearer while he eats.
func look_closer(sec: float) -> void:
	create_tween().set_trans(Tween.TRANS_SINE).tween_property(_plate, "scale", Vector2(1.24, 1.24), sec + 6.0)
	await _wait(sec)


func cut_a_piece() -> void:
	await _move(_fork, Vector2(-196, 6), 0.9).finished
	await _wait(0.25)
	await _move(_knife, CUT[0] + Vector2(6, 26), 0.8).finished
	# Back and forth, a little lower each time.
	for i in 5:
		var to: Vector2 = Pen.curve(CUT)[-1].lerp(CUT[0], 1.0 - (i + 1) / 5.0)
		for e in _edges:
			create_tween().tween_property(e, "reveal", (i + 1) / 5.0, 0.42)
		await _move(_knife, to + Vector2(20, -26), 0.2).finished
		await _move(_knife, to + Vector2(4, 4), 0.22).finished
	_move(_knife, Vector2(620, 700), 1.1)
	# It comes away, and goes where he is.
	_move(_piece, Vector2(-34, 6), 0.45)
	await _move(_fork, Vector2(-230, 12), 0.45).finished
	await _wait(0.4)
	var tw := create_tween().set_parallel().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)
	for n: Node2D in [_piece, _fork]:
		tw.tween_property(n, "position", n.position + Vector2(-60, 660), 1.0)
	await tw.finished
