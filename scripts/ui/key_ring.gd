class_name KeyRing
extends Control
## The outline around a key that has to be held, not pressed. It fills while the
## key is down. Until then a faint line runs around it, to show what to do.
## A child of the prompt, so it moves with it.

const ROOM := 6.0              # between the letter and the outline
const SWEEP := 1.5             # seconds for the faint line to go around once
const REST := 0.7              # and between two rounds

var done := 0.0

var _keys: Array[Rect2] = []
var _down: Array = []
var _t := 0.0


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	hide()


## `keys`: where each letter is on the prompt. `down`: which of them are held now.
func show_on(keys: Array[Rect2], how_far: float, down: Array) -> void:
	if not visible:
		_t = 0.0
		show()
	_keys = keys
	_down = down
	done = clampf(how_far, 0.0, 1.0)


func _process(delta: float) -> void:
	_t += delta
	if visible:
		queue_redraw()


func _draw() -> void:
	var idle := done <= 0.0 and not _down.has(true)
	for i in _keys.size():
		var line := outline(_keys[i], i)
		draw_polyline(line, Color(Pen.INK, 0.85 if _down[i] else 0.42), 2.0, true)
		if done > 0.0:
			_part(line, done, Color(Pen.INK, 1.0), 5.0)
		elif idle:
			var round_ := fmod(_t, SWEEP + REST) / SWEEP
			if round_ < 1.0:
				_part(line, round_, Color(Pen.INK, 0.5 * (1.0 - round_ * round_)), 4.0)


func _part(line: PackedVector2Array, share: float, col: Color, width: float) -> void:
	var last := share * (line.size() - 1)
	var pts := line.slice(0, int(last) + 1)
	if int(last) < line.size() - 1:
		pts.append(line[int(last)].lerp(line[int(last) + 1], last - int(last)))
	if pts.size() >= 2:
		draw_polyline(pts, col, width, true)


## A circle around one letter, longer around two, not quite even. It starts at
## the top and runs clockwise.
static func outline(key: Rect2, s := 0) -> PackedVector2Array:
	var r := 9.5 + ROOM
	var half := maxf(0.0, (key.size.x - 14.0) / 2.0)
	var c := key.get_center()
	var out := PackedVector2Array([c + Vector2(0, -r)])
	for k in 17:
		var a := -PI / 2 + PI * k / 16.0
		out.append(c + Vector2(half + cos(a) * r, sin(a) * r))
	for k in 17:
		var a := PI / 2 + PI * k / 16.0
		out.append(c + Vector2(-half + cos(a) * r, sin(a) * r))
	out.append(c + Vector2(0, -r))
	for k in range(1, out.size() - 1):
		out[k] += (out[k] - c).normalized() * Pen.noise(k * 0.28, 410 + s) * 0.9
	return out
