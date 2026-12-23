class_name CellSet
extends Node2D
## Inside C-12, from the author's drawing. The drawing is mirrored so that C-11
## is on the left and the outside wall on the right, as they are in Row C.

const S := 0.92
const X0 := 330.0
const Y0 := 4.0
const FLOOR_Y := 620.0                       # where feet would be
const SLIT := Rect2(836, 40, 126, 27)
const PIPE := Vector2(936, 486)
const WALL_DRAWING := Vector2(866, 432)      # low on the wall, behind the pipe
const DOSING := Vector2(452, 506)
const GAP := Vector2(370, 498)
const PANEL := Rect2(716, 352, 104, 124)

var brandon: Puppet = null
var moon: Moon
var moonlight: Polygon2D
var pencil_marks: Page                       # the rectangle on the wall
var pages: Sketch                            # folded pages behind the pipe
var panel_cover: Node2D
var night: ColorRect
var tube_on := true

var _tube := Node2D.new()
var _slit_glass: Polygon2D


static func art(x: float, y: float) -> Vector2:
	return Vector2(X0 + (720.0 - x) * S, Y0 + y * S)


func _init() -> void:
	var out := Sketch.new(511)
	add_child(out)
	out.hatch(Rect2(996, 8, 300, 700), Pen.tone(0.2), 34.0, 0.4, {"w": 0.6})
	out.hatch(Rect2(-10, 8, 330, 486), Pen.tone(0.16), 38.0, -0.4, {"w": 0.6})
	out.line(Vector2(-10, 500), Vector2(356, 498), Pen.tone(0.5))
	# The passage behind the panel: dark.
	var dark := Sketch.new(512)
	add_child(dark)
	dark.fill_box(PANEL, Color("#0a0a0c"))
	dark.box(PANEL, Pen.tone(0.8), {"w": 0.8})
	panel_cover = Node2D.new()
	add_child(panel_cover)
	var cover := Sketch.new(513)
	panel_cover.add_child(cover)
	cover.fill_box(PANEL.grow(3))
	cover.box(PANEL, Pen.tone(0.55), {"w": 0.6})
	for c: Vector2 in [Vector2(10, 10), Vector2(94, 12), Vector2(10, 112), Vector2(92, 112)]:
		cover.ellipse(PANEL.position + c, Vector2(3, 3), Pen.tone(0.55), {"neat": true, "w": 0.4, "rough": 0.2})
	# The slit window. A strip of the sky at night, when somebody can see it.
	_slit_glass = Polygon2D.new()
	_slit_glass.polygon = PackedVector2Array([SLIT.position, Vector2(SLIT.end.x, SLIT.position.y), SLIT.end, Vector2(SLIT.position.x, SLIT.end.y)])
	_slit_glass.color = Color("#2d2d31")
	add_child(_slit_glass)
	var clip := Control.new()
	clip.clip_contents = true
	clip.position = SLIT.position + Vector2(3, 3)
	clip.size = SLIT.size - Vector2(6, 6)
	clip.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(clip)
	moon = Moon.new(23, 0.1)
	moon.position = clip.size / 2
	moon.hide()
	clip.add_child(moon)
	moonlight = Polygon2D.new()
	moonlight.polygon = PackedVector2Array([SLIT.position + Vector2(0, 26), SLIT.end, Vector2(760, 640), Vector2(450, 640)])
	moonlight.vertex_colors = PackedColorArray([Color(Pen.MOON, 0.2), Color(Pen.MOON, 0.2), Color(Pen.MOON, 0.02), Color(Pen.MOON, 0.02)])
	moonlight.hide()
	add_child(moonlight)
	var bg := Sprite2D.new()
	bg.texture = load("res://art/cell_interior.png")
	bg.centered = false
	bg.flip_h = true
	bg.position = Vector2(X0, Y0)
	bg.scale = Vector2(S, S)
	add_child(bg)
	var s := Sketch.new(514)
	add_child(s)
	s.box(SLIT, Pen.INK, {"w": 0.75, "rough": 0.7})
	# The gap: as wide as a hand, at floor level.
	s.fill_box(Rect2(GAP.x - 9, GAP.y - 58, 20, 58))
	s.line(GAP + Vector2(-16, -58), GAP + Vector2(16, -59), Pen.INK, {"w": 0.8})
	s.line(GAP + Vector2(-17, 0), GAP + Vector2(17, 1), Pen.tone(0.6), {"w": 0.6})
	pencil_marks = Page.new([], false)
	pencil_marks.add_part("window")
	pencil_marks.scale = Vector2(0.3, 0.3)
	pencil_marks.position = WALL_DRAWING + Vector2(0, 52)
	add_child(pencil_marks)
	pages = Sketch.new(515)
	pages.position = Vector2(884, 478)
	pages.fill(PackedVector2Array([Vector2(-20, 0), Vector2(-14, -34), Vector2(14, -38), Vector2(20, -2)]), Color("#26262a"))
	pages.sides([Vector2(-20, 0), Vector2(-14, -34), Vector2(14, -38), Vector2(20, -2)], Pen.INK, {"w": 0.6, "rough": 0.6})
	pages.line(Vector2(0, -36), Vector2(1, -2), Pen.tone(0.6), {"w": 0.5})
	pages.hide()
	add_child(pages)
	var machine := Props.dosage_machine(0.82)
	machine.position = DOSING
	add_child(machine)
	_tube.draw.connect(_draw_tube)
	add_child(_tube)
	night = ColorRect.new()
	night.color = Color(0.045, 0.045, 0.06, 0.0)
	night.size = Vector2(1400, 800)
	night.position = Vector2(-60, -40)
	night.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(night)


## The same hand and pages on day three, from both sides of the wall.
func leave_pages() -> void:
	var hand := Hand.new(Hand.Kind.LEAF, Vector2(-0.77, 1), 490, 0.8)
	var start := Vector2(620, 810)
	var end := pages.position
	var offset := Vector2(42, -22)
	hand.closed = true
	add_child(hand)
	hand.position = start
	pages.position = start + offset
	pages.show()
	var tw := create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	tw.tween_property(pages, "position", end, 1.3)
	tw.parallel().tween_property(hand, "position", end - offset, 1.3)
	tw.tween_callback(Sound.play.bind("paper", -14.0))
	tw.tween_callback(func(): hand.closed = false)
	tw.tween_interval(0.45)
	tw.tween_property(hand, "position", start, 1.2)
	await tw.finished
	hand.queue_free()


## Put Brandon in the cell. The night falls over the room, not over him or the moon.
func add_brandon(cover_on: bool, x := 620.0) -> Puppet:
	brandon = Puppet.new("brandon" if cover_on else "brandon_eyes", 0.92)
	brandon.legs = true
	brandon.breath = Puppet.Breath.HERD if cover_on else Puppet.Breath.OWN
	brandon.position = Vector2(x, FLOOR_Y)
	move_child(night, -1)
	move_child(moon.get_parent(), -1)
	add_child(brandon)
	move_child(_tube, -1)
	return brandon


## Show the moon in the slit, and its light in the room. Only at night, cover up.
func show_moon(phase: float, sec := 1.5) -> void:
	moon.phase = phase
	moon.show()
	moonlight.show()
	_slit_glass.color = Color("#101014")
	move_child(moonlight, night.get_index() if night.get_parent() == self else -1)
	moonlight.modulate.a = 0.0
	moon.modulate.a = 0.0
	var tw := create_tween().set_parallel()
	tw.tween_property(moon, "modulate:a", 1.0, sec)
	tw.tween_property(moonlight, "modulate:a", 0.35 + 0.65 * phase, sec)


func hide_moon(sec := 0.5) -> void:
	var tw := create_tween().set_parallel()
	tw.tween_property(moon, "modulate:a", 0.0, sec)
	tw.tween_property(moonlight, "modulate:a", 0.0, sec)
	_slit_glass.color = Color("#2d2d31")


func _process(_delta: float) -> void:
	_tube.queue_redraw()


func _draw_tube() -> void:
	if brandon == null or not tube_on:
		return
	var a := DOSING + Vector2(20, -76)
	var b := brandon.position + Vector2(-43, -88) * 0.92
	var mid := (a + b) / 2 + Vector2(0, 46)
	var pts := Pen.curve([a, mid, b])
	_tube.draw_polyline(pts, Pen.tone(0.7), 3.0)
