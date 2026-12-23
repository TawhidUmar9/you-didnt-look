class_name Sketch
extends Node2D
## A drawing made of pen strokes. Add strokes once when a scene is built; the
## result is cached as triangles and never re-rolled. The shader does the wobble.

## 0..1: how much of the drawing has been drawn so far, in stroke order.
var reveal := 1.0:
	set(v):
		reveal = clampf(v, 0.0, 1.0)
		queue_redraw()

var _seed := 1
var _count := 0
var _verts := PackedVector2Array()
var _colors := PackedColorArray()


func _init(base_seed := 1) -> void:
	_seed = base_seed * 1000


func clear() -> void:
	_verts.clear()
	_colors.clear()
	_count = 0
	queue_redraw()


func line(a: Vector2, b: Vector2, col := Pen.INK, opts := {}) -> Sketch:
	return path(PackedVector2Array([a, b]), col, opts)


## One continuous stroke through several points.
func path(points: PackedVector2Array, col := Pen.INK, opts := {}) -> Sketch:
	_count += 1
	for part in Pen.stroke(points, _seed + _count * 13, opts):
		_ribbon(part["pts"], part["widths"], col)
	queue_redraw()
	return self


## A shape made of separate strokes, one per side.
func sides(points: Array, col := Pen.INK, opts := {}, close := true) -> Sketch:
	var n := points.size()
	for i in (n if close else n - 1):
		line(points[i], points[(i + 1) % n], col, opts)
	return self


func box(r: Rect2, col := Pen.INK, opts := {}) -> Sketch:
	return sides([r.position, Vector2(r.end.x, r.position.y), r.end, Vector2(r.position.x, r.end.y)], col, opts)


func ellipse(c: Vector2, r: Vector2, col := Pen.INK, opts := {}) -> Sketch:
	# Not quite closed: the pen starts and ends in slightly different places.
	var from := Pen.rnd(_count, _seed) * PI
	return path(Pen.arc(c, r, from, from + TAU + 0.12), col, opts)


func hatch(r: Rect2, col: Color, gap := 26.0, lean := 0.45, opts := {}) -> Sketch:
	var x := r.position.x - r.size.y * lean
	var i := 0
	while x < r.end.x:
		var a := Vector2(x, r.end.y)
		var b := Vector2(x + r.size.y * lean, r.position.y)
		# Keep each hatch line inside the box.
		if a.x < r.position.x:
			a = a.lerp(b, (r.position.x - a.x) / maxf(1.0, b.x - a.x))
		if b.x > r.end.x:
			b = b.lerp(a, (b.x - r.end.x) / maxf(1.0, b.x - a.x))
		if a.distance_to(b) > 14.0:
			var trim := 0.06 + 0.05 * Pen.rnd(i, _seed + 55)
			line(a.lerp(b, trim), b.lerp(a, trim), col, opts)
		x += gap * (1.0 + 0.3 * Pen.rnd(i, _seed + 77))
		i += 1
	return self


## A flat shape in paper colour (or any other), used to hide lines behind an object.
func fill(points: PackedVector2Array, col := Pen.PAPER) -> Sketch:
	for i in Geometry2D.triangulate_polygon(points):
		_verts.append(points[i])
		_colors.append(col)
	queue_redraw()
	return self


func fill_box(r: Rect2, col := Pen.PAPER) -> Sketch:
	return fill(PackedVector2Array([r.position, Vector2(r.end.x, r.position.y), r.end, Vector2(r.position.x, r.end.y)]), col)


func _ribbon(pts: PackedVector2Array, widths: PackedFloat32Array, col: Color) -> void:
	for i in pts.size():
		var r := widths[i] * 0.5
		# Round joints and caps, a little blocky like a scanned page.
		for k in 6:
			var a := k * TAU / 6.0
			_tri(pts[i], pts[i] + Vector2.from_angle(a) * r, pts[i] + Vector2.from_angle(a + TAU / 6.0) * r, col)
		if i == 0:
			continue
		var d := (pts[i] - pts[i - 1]).normalized()
		var n := Vector2(-d.y, d.x)
		var r0 := widths[i - 1] * 0.5
		_tri(pts[i - 1] - n * r0, pts[i - 1] + n * r0, pts[i] + n * r, col)
		_tri(pts[i - 1] - n * r0, pts[i] + n * r, pts[i] - n * r, col)


func _tri(a: Vector2, b: Vector2, c: Vector2, col: Color) -> void:
	_verts.append(a)
	_verts.append(b)
	_verts.append(c)
	for k in 3:
		_colors.append(col)


func _draw() -> void:
	var n := int(_verts.size() / 3 * reveal) * 3
	if n < 3:
		return
	var idx := PackedInt32Array(range(n))
	RenderingServer.canvas_item_add_triangle_array(get_canvas_item(), idx, _verts, _colors)
