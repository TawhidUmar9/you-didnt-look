class_name Rain
extends Node2D
## Rain: short pen strokes, falling a little to one side. `area` is what it falls
## in. Where it lands it leaves a small broken ring.

var area: Rect2
var strength := 1.0:
	set(v):
		strength = clampf(v, 0.0, 1.0)
		queue_redraw()
var on_glass := false          # against a window: slower, with drops that run down
var ground := 0.0              # y where it lands; 0 for nowhere

var _drops: Array[Vector3] = []     # x, y, and how near it is (0..1)
var _rings: Array[Vector3] = []     # x, y, age
var _slant := 0.16


func _init(where: Rect2, count := 150, amount := 1.0) -> void:
	area = where
	strength = amount
	for i in count:
		_drops.append(Vector3(randf(), randf(), randf()))


func _process(delta: float) -> void:
	for i in _drops.size():
		var d := _drops[i]
		var speed := (620.0 + 520.0 * d.z) * (0.4 if on_glass else 1.0)
		d.y += speed * delta / area.size.y
		if d.y > 1.0:
			if ground > 0.0 and d.z > 0.45 and _rings.size() < 40:
				_rings.append(Vector3(area.position.x + d.x * area.size.x, ground + 26.0 * d.z, 0.0))
			d = Vector3(randf(), d.y - 1.0 - 0.1 * randf(), randf())
		_drops[i] = d
	for i in range(_rings.size() - 1, -1, -1):
		_rings[i].z += delta * 4.5
		if _rings[i].z >= 1.0:
			_rings.remove_at(i)
	queue_redraw()


func _draw() -> void:
	var n := int(_drops.size() * strength)
	for i in n:
		var d := _drops[i]
		var length := (14.0 + 30.0 * d.z) * (0.5 if on_glass else 1.0)
		var b := area.position + Vector2(d.x * area.size.x - d.y * area.size.y * _slant * 0.3, d.y * area.size.y)
		var a := b - Vector2(-_slant * length, length)
		if not area.has_point(a) or not area.has_point(b):
			continue
		draw_line(a, b, Color(Pen.INK, (0.16 + 0.34 * d.z) * strength), 1.4 + 1.5 * d.z)
	for r in _rings:
		var w := 3.0 + 11.0 * r.z
		draw_arc(Vector2(r.x, r.y), w * 0.5, PI * 1.05, PI * 1.95, 6, Color(Pen.INK, 0.5 * (1.0 - r.z) * strength), 1.8)
	if on_glass:
		# A few drops that have run together and slide down the pane.
		for i in 5:
			var t := fposmod(Time.get_ticks_msec() / 1000.0 * (0.10 + 0.03 * i) + i * 0.37, 1.0)
			var x := area.position.x + area.size.x * (0.12 + 0.19 * i) + 3.0 * sin(t * 14.0 + i)
			var y := area.position.y + area.size.y * t
			draw_line(Vector2(x, maxf(area.position.y, y - 26.0)), Vector2(x, y), Color(Pen.INK, 0.4 * strength), 1.8)
			draw_circle(Vector2(x, y), 2.4, Color(Pen.INK, 0.65 * strength))
