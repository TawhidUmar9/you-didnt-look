class_name Slip
extends Node2D
## A paper slip with the crest. Lines are typed onto it by the Authority.
## Origin: top centre.

var size := Vector2(620, 260)

var _lines := Node2D.new()
var _y := 0.0
var _font_size := UiStyle.PRINT


func _init(slip_size := Vector2(620, 260), with_crest := true, font_size := UiStyle.PRINT) -> void:
	size = slip_size
	_font_size = font_size
	var paper := Sketch.new(91)
	add_child(paper)
	var r := Rect2(-size.x / 2, 0, size.x, size.y)
	paper.fill_box(r, Color("#212125"))
	paper.box(r, Pen.INK, {"w": 0.8})
	if with_crest:
		var c := Props.crest(0.26, Pen.INK, 0.5)
		c.position = Vector2(size.x / 2 - 40, 44)
		add_child(c)
	add_child(_lines)
	_y = 24.0


## Type one more line. Wait for it with `await main.typed(slip.print_line(...))`.
func print_line(text: String, opts := {}) -> TypedText:
	var t := TypedText.new()
	t.size = Vector2(size.x - 60, 10)
	t.position = Vector2(-size.x / 2 + 30, _y)
	t.font = UiStyle.mono()
	t.font_size = _font_size
	t.align = HORIZONTAL_ALIGNMENT_LEFT
	t.stays = true
	t.outline = false
	_lines.add_child(t)
	t.type(text.to_upper(), "stamp", opts)
	_y += t.text_height() + 8.0
	return t


func clear() -> void:
	for c in _lines.get_children():
		c.queue_free()
	_y = 24.0


## His initial: a quick mark that cannot be read as a name.
func initial(at := Vector2.INF) -> void:
	var s := Sketch.new(92)
	s.position = at if at != Vector2.INF else Vector2(size.x / 2 - 170, _y + 6)
	s.path(Pen.curve([Vector2(0, 20), Vector2(16, -8), Vector2(26, 22), Vector2(40, -4), Vector2(48, 20), Vector2(92, 8)]), Pen.INK, {"neat": true, "w": 0.7})
	s.reveal = 0.0
	_lines.add_child(s)
	create_tween().tween_property(s, "reveal", 1.0, 0.4)
