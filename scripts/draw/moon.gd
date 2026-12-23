class_name Moon
extends Node2D
## The moon: soft silver, with a glow. `phase` runs from 0 (dark) to 1 (whole).

var radius := 60.0
var phase := 1.0:
	set(v):
		phase = v
		queue_redraw()
## 1 is the night moon. Lower values are pale, as in daylight.
var strength := 1.0:
	set(v):
		strength = v
		queue_redraw()

static var _glow: GradientTexture2D


func _init(r := 60.0, p := 1.0) -> void:
	radius = r
	phase = p


static func glow_texture() -> GradientTexture2D:
	if _glow == null:
		var g := Gradient.new()
		g.set_color(0, Color(1, 1, 1, 1))
		g.set_color(1, Color(1, 1, 1, 0))
		g.add_point(0.35, Color(1, 1, 1, 0.34))
		_glow = GradientTexture2D.new()
		_glow.gradient = g
		_glow.fill = GradientTexture2D.FILL_RADIAL
		_glow.fill_from = Vector2(0.5, 0.5)
		_glow.fill_to = Vector2(1.0, 0.5)
		_glow.width = 256
		_glow.height = 256
	return _glow


func _draw() -> void:
	if phase <= 0.01:
		return
	var glow := radius * 4.2
	draw_texture_rect(glow_texture(), Rect2(-glow, -glow, glow * 2, glow * 2), false, Color(Pen.MOON, 0.42 * strength * (0.35 + 0.65 * phase)))
	draw_colored_polygon(shape(radius, phase), Pen.PAPER.lerp(Pen.MOON, strength))
	if phase > 0.6:
		# A few pale marks, drawn once, always in the same places.
		for i in 6:
			var p := Vector2(Pen.rnd(i, 91), Pen.rnd(i, 92)) * radius * 0.55
			draw_circle(p, radius * (0.09 + 0.06 * absf(Pen.rnd(i, 93))), Color(0.36, 0.40, 0.48, 0.2))


## The lit part, as a polygon: the right-hand limb and the terminator.
static func shape(r: float, p: float) -> PackedVector2Array:
	var pts := PackedVector2Array()
	var n := 22
	for i in n + 1:
		var a := -PI / 2.0 + PI * i / n
		pts.append(Vector2(cos(a), sin(a)) * (r + Pen.noise(i * 0.7, 31) * r * 0.02))
	var k := 1.0 - 2.0 * p   # 1: new, 0: half, -1: whole
	for i in range(1, n):
		var a := PI / 2.0 - PI * i / n
		pts.append(Vector2(cos(a) * k * r, sin(a) * r))
	return pts
