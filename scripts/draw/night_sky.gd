class_name NightSky
extends Node2D
## Night, with the whole moon in it, and fog lying over far trees.

var moon: Moon


func _init(moon_at := Vector2(640, 168), radius := 92.0, horizon := 520.0, height := 720.0) -> void:
	var top := -height
	var sky := Polygon2D.new()
	sky.polygon = PackedVector2Array([Vector2(-400, top), Vector2(1700, top), Vector2(1700, horizon + 260), Vector2(-400, horizon + 260)])
	sky.vertex_colors = PackedColorArray([Color("#0f0f13"), Color("#0f0f13"), Color("#232327"), Color("#232327")])
	add_child(sky)
	moon = Moon.new(radius, 1.0)
	moon.position = moon_at
	add_child(moon)
	for i in 15:
		var t := Props.tree(110 + 40 * absf(Pen.rnd(i, 61)), i + 30, 0.3)
		t.position = Vector2(-120 + i * 108 + 26 * Pen.rnd(i, 62), horizon + 22)
		add_child(t)
	var haze := Polygon2D.new()
	haze.polygon = PackedVector2Array([Vector2(-400, horizon - 110), Vector2(1700, horizon - 110), Vector2(1700, horizon + 260), Vector2(-400, horizon + 260)])
	haze.vertex_colors = PackedColorArray([Color(0.6, 0.6, 0.62, 0.0), Color(0.6, 0.6, 0.62, 0.0), Color(0.6, 0.6, 0.62, 0.24), Color(0.6, 0.6, 0.62, 0.24)])
	add_child(haze)
