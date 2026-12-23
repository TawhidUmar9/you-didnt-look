class_name Tube
extends RefCounted
## Arms, legs and hair: soft tubes with an uneven pen outline.
## Two passes make a clean join. Ink everything that belongs together, then lay
## the paper over it, and no line is left inside the shape.

var _verts := PackedVector2Array()
var _colors := PackedColorArray()


func clear() -> void:
	_verts.clear()
	_colors.clear()


## A tube along `pts`, `radii` wide at each point. `grow` is the weight of the ink.
## `caps`: 1 rounds the start, 2 rounds the end, 3 both.
func add(pts: PackedVector2Array, radii: PackedFloat32Array, col: Color, grow := 0.0, s := 1, caps := 3) -> void:
	var n := pts.size()
	if n < 2:
		return
	var last_a := Vector2.ZERO
	var last_b := Vector2.ZERO
	var along := 0.0
	for i in n:
		var dir := (pts[mini(i + 1, n - 1)] - pts[maxi(i - 1, 0)]).normalized()
		var side := Vector2(-dir.y, dir.x)
		if i > 0:
			along += pts[i].distance_to(pts[i - 1])
		var a := pts[i] + side * (radii[i] + _weight(grow, along, s))
		var b := pts[i] - side * (radii[i] + _weight(grow, along, s + 31))
		if i > 0:
			_tri(last_a, last_b, a, col)
			_tri(last_b, b, a, col)
		last_a = a
		last_b = b
		if (i == 0 and caps & 1) or (i == n - 1 and caps & 2):
			_cap(pts[i], radii[i] + grow, dir.angle() + (PI if i == 0 else 0.0), col)


func _weight(grow: float, along: float, s: int) -> float:
	return 0.0 if grow <= 0.0 else grow * (1.0 + 0.34 * Pen.noise(along / 24.0, s))


## Half a circle, facing `angle`.
func _cap(c: Vector2, r: float, angle: float, col: Color) -> void:
	var from := c + Vector2.from_angle(angle - PI / 2) * r
	for k in 6:
		var to := c + Vector2.from_angle(angle - PI / 2 + PI * (k + 1) / 6.0) * r
		_tri(c, from, to, col)
		from = to


## A plain pen line, a little uneven.
func line(pts: PackedVector2Array, w: float, col: Color, s := 1) -> void:
	var radii := PackedFloat32Array()
	for i in pts.size():
		radii.append(w * 0.5 * (1.0 + 0.3 * Pen.noise(i * 0.7, s)))
	add(pts, radii, col)


func _tri(a: Vector2, b: Vector2, c: Vector2, col: Color) -> void:
	_verts.append(a)
	_verts.append(b)
	_verts.append(c)
	_colors.append(col)
	_colors.append(col)
	_colors.append(col)


## Call from the _draw of `on`.
func draw(on: CanvasItem) -> void:
	if _verts.size() < 3:
		return
	RenderingServer.canvas_item_add_triangle_array(on.get_canvas_item(), PackedInt32Array(range(_verts.size())), _verts, _colors)


## A limb with a soft joint: shoulder, elbow, wrist.
static func limb(a: Vector2, joint: Vector2, b: Vector2) -> PackedVector2Array:
	var out := PackedVector2Array()
	var p := a.lerp(joint, 0.55)
	var q := joint.lerp(b, 0.45)
	out.append(a)
	out.append(a.lerp(p, 0.5))
	for i in 5:
		var t := i / 4.0
		out.append(p.lerp(joint, t).lerp(joint.lerp(q, t), t))
	out.append(q.lerp(b, 0.5))
	out.append(b)
	return out


## Widths from one end to the other, for as many points as there are.
static func taper(from: float, to: float, n: int) -> PackedFloat32Array:
	var out := PackedFloat32Array()
	for i in n:
		out.append(lerpf(from, to, i / maxf(1.0, n - 1)))
	return out
