class_name LeverPanel
extends Node2D
## The dosage machine beside C-12, close: one lever, STANDARD and LOW.

signal confirmed(low: bool)

const SLOT := Rect2(626, 178, 28, 250)

var low := false
var live := false

var _handle: Sketch
var _words: Array[Label] = []


func _init() -> void:
	var paper := ColorRect.new()
	paper.color = Color(Pen.PAPER, 0.94)
	paper.position = Vector2(-80, -80)
	paper.size = Vector2(1440, 880)
	paper.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(paper)
	var s := Sketch.new(451)
	add_child(s)
	var box := Rect2(440, 90, 400, 440)
	s.fill_box(box, Color("#1d1d20"))
	s.box(box)
	s.ellipse(Vector2(520, 160), Vector2(27, 29))
	s.ellipse(Vector2(520, 236), Vector2(15, 17), Pen.INK, {"neat": true, "w": 0.8})
	s.line(Vector2(520, 160), Vector2(536, 144), Pen.INK, {"neat": true, "w": 0.7})
	s.box(SLOT, Pen.tone(0.8), {"w": 0.8})
	var tag := UiStyle.label("B759", UiStyle.mono(), 24, Pen.tone(0.8))
	tag.position = Vector2(484, 470)
	add_child(tag)
	for t: Array in [["STANDARD", 206.0], ["LOW", 384.0]]:
		var l := UiStyle.label(t[0], UiStyle.mono(), 23)
		l.position = Vector2(710, t[1])
		add_child(l)
		_words.append(l)
	_handle = Sketch.new(452)
	var h := Rect2(-46, -19, 92, 38)
	_handle.fill_box(h, Color("#2c2c30"))
	_handle.box(h, Pen.OCHRE, {"w": 0.9})
	_handle.position = Vector2(640, 220)
	add_child(_handle)
	_refresh()


func _set_low(v: bool) -> void:
	if v == low:
		return
	low = v
	Sound.play("lever", -8.0)
	create_tween().set_trans(Tween.TRANS_BACK).tween_property(_handle, "position:y", 398.0 if low else 220.0, 0.28)
	_refresh()


func _refresh() -> void:
	_words[0].modulate.a = 0.4 if low else 1.0
	_words[1].modulate.a = 1.0 if low else 0.4


func _unhandled_input(e: InputEvent) -> void:
	if not live:
		return
	if e.is_action_pressed("move_up"):
		_set_low(false)
	elif e.is_action_pressed("move_down"):
		_set_low(true)
	elif e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT:
		# Click the slot to move the lever; click the lever itself to confirm.
		var p := get_global_mouse_position()
		if absf(p.x - 640) < 200 and p.y > 170 and p.y < 440:
			var to_low := p.y > 309
			if to_low != low:
				_set_low(to_low)
				get_viewport().set_input_as_handled()
			else:
				_confirm()
	elif e.is_action_pressed("interact"):
		_confirm()


func _confirm() -> void:
	live = false
	Sound.play("click", -6.0)
	get_viewport().set_input_as_handled()
	confirmed.emit(low)
