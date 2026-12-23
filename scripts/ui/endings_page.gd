class_name EndingsPage
extends Node2D
## The endings the player has found, and the things they did along the way.
## Found: a full moon. Not yet: a circle with a little bit left open.

signal closed

const LEFT := 150.0
const RIGHT := 690.0
const TOP := 146.0
const ROW := 71.0


func _ready() -> void:
	var title := UiStyle.label("Endings", UiStyle.hand(), 54)
	title.position = Vector2(340, 34)
	title.size = Vector2(600, 60)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	add_child(title)
	_column("ENDINGS", Progress.ENDINGS, LEFT)
	_column("ALONG THE WAY", Progress.ALONG_THE_WAY, RIGHT)
	var back := Choice.new(["Back"], true, UiStyle.hand(), 30)
	back.position = Vector2(640, 660)
	back.chosen.connect(func(_i: int): closed.emit())
	add_child(back)
	Progress.mark_seen()


func _column(head: String, ids: Array, x: float) -> void:
	var h := UiStyle.label("%s   %d of %d" % [head, Progress.count(ids), ids.size()], UiStyle.mono(), 21, Pen.tone(0.85))
	h.position = Vector2(x, TOP - 34)
	add_child(h)
	for i in ids.size():
		_row(ids[i], Vector2(x, TOP + ROW * i))


func _row(id: String, at: Vector2) -> void:
	var found := Progress.has(id)
	var text: Array = Progress.TEXT[id]
	var middle := at + Vector2(14, 34)
	if found:
		var moon := Moon.new(11.0)
		moon.position = middle
		add_child(moon)
	else:
		var ring := Sketch.new(330 + Progress.TEXT.keys().find(id))
		var pts := PackedVector2Array()
		for k in 19:
			var a := -1.1 + (TAU - 0.6) * k / 18.0
			pts.append(middle + Vector2(cos(a), sin(a)) * 11.0)
		ring.path(pts, Pen.tone(0.45), {"neat": true, "w": 0.5})
		add_child(ring)
	if found:
		var l := UiStyle.label(text[0], UiStyle.hand(), 32)
		l.position = at + Vector2(48, 0)
		add_child(l)
	else:
		var t := TypedText.new()
		t.font_size = 30
		t.align = HORIZONTAL_ALIGNMENT_LEFT
		t.color = Pen.tone(0.4)
		t.outline = false
		t.size = Vector2(420, 40)
		t.position = at + Vector2(48, 2)
		add_child(t)
		var words := PackedStringArray()
		for w in (text[0] as String).split(" "):
			words.append("▒".repeat(w.length()))
		t.type(" ".join(words), "pencil", {"silent": true, "keep": true})
		t.complete()
	var under := UiStyle.label(text[2] if found else text[1], UiStyle.hand(), 24, Pen.tone(0.8 if found else 0.62))
	under.position = at + Vector2(48, 35)
	add_child(under)


func _unhandled_input(e: InputEvent) -> void:
	if e.is_action_pressed("pause_game") or e.is_action_pressed("back"):
		get_viewport().set_input_as_handled()
		closed.emit()
