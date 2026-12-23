class_name Credits
extends Control
## Credits that roll up over whatever is on screen. Text lives in data/credits.txt.
## The drawing is rubbed out a little behind each line, so it can be read.

signal finished

const SPEED := 46.0
const SIZE := 34
const LINE := 46.0

var _roll := Control.new()
var _height := 0.0


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_roll.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_roll.position = Vector2(640, 740)
	add_child(_roll)
	for line in FileAccess.get_file_as_string("res://data/credits.txt").strip_edges().split("\n"):
		if line.strip_edges() != "":
			var l := UiStyle.label(line, UiStyle.hand(), SIZE)
			l.add_theme_stylebox_override("normal", UiStyle.rubbed())
			var w := UiStyle.hand().get_string_size(line, HORIZONTAL_ALIGNMENT_LEFT, -1, SIZE).x
			l.position = Vector2(-w / 2.0, _height)
			_roll.add_child(l)
		_height += LINE


func _process(delta: float) -> void:
	_roll.position.y -= SPEED * delta
	if _roll.position.y < -_height - 20:
		finished.emit()
		set_process(false)
