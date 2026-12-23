class_name Pen
## The author's hand, as numbers. Turns a clean path into an uneven pen stroke:
## lean, shake, swelling weight, corner overshoot, restrokes and pen lifts.
## Everything is seeded, so a shape is the same every time a scene loads.

const PAPER := Color("#18181B")
const INK := Color("#E4E0D6")
const OCHRE := Color("#E2C26B")
## Cool silver, bright enough to stand apart from the warm ink after the grey pass.
const MOON := Color("#D3E2F8")
## Old paper: a tired tint, far weaker than the ochre of the pencil.
const YELLOWED := Color("#8E8669")
## Strokes that should stay as drawn: no pen lifts.
const NEAT := {"neat": true}

const STEP := 14.0
const LEAN := 2.5
const SHAKE := 1.0
const WIDTH_MIN := 3.0
const WIDTH_MAX := 7.0


## Ink at a lower strength, mixed with the paper so overlaps do not show.
static func tone(strength: float) -> Color:
	return PAPER.lerp(INK, strength)


## Smooth 1D noise in -1..1.
static func noise(x: float, s: int) -> float:
	var i := floori(x)
	var f := x - i
	f = f * f * (3.0 - 2.0 * f)
	return lerpf(rnd(i, s), rnd(i + 1, s), f)


## A repeatable random number in -1..1.
static func rnd(i: int, s: int) -> float:
	return float(hash(Vector2i(i, s)) % 20001) / 10000.0 - 1.0


## One pen stroke along `path`. Returns [{pts, widths}], one entry per pen-down.
## Options: w (weight), rough (lean and shake), closed (no overshoot), neat (no lifts).
static func stroke(path: PackedVector2Array, s: int, opts := {}) -> Array:
	var w: float = opts.get("w", 1.0)
	var rough: float = opts.get("rough", 1.0)
	var out: Array = []
	var pts := _resample(path, s, opts.get("closed", false), rough)
	if pts.size() < 2:
		return out
	out.append_array(_pass(pts, s, w, rough, opts.get("neat", false)))
	# About one stroke in five is drawn twice.
	if rnd(3, s) > 0.6 and not opts.get("neat", false):
		var shift := Vector2(rnd(4, s), rnd(5, s)).normalized() * 2.5 * rough
		var again := PackedVector2Array()
		for p in pts:
			again.append(p + shift)
		out.append_array(_pass(again, s + 7919, w * 0.8, rough, true))
	return out


static func _resample(path: PackedVector2Array, s: int, closed: bool, rough: float) -> PackedVector2Array:
	var p := path.duplicate()
	if p.size() < 2:
		return p
	if closed:
		p.append(p[0])
	elif rough > 0.0:
		# Ends overshoot the corner, or stop a little short.
		var total := 0.0
		for i in p.size() - 1:
			total += p[i].distance_to(p[i + 1])
		var reach := clampf(total / 60.0, 0.15, 1.0) * rough
		for end in 2:
			var a := 0 if end == 0 else p.size() - 1
			var b := 1 if end == 0 else p.size() - 2
			var d := (p[a] - p[b]).normalized()
			var amount := (5.5 + 2.5 * rnd(10 + end, s)) * reach
			p[a] += d * (amount if rnd(20 + end, s) > -0.5 else -amount)
	var out := PackedVector2Array([p[0]])
	for i in p.size() - 1:
		var seg := p[i].distance_to(p[i + 1])
		var n := maxi(1, roundi(seg / STEP))
		for k in range(1, n + 1):
			out.append(p[i].lerp(p[i + 1], float(k) / n))
	return out


static func _pass(pts: PackedVector2Array, s: int, w: float, rough: float, neat: bool) -> Array:
	var moved := PackedVector2Array()
	var widths := PackedFloat32Array()
	var along := 0.0
	var last := pts.size() - 1
	for i in pts.size():
		if i > 0:
			along += pts[i].distance_to(pts[i - 1])
		var dir := (pts[mini(i + 1, last)] - pts[maxi(i - 1, 0)]).normalized()
		var side := Vector2(-dir.y, dir.x)
		var off := noise(along / 90.0, s) * LEAN + noise(along / 15.0, s + 101) * SHAKE
		moved.append(pts[i] + side * off * rough)
		var press := noise(along / 60.0, s + 202) * 0.5 + 0.5
		widths.append(lerpf(WIDTH_MIN, WIDTH_MAX, press) * w)
	var out: Array = []
	# Now and then the pen lifts for a few pixels.
	if not neat and moved.size() > 8 and rnd(6, s) > 0.55:
		var cut := clampi(int((rnd(7, s) * 0.3 + 0.5) * moved.size()), 2, moved.size() - 3)
		var gap := (moved[cut + 1] - moved[cut]).normalized() * (4.5 + 1.5 * rnd(8, s))
		var a := moved.slice(0, cut + 1)
		var b := moved.slice(cut)
		b[0] += gap
		out.append({"pts": a, "widths": widths.slice(0, cut + 1)})
		out.append({"pts": b, "widths": widths.slice(cut)})
	else:
		out.append({"pts": moved, "widths": widths})
	return out


## Points of an ellipse arc, for round shapes.
static func arc(c: Vector2, r: Vector2, from := 0.0, to := TAU, n := 0) -> PackedVector2Array:
	var count := n if n > 0 else maxi(6, int(absf(to - from) * maxf(r.x, r.y) / 10.0))
	var out := PackedVector2Array()
	for i in count + 1:
		var a := lerpf(from, to, float(i) / count)
		out.append(c + Vector2(cos(a) * r.x, sin(a) * r.y))
	return out


## A smooth curve through the given points.
static func curve(points: Array) -> PackedVector2Array:
	var c := Curve2D.new()
	for i in points.size():
		var prev: Vector2 = points[maxi(i - 1, 0)]
		var next: Vector2 = points[mini(i + 1, points.size() - 1)]
		var t := (next - prev) / 6.0
		c.add_point(points[i], -t, t)
	return c.tessellate(4, 6.0)
