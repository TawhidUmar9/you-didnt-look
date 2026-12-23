class_name OutsideSet
extends Node2D
## Outside, side view: his house, the wire fence, the tall facility wall with one
## slit of window, bare trees, the gate. The top of the picture is fog: no sky.

const GROUND := 610.0
const HOUSE_X := 260.0
const HOUSE_DOOR := Vector2(330, 610)
const PLATE := Vector2(398, 500)
const LIT := Rect2(150, 470, 84, 70)
const WALL_X := 560.0
const SLIT := Rect2(640, 168, 96, 17)
const GATE_X := 1790.0
const WIDTH := 2100.0

var house: Node2D
var lit_window: Node2D

var _haze: Node2D


func _init(lit := false, foggy_top := true) -> void:
	_build_wall()
	add_child(Props.fence(430, GATE_X - 130, GROUND, 118.0))
	for t: Array in [[60, 330, 3], [500, 300, 5], [920, 380, 8], [1270, 300, 12], [1540, 350, 15]]:
		var tree := Props.tree(t[1], t[2], 0.55)
		tree.position = Vector2(t[0], GROUND)
		add_child(tree)
	house = build_house(lit)
	add_child(house)
	_build_gate()
	var ground := Sketch.new(330)
	add_child(ground)
	for i in 7:
		ground.line(Vector2(-120 + i * 330, GROUND + 2), Vector2(230 + i * 330, GROUND + 4 * Pen.rnd(i, 4)), Pen.INK)
	ground.hatch(Rect2(-100, GROUND + 14, WIDTH + 200, 76), Pen.tone(0.2), 58.0, -0.9, {"w": 0.5})
	if foggy_top:
		_haze = Node2D.new()
		_haze.draw.connect(_draw_haze)
		add_child(_haze)


func _build_wall() -> void:
	var s := Sketch.new(331)
	add_child(s)
	var r := Rect2(WALL_X, 40, WIDTH - WALL_X + 200, GROUND - 40)
	s.hatch(r, Pen.tone(0.13), 44.0, 0.4, {"w": 0.55})
	s.line(Vector2(WALL_X, 30), Vector2(WALL_X + 2, GROUND), Pen.tone(0.8))
	s.line(Vector2(WALL_X, 236), Vector2(WIDTH + 100, 232), Pen.tone(0.35), {"w": 0.7})
	s.line(Vector2(WALL_X, 420), Vector2(WIDTH + 100, 424), Pen.tone(0.3), {"w": 0.7})
	s.fill_box(SLIT.grow(5))
	s.box(SLIT, Pen.INK, {"w": 0.7, "rough": 0.7})


static func build_house(lit: bool) -> Node2D:
	var n := Node2D.new()
	var s := Sketch.new(332)
	n.add_child(s)
	var body := Rect2(108, 420, 312, GROUND - 420)
	s.fill(PackedVector2Array([Vector2(78, 424), Vector2(262, 296), Vector2(452, 420), Vector2(420, 424), Vector2(420, GROUND), Vector2(108, GROUND), Vector2(108, 424)]))
	s.line(body.position, Vector2(body.position.x, GROUND))
	s.line(Vector2(body.end.x, body.position.y), Vector2(body.end.x + 2, GROUND))
	s.line(Vector2(76, 426), Vector2(264, 294))
	s.line(Vector2(262, 295), Vector2(454, 422))
	s.line(Vector2(80, 424), Vector2(450, 421))
	var win := Sketch.new(333)
	n.add_child(win)
	if lit:
		var glow := Sprite2D.new()
		glow.texture = Moon.glow_texture()
		glow.modulate = Color(Pen.OCHRE, 0.5)
		glow.position = LIT.get_center()
		glow.scale = Vector2(1.5, 1.3)
		n.add_child(glow)
		n.move_child(glow, 1)
		win.fill_box(LIT, Pen.OCHRE.darkened(0.12))
		win.hatch(LIT.grow(-3), Pen.OCHRE, 13.0, 0.4, {"w": 0.8})
		win.box(LIT, Pen.OCHRE)
	else:
		win.box(LIT)
	win.line(Vector2(LIT.get_center().x, LIT.position.y), Vector2(LIT.get_center().x, LIT.end.y), Pen.INK if not lit else Pen.PAPER, {"w": 0.7})
	# Door, handle, and the metal plate with the crest.
	s.sides([Vector2(292, GROUND), Vector2(294, 474), Vector2(366, 472), Vector2(368, GROUND)], Pen.INK, {}, false)
	s.ellipse(Vector2(354, 546), Vector2(5, 5), Pen.INK, {"neat": true, "w": 0.6, "rough": 0.2})
	var crest := Props.crest(0.21, Pen.INK, 0.5)
	crest.position = PLATE
	n.add_child(crest)
	return n


func _build_gate() -> void:
	var s := Sketch.new(334)
	add_child(s)
	var r := Rect2(GATE_X - 118, 300, 240, GROUND - 300)
	s.fill_box(r)
	s.sides([Vector2(r.position.x, GROUND), r.position, Vector2(r.end.x, r.position.y), Vector2(r.end.x, GROUND)], Pen.INK, {}, false)
	s.line(Vector2(GATE_X, 304), Vector2(GATE_X + 2, GROUND), Pen.INK)
	for x: float in [-86.0, 84.0]:
		s.box(Rect2(GATE_X + x - 22, 456, 44, 124), Pen.tone(0.55), {"w": 0.7})
	var crest := Props.crest(0.62, Pen.INK, 0.8)
	crest.position = Vector2(GATE_X + 1, 384)
	add_child(crest)


func _draw_haze() -> void:
	var c := Color("#2b2b2f")
	var x0 := -400.0
	var x1 := WIDTH + 400.0
	_haze.draw_polygon(
		PackedVector2Array([Vector2(x0, -200), Vector2(x1, -200), Vector2(x1, 70), Vector2(x0, 70)]),
		PackedColorArray([c, c, c, c]))
	_haze.draw_polygon(
		PackedVector2Array([Vector2(x0, 70), Vector2(x1, 70), Vector2(x1, 300), Vector2(x0, 300)]),
		PackedColorArray([c, c, Color(c, 0), Color(c, 0)]))
