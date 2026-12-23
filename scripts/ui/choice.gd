class_name Choice
extends Control
## A short list of options with one pencilled outline around the selected one.
## Used for log answers, signatures, the title and the pause menu.

signal chosen(index: int)

var _labels: Array[Label] = []
var _sel := 0
var _boxes: Array[Sketch] = []
var _done := false


func _init(options: Array, vertical := false, font: Font = null, font_size := 26, gap := 56.0) -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	var f := font if font else UiStyle.mono()
	var x := 0.0
	var y := 0.0
	var widest := 0.0
	for i in options.size():
		var l := UiStyle.label(options[i], f, font_size)
		var w := f.get_string_size(options[i], HORIZONTAL_ALIGNMENT_LEFT, -1, font_size)
		l.size = w
		_labels.append(l)
		widest = maxf(widest, w.x)
		l.position = Vector2(x, y)
		if vertical:
			y += w.y + gap
		else:
			x += w.x + gap
	# Centre the list on this node.
	var total := x - gap
	for l in _labels:
		if vertical:
			l.position.x = -l.size.x / 2
		else:
			l.position.x -= total / 2
	for i in _labels.size():
		var b := _outline(i)
		add_child(b)
		_boxes.append(b)
	for l in _labels:
		add_child(l)
	_refresh()


func _outline(i: int) -> Sketch:
	var b := Sketch.new(200 + i)
	var l := _labels[i]
	b.box(Rect2(l.position - Vector2(16, 6), l.size + Vector2(32, 12)), Pen.OCHRE, {"w": 0.55, "rough": 0.7})
	return b


func count() -> int:
	return _labels.size()


## Change one option; its outline grows or shrinks around it.
func set_text(i: int, text: String) -> void:
	var l := _labels[i]
	var middle := l.position.x + l.size.x / 2.0
	l.text = text
	l.size = l.get_theme_font("font").get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, l.get_theme_font_size("font_size"))
	l.position.x = middle - l.size.x / 2.0
	var old := _boxes[i]
	_boxes[i] = _outline(i)
	add_child(_boxes[i])
	move_child(_boxes[i], old.get_index())
	old.queue_free()
	_refresh()


func select(i: int) -> void:
	_sel = posmod(i, _labels.size())
	_refresh()


func confirm() -> void:
	chosen.emit(_sel)


func _refresh() -> void:
	for i in _labels.size():
		_boxes[i].visible = i == _sel
		_labels[i].modulate.a = 1.0 if i == _sel else 0.6


func _input(e: InputEvent) -> void:
	if not is_visible_in_tree():
		return
	if e is InputEventMouse:
		var at := _hit((e as InputEventMouse).position)
		if at >= 0 and at != _sel:
			select(at)
		if at >= 0 and e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT:
			get_viewport().set_input_as_handled()
			confirm()
		return
	if e.is_action_pressed("move_left") or e.is_action_pressed("move_up"):
		select(_sel - 1)
		Sound.play("tap_stamp" if GameState.part == 2 else "click", -20.0)
	elif e.is_action_pressed("move_right") or e.is_action_pressed("move_down"):
		select(_sel + 1)
		Sound.play("tap_stamp" if GameState.part == 2 else "click", -20.0)
	elif e.is_action_pressed("interact"):
		get_viewport().set_input_as_handled()
		confirm()
		return
	else:
		return
	get_viewport().set_input_as_handled()


func _hit(p: Vector2) -> int:
	var local := get_global_transform_with_canvas().affine_inverse() * p
	for i in _labels.size():
		if Rect2(_labels[i].position, _labels[i].size).grow(14).has_point(local):
			return i
	return -1
