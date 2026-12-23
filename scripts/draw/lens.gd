class_name Lens
extends Node2D
## The lens in the ceiling. It turns, and its light sweeps over the cell and away.
## Origin: the lens itself. `lit` is true while the light is on the cell.

const CYCLE := 6.4
const ON_SHARE := 0.42     # how much of each cycle the light spends on the cell

var reach := Vector2(0, 470)    # from the lens to the floor of the cell
var away := 560.0               # how far aside the light rests
var width := 250.0
var lit := false
var running := true
var _t := CYCLE * 0.12

var _eye := Sketch.new(95)


func _init(to_floor := Vector2(0, 470), swing := 560.0, light_width := 250.0) -> void:
	reach = to_floor
	away = swing
	width = light_width
	add_child(_eye)
	_eye.fill(Pen.arc(Vector2.ZERO, Vector2(26, 18), 0, TAU, 16).slice(0, 16))
	_eye.line(Vector2(-40, -16), Vector2(40, -18))
	_eye.ellipse(Vector2.ZERO, Vector2(26, 18), Pen.INK, {"neat": true})
	_eye.ellipse(Vector2(0, 3), Vector2(9, 8), Pen.INK, {"neat": true, "w": 0.8})


func _process(delta: float) -> void:
	if running:
		_t = fposmod(_t + delta, CYCLE)
	lit = absf(_offset()) < width * 0.62
	_eye.rotation = -_offset() * 0.0006
	queue_redraw()


## Sideways distance of the light from the cell. It lingers on the cell and away from it.
func _offset() -> float:
	var p := _t / CYCLE
	var half := ON_SHARE / 2.0
	var move := 0.12
	if p < half - move / 2 or p > 1.0 - half + move / 2:
		return 0.0
	if p < half + move / 2:
		return -away * smoothstep(0.0, 1.0, (p - (half - move / 2)) / move)
	if p > 1.0 - half - move / 2:
		return away * smoothstep(0.0, 1.0, (1.0 - half + move / 2 - p) / move)
	# Resting: it wanders on over the neighbouring cells, then comes back from the other side.
	var rest := (p - half - move / 2) / (1.0 - 2.0 * half - move)
	return (-away if rest < 0.5 else away) * (1.0 + 1.4 * sin(PI * rest))


func _draw() -> void:
	var to := reach + Vector2(_offset(), 0)
	var w := width
	var col := Color(0.86, 0.87, 0.86, 0.17)
	draw_polygon(PackedVector2Array([Vector2(-10, 6), Vector2(10, 6), to + Vector2(w, 0), to - Vector2(w, 0)]),
		PackedColorArray([Color(col, 0.30), Color(col, 0.30), col, col]))
	draw_colored_polygon(Pen.arc(to, Vector2(w, 34), 0, TAU, 24).slice(0, 24), Color(col, 0.16))
