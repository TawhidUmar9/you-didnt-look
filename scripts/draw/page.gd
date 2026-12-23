class_name Page
extends Node2D
## A sheet of paper with a drawing on it. The drawing is a list of named groups
## of strokes, so it can be shown whole or drawn one stroke at a time.
## Origin: centre of the sheet. The paper is 420 x 520.

const SIZE := Vector2(420, 520)
const HIS := {"neat": true, "rough": 1.7}      # a hand that is still learning
const SMALL := {"neat": true, "rough": 0.7, "w": 0.8}

var _strokes: Array[Sketch] = []
var _names: Array[String] = []
var _next := 0
var _seed := 40


func _init(parts: Array = [], paper := true, aged := false) -> void:
	if paper:
		var sheet := Sketch.new(21)
		add_child(sheet)
		var r := Rect2(-SIZE / 2, SIZE)
		sheet.fill_box(r, Color("#202024"))
		var edge := Pen.YELLOWED if aged else Pen.INK
		if aged:
			sheet.path(PackedVector2Array([r.position + Vector2(2, 30), r.position + Vector2(20, 22), r.position + Vector2(34, 2)]), edge, {"w": 0.7})
			sheet.path(PackedVector2Array([r.end - Vector2(2, 46), r.end - Vector2(30, 30), r.end - Vector2(50, 2)]), edge, {"w": 0.7})
			for i in 9:
				sheet.line(Vector2(r.position.x + 8, r.position.y + 60 + i * 48), Vector2(r.position.x + 24, r.position.y + 48 + i * 48), edge.darkened(0.45), {"w": 0.6})
				sheet.line(Vector2(r.end.x - 24, r.position.y + 50 + i * 46), Vector2(r.end.x - 8, r.position.y + 38 + i * 46), edge.darkened(0.45), {"w": 0.6})
		sheet.box(r, edge)
	for p: String in parts:
		add_part(p)
	finish()


## Add a named part. It starts undrawn; call draw_next() or finish().
func add_part(id: String) -> void:
	for s: Array in _part(id):
		_seed += 1
		var sk := Sketch.new(_seed)
		sk.path(s[0], s[1] if s.size() > 1 else Pen.INK, s[2] if s.size() > 2 else {"neat": true})
		sk.reveal = 0.0
		add_child(sk)
		_strokes.append(sk)
		_names.append(id)


func remaining() -> int:
	return _strokes.size() - _next


func finish() -> void:
	for s in _strokes:
		s.reveal = 1.0
	_next = _strokes.size()


## Draw one more stroke, by hand.
func draw_next(sec := 0.28) -> void:
	if _next >= _strokes.size():
		return
	var s := _strokes[_next]
	_next += 1
	create_tween().tween_property(s, "reveal", 1.0, sec)


func last_drawn() -> Sketch:
	return _strokes[_next - 1]


## Draw the next `n` strokes, one after another.
func draw_run(n: int, sec := 0.22) -> void:
	var tw := create_tween()
	for i in n:
		if _next >= _strokes.size():
			break
		tw.tween_property(_strokes[_next], "reveal", 1.0, sec)
		_next += 1


static func _p(a: Array) -> PackedVector2Array:
	var out := PackedVector2Array()
	for i in range(0, a.size(), 2):
		out.append(Vector2(a[i], a[i + 1]))
	return out


static func _crescent(c: Vector2, r: float, phase: float) -> PackedVector2Array:
	var pts := Moon.shape(r, phase)
	var out := PackedVector2Array()
	for i in range(0, pts.size(), 3):
		out.append(c + pts[i])
	out.append(c + pts[0])
	return out


## The window frame on the page: x -120..100, y -220..-130.
static func _part(id: String) -> Array:
	match id:
		"window":
			return [[_p([-125, -222, 105, -216])], [_p([104, -220, 100, -132])], [_p([104, -130, -122, -126])], [_p([-122, -124, -126, -220])]]
		"curve":
			return [[Pen.curve([Vector2(20, -206), Vector2(36, -190), Vector2(38, -170), Vector2(24, -152)])]]
		"house":
			return [
				[_p([-110, 40, -110, 170, 90, 172])],
				[_p([90, 172, 92, 42])],
				[_p([-130, 46, -12, -50, 112, 44])],
			]
		"door":
			return [[_p([12, 172, 12, 88, 56, 86, 56, 172])]]
		"plate":
			return [
				[_p([68, 96, 77, 90, 87, 96, 86, 116, 77, 126, 69, 116, 68, 96]), Pen.INK, {"neat": true, "w": 0.6, "rough": 0.4}],
				[Pen.arc(Vector2(77, 107), Vector2(5, 5), 0, TAU + 0.2, 9), Pen.INK, {"neat": true, "w": 0.5, "rough": 0.2}],
			]
		"lit":
			return [
				[_p([-80, 84, -36, 82, -35, 124, -80, 126, -80, 84])],
				[_p([-76, 118, -66, 90, -62, 120, -52, 88, -48, 120, -40, 90]), Pen.OCHRE, {"neat": true, "w": 1.3}],
			]
		"fence":
			return [
				[_p([-196, 206, -160, 204, -60, 208]), Pen.INK, {"neat": true, "w": 0.8}],
				[_p([20, 207, 110, 203, 196, 206]), Pen.INK, {"neat": true, "w": 0.8}],
			]
		"tonight":
			return [[_crescent(Vector2(-70, -40), 62, 0.42)]]
		"second":
			return [[_crescent(Vector2(92, -24), 50, 0.36), Pen.INK, {"neat": true, "rough": 3.2, "w": 0.8}]]
		"row":
			var out: Array = []
			for i in 4:
				out.append([_crescent(Vector2(-150 + i * 78, 130), 28, [0.12, 0.28, 0.5, 0.78][i])])
			return out
		"whole":
			return [[Pen.arc(Vector2(162, 130), Vector2(29, 29), -1.2, TAU - 1.1)]]
		"map":
			return [
				[_p([-170, 170, 60, 172])],
				[_p([50, 176, 52, -110])],
				[_p([92, 176, 94, -110])],
				[_p([52, 120, 92, 118])], [_p([52, 60, 92, 60])], [_p([52, 0, 92, 2])], [_p([52, -60, 92, -58])],
				[_p([36, -120, 110, -122, 112, -196, 34, -194, 36, -120])],
			]
		"circle":
			# Not quite closed.
			return [[Pen.arc(Vector2(0, -10), Vector2(112, 108), -1.35, TAU - 1.72)]]
		"hers":
			# The daughter's drawing: a big one and a small one, at a table.
			return [
				[Pen.arc(Vector2(70, -90), Vector2(44, 48), 0, TAU + 0.1)],
				[_p([46, -134, 54, -172, 68, -136, 78, -176, 90, -134]), Pen.INK, {"neat": true, "w": 0.8}],
				[_p([30, 30, 34, -36, 106, -38, 110, 30])],
				[Pen.arc(Vector2(-84, -30), Vector2(34, 34), 0.4, TAU + 0.5)],
				[_p([-112, -52, -134, -24, -126, -6]), Pen.INK, {"neat": true, "w": 0.8}],
				[_p([-112, 40, -108, 6, -58, 6, -54, 42])],
				[_p([-170, 50, 0, 44, 170, 48])],
				[_p([-140, 50, -144, 160])], [_p([140, 48, 146, 158])],
			]
		"tree":
			return [[_p([0, 180, 4, 0])], [_p([2, 60, -70, -40])], [_p([4, 20, 66, -80])], [_p([2, 0, -14, -120])]]
		"person":
			return [[Pen.arc(Vector2(0, -90), Vector2(50, 50), 0, TAU + 0.1)], [_p([0, -40, 2, 90])], [_p([-80, 0, 78, -8])], [_p([-60, 180, 2, 90, 58, 180])]]
		# How Brandon draws people: himself with a hand on his chest, and the tall one.
		"me":
			return [
				[Pen.arc(Vector2(0, -42), Vector2(52, 60), -1.4, TAU - 1.3), Pen.INK, HIS],
				[_p([-50, -58, 50, -62]), Pen.INK, HIS], [_p([-52, -34, 50, -36]), Pen.INK, HIS],
				[_p([-28, 18, -36, 150, 38, 152, 28, 18]), Pen.INK, HIS],
				[_p([-30, 36, -70, 112]), Pen.INK, HIS],
				[_p([30, 36, 70, 84, 14, 70]), Pen.INK, HIS],
				[Pen.arc(Vector2(4, 68), Vector2(12, 12), 0, TAU + 0.15, 12), Pen.INK, SMALL],
			]
		"tall":
			return [
				[_p([-54, -120, -58, -222, 56, -226, 54, -118, -56, -120]), Pen.INK, HIS],
				[_p([-40, -224, -18, -268, -8, -226, 14, -276, 20, -226, 46, -262, 44, -224]), Pen.INK, HIS],
				[Pen.arc(Vector2(-23, -172), Vector2(14, 13), 0, TAU + 0.15, 14), Pen.INK, SMALL],
				[Pen.arc(Vector2(23, -174), Vector2(13, 14), 0, TAU + 0.15, 14), Pen.INK, SMALL],
				[_p([-40, -118, -54, 152, 56, 154, 40, -118]), Pen.INK, HIS],
				[_p([-42, -92, -92, 34]), Pen.INK, HIS],
				[_p([42, -92, 92, 32]), Pen.INK, HIS],
			]
		"tall_hand":
			return [[_p([42, -92, 88, -26, 20, -46]), Pen.INK, HIS], [Pen.arc(Vector2(8, -48), Vector2(12, 12), 0, TAU + 0.15, 12), Pen.INK, SMALL]]
		"home":
			return [[_p([-120, 150, -120, -10, 120, -10, 120, 150, -120, 150])], [_p([-140, 0, 0, -130, 142, -4])], [_p([-20, 150, -20, 60, 24, 60, 24, 150])]]
		"scrawl":
			return [[Pen.curve([Vector2(-130, -80), Vector2(120, -60), Vector2(-100, 0), Vector2(110, 40), Vector2(-90, 100), Vector2(90, 130)])]]
	push_error("Unknown page part: %s" % id)
	return []
