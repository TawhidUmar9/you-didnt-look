class_name ChapterPage
extends Node2D
## The chapters, one column for each part. A chapter opens once the story has
## reached it; until then it is a smudge.

signal picked(index: int)
signal closed

const COLUMNS := {1: 96.0, 2: 520.0, 3: 872.0}
const TOP := 170.0
const ROW := 39.0
const SIZE := 30
const BACK := -1

var _labels := {}                # chapter index, or BACK: Label
var _boxes := {}
var _columns: Array = []         # the open chapters of each part
var _sel := BACK
var _last := 0                   # the chapter that Back was reached from
var _asked := BACK               # the chapter that would replace the saved game
var _note: Label


func _ready() -> void:
	var title := UiStyle.label("Chapters", UiStyle.hand(), 54)
	_centre(title, 34)
	var rows := {1: 0, 2: 0, 3: 0}
	var open := {1: [], 2: [], 3: []}
	for i in StoryFlow.CHAPTERS.size():
		var c: Array = StoryFlow.CHAPTERS[i]
		var part: int = c[0]
		var at := Vector2(COLUMNS[part], TOP + ROW * rows[part])
		rows[part] += 1
		if i <= Progress.reached():
			var text: String = c[4] if c[3] == "" else "%s   %s" % [c[3], c[4]]
			_entry(i, text, at)
			open[part].append(i)
		else:
			_smudge("▒▒▒▒ ▒▒▒▒▒▒" if i % 2 == 0 else "▒▒▒▒▒ ▒▒▒▒", at)
	for part: int in COLUMNS:
		var known: bool = not open[part].is_empty()
		var card: String = StoryFlow.CARDS[part] if known else (StoryFlow.CARDS[part] as String).get_slice(":", 0)
		var head := UiStyle.label(card, UiStyle.mono(), 21, Pen.tone(0.85 if known else 0.45))
		head.position = Vector2(COLUMNS[part], TOP - 44)
		add_child(head)
		if known:
			_columns.append(open[part])
	_note = UiStyle.label("", UiStyle.hand(), 27, Pen.tone(0.8))
	_centre(_note, 611)
	_entry(BACK, "Back", Vector2(640 - UiStyle.hand().get_string_size("Back", HORIZONTAL_ALIGNMENT_LEFT, -1, SIZE).x / 2, 660))
	_select(Progress.reached())


func _centre(l: Label, y: float) -> void:
	l.position = Vector2(140, y)
	l.size = Vector2(1000, 40)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	add_child(l)


func _entry(i: int, text: String, at: Vector2) -> void:
	var l := UiStyle.label(text, UiStyle.hand(), SIZE)
	l.size = UiStyle.hand().get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, SIZE)
	l.position = at
	var b := Sketch.new(260 + i)
	b.box(Rect2(at - Vector2(12, 1), l.size + Vector2(24, 2)), Pen.OCHRE, {"w": 0.5, "rough": 0.6})
	add_child(b)
	add_child(l)
	_labels[i] = l
	_boxes[i] = b


func _smudge(text: String, at: Vector2) -> void:
	var t := TypedText.new()
	t.font_size = SIZE
	t.align = HORIZONTAL_ALIGNMENT_LEFT
	t.color = Pen.tone(0.32)
	t.outline = false
	t.size = Vector2(300, 40)
	t.position = at
	add_child(t)
	t.type(text, "pencil", {"silent": true, "keep": true})
	t.complete()


func _select(i: int) -> void:
	_sel = i
	if i != BACK:
		_last = i
	_asked = BACK
	for k: int in _labels:
		_boxes[k].visible = k == i
		_labels[k].modulate.a = 1.0 if k == i else 0.65
	_note.text = ""


func _confirm() -> void:
	if _sel == BACK:
		closed.emit()
	elif GameState.has_save() and _asked != _sel:
		# There is one saved game. Ask once.
		_asked = _sel
		_note.text = "This replaces your saved game. Choose it again to start here."
		Sound.play("click", -14.0)
	else:
		picked.emit(_sel)


## Up and down stay in the column and go through Back. Left and right change column.
func _move(dir: Vector2i) -> void:
	var here := _last
	var col := 0
	for c in _columns.size():
		if here in _columns[c]:
			col = c
	var list: Array = _columns[col]
	var row := list.find(here)
	if dir.y != 0:
		var to := (list.size() if _sel == BACK else row) + dir.y
		to = posmod(to, list.size() + 1)
		_select(BACK if to == list.size() else list[to])
	elif _sel != BACK:
		list = _columns[posmod(col + dir.x, _columns.size())]
		_select(list[mini(row, list.size() - 1)])
	Sound.play("click", -20.0)


func _input(e: InputEvent) -> void:
	if not is_visible_in_tree():
		return
	if e is InputEventMouse:
		var at: Variant = _hit((e as InputEventMouse).position)
		if at == null:
			return
		if at != _sel:
			_select(at)
		if e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT:
			get_viewport().set_input_as_handled()
			_confirm()
		return
	for a: Array in [["move_left", Vector2i.LEFT], ["move_right", Vector2i.RIGHT], ["move_up", Vector2i.UP], ["move_down", Vector2i.DOWN]]:
		if e.is_action_pressed(a[0]):
			get_viewport().set_input_as_handled()
			_move(a[1])
			return
	if e.is_action_pressed("interact"):
		get_viewport().set_input_as_handled()
		_confirm()
	elif e.is_action_pressed("pause_game") or e.is_action_pressed("back"):
		get_viewport().set_input_as_handled()
		closed.emit()


## The entry under the mouse, or null.
func _hit(p: Vector2) -> Variant:
	var local := get_global_transform_with_canvas().affine_inverse() * p
	for i: int in _labels:
		if Rect2(_labels[i].position, _labels[i].size).grow_individual(12, 0, 12, 0).has_point(local):
			return i
	return null
