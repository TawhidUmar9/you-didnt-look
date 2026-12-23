class_name Fog
extends Node2D
## Four slow blobs of fog, on every scene.

var density := 1.0
var _t := 0.0


func _process(delta: float) -> void:
	_t += delta
	queue_redraw()


func _draw() -> void:
	var tex := Moon.glow_texture()
	for i in 4:
		var x := fposmod(_t * (10.0 + i * 6.0) + i * 420.0, 1280.0 + 900.0) - 450.0
		var y := 500.0 + i * 42.0 + sin(_t * 0.3 + i) * 14.0
		draw_texture_rect(tex, Rect2(x - 420, y - 230, 840, 460), false, Color(0.78, 0.77, 0.74, 0.085 * density))
