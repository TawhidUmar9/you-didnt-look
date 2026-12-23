class_name Steam
extends Node2D
## Three thin lines of steam.

var strength := 1.0
var _t := 0.0


func _process(delta: float) -> void:
	_t += delta
	queue_redraw()


func _draw() -> void:
	for k in 3:
		var pts := PackedVector2Array()
		var x := (k - 1) * 17.0
		for i in 9:
			var h := i / 8.0
			pts.append(Vector2(x + sin(h * 5.0 + _t * 1.7 + k * 1.9) * 6.0 * (0.4 + h), -10.0 - h * (62.0 + k % 2 * 14.0)))
		for i in 8:
			draw_line(pts[i], pts[i + 1], Color(Pen.INK, 0.5 * strength * (1.0 - i / 8.0)), 3.5)
