class_name MindView
extends CloseViews.View
## Inside Brandon's head: the people and things he knows, drawn the way he draws,
## with his word for each one under it. What has no word has a smudge.

const WORD_Y := 556.0
const SMUDGE := "▒▒▒▒."

var _things := {}            # id: Page
var _words := {}             # id: TypedText
var _x := {}


## Get a picture ready at `x`. It is not drawn yet.
func add(id: String, parts: Array, x: float, size := 1.0, y := 320.0) -> void:
	var p := Page.new([], false)
	for part: String in parts:
		p.add_part(part)
	p.scale = Vector2(size, size)
	put(p, Vector2(x, y))
	_things[id] = p
	_x[id] = x


## Draw it, stroke by stroke. `strokes` 0 means all that is left.
func draw(id: String, strokes := 0, pace := 0.26) -> void:
	var p: Page = _things[id]
	for i in (strokes if strokes > 0 else p.remaining()):
		Sound.play("scribble", -17.0, randf_range(0.85, 1.05))
		p.draw_next(pace)
		await get_tree().create_timer(pace * 0.85, false).timeout


func draw_at_once(id: String) -> void:
	(_things[id] as Page).finish()


## Put a word under it, one tap a letter. It takes the place of the last one.
func word(id: String, text: String, silent := false) -> TypedText:
	if not _words.has(id):
		var t := TypedText.new()
		t.font_size = 46
		t.size = Vector2(300, 60)
		t.position = Vector2(_x[id] - 150, WORD_Y)
		t.stays = true
		add_child(t)
		_words[id] = t
	(_words[id] as TypedText).type(text, "finger", {"silent": silent, "keep": true})
	return _words[id]


func rub_out(id: String, sec := 1.6) -> void:
	Sound.play("scribble", -14.0, 0.45)
	create_tween().tween_property(_things[id], "modulate:a", 0.0, sec)
	if _words.has(id):
		create_tween().tween_property(_words[id], "modulate:a", 0.0, sec)


## Rub out only the last stroke, and leave the rest.
func undo(id: String, sec := 0.5) -> void:
	var p: Page = _things[id]
	create_tween().tween_property(p.last_drawn(), "modulate:a", 0.0, sec)
