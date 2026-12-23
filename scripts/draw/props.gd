class_name Props
## Small objects, drawn by code in the author's line. Each returns a Sketch
## whose origin is the natural resting point of the object.

const NEAT := {"neat": true}


## The crest: a shield, a planet with a line across it, a small rocket.
## Redrawn from the author's crest sketch. Origin: centre. About 170 x 200 at size 1.
static func crest(size := 1.0, col := Pen.INK, weight := 1.0) -> Sketch:
	var s := Sketch.new(61)
	var o := {"neat": true, "w": weight}
	var k := func(a: Array) -> PackedVector2Array:
		var out := PackedVector2Array()
		for i in range(0, a.size(), 2):
			out.append(Vector2(a[i], a[i + 1]) * size)
		return out
	var outline: PackedVector2Array = k.call([-81, -69, 0, -101, 84, -61, 82, 46, 70, 82, 40, 100, -5, 102, -48, 92, -74, 64, -82, 20])
	s.fill(outline)
	s.path(k.call([-80, -69, -40, -84, 0, -102]), col, o)
	s.path(k.call([-2, -101, 40, -78, 84, -61]), col, o)
	s.path(k.call([84, -58, 82, 10, 80, 46, 68, 82, 40, 98, -5, 103, -38, 96]), col, o)
	s.path(k.call([-24, 94, -50, 90, -72, 68, -82, 30, -82, -20, -79, -68]), col, o)
	s.path(Pen.arc(Vector2(4, 10) * size, Vector2(45, 45) * size, 0.3, TAU + 0.45, 22), col, {"neat": true, "w": weight, "rough": 0.6 * minf(1.0, size)})
	# The line across the planet.
	s.path(k.call([-38, 30, -8, 22, 14, 6, 30, -22]), col, {"neat": true, "w": weight * 0.75, "rough": minf(0.6, size)})
	s.path(k.call([-28, 38, 0, 30, 22, 12, 36, -16]), col, {"neat": true, "w": weight * 0.75, "rough": minf(0.6, size)})
	# The rocket: body, nose, two fins.
	var r := {"neat": true, "w": weight * 0.65, "rough": minf(0.4, size)}
	s.path(k.call([-20, 2, 2, -16, 10, -26, -1, -22, -26, -4, -20, 2]), col, r)
	s.path(k.call([-22, -6, -30, -5, -27, 1]), col, r)
	s.path(k.call([-17, 1, -15, 9, -10, 3]), col, r)
	return s


static func chair(size := 1.0, pushed_in := false) -> Sketch:
	var s := Sketch.new(71 if pushed_in else 72)
	var w := 58.0 * size
	var h := (118.0 if pushed_in else 150.0) * size
	s.fill_box(Rect2(-w, -h, w * 2, h))
	s.sides([Vector2(-w, 0), Vector2(-w, -h), Vector2(w, -h), Vector2(w, 0)], Pen.INK, {}, false)
	s.line(Vector2(-w, -h * 0.62), Vector2(w, -h * 0.64), Pen.INK, {"w": 0.8})
	return s


static func plate(size := 1.0) -> Sketch:
	var s := Sketch.new(73)
	s.fill(Pen.arc(Vector2.ZERO, Vector2(62, 17) * size, 0, TAU, 20).slice(0, 20))
	s.ellipse(Vector2.ZERO, Vector2(62, 17) * size, Pen.INK, NEAT)
	s.path(Pen.arc(Vector2(0, -1) * size, Vector2(42, 9) * size, 0.3, 2.7), Pen.tone(0.55), {"neat": true, "w": 0.6})
	return s


## A steak. `cuts` pieces have been cut from its right end.
static func steak(cuts := 0, size := 1.0) -> Sketch:
	var s := Sketch.new(74)
	var right := (40.0 - cuts * 17.0) * size
	var pts := Pen.curve([Vector2(-40, 0) * size, Vector2(-26, -17) * size, Vector2(right * 0.4 - 4, -19 * size), Vector2(right, -9 * size), Vector2(right, 5 * size), Vector2(-10, 9) * size, Vector2(-40, 0) * size])
	s.fill(pts.slice(0, pts.size() - 1))
	s.path(pts, Pen.INK, {"neat": true, "rough": 0.5})
	if cuts < 3:
		s.path(Pen.curve([Vector2(-26, -5) * size, Vector2(-14, -10) * size, Vector2(minf(4 * size, right - 8), -5 * size)]), Pen.INK, {"neat": true, "w": 0.6, "rough": 0.3})
	return s


static func bread(size := 1.0) -> Sketch:
	var s := Sketch.new(75)
	var pts := Pen.curve([Vector2(-38, 4) * size, Vector2(-40, -16) * size, Vector2(-20, -30) * size, Vector2(16, -31) * size, Vector2(38, -16) * size, Vector2(37, 4) * size])
	s.fill(pts)
	s.path(pts, Pen.INK, NEAT)
	s.line(Vector2(-38, 5) * size, Vector2(38, 5) * size, Pen.INK, NEAT)
	for i in 3:
		s.line(Vector2(-18 + i * 16, -14) * size, Vector2(-10 + i * 16, -26) * size, Pen.INK, {"neat": true, "w": 0.7})
	return s


static func fork(size := 1.0) -> Sketch:
	var s := Sketch.new(76)
	s.line(Vector2(0, 0), Vector2(0, 74) * size, Pen.INK, NEAT)
	s.path(PackedVector2Array([Vector2(-11, -34) * size, Vector2(-10, -6) * size, Vector2(0, 2) * size, Vector2(10, -6) * size, Vector2(11, -34) * size]), Pen.INK, {"neat": true, "w": 0.7, "rough": 0.4})
	s.line(Vector2(0, 0), Vector2(0, -33) * size, Pen.INK, {"neat": true, "w": 0.7, "rough": 0.4})
	return s


static func knife(size := 1.0) -> Sketch:
	var s := Sketch.new(89)
	s.line(Vector2(0, 6) * size, Vector2(0, 70) * size, Pen.INK, {"neat": true, "w": 1.0, "rough": 0.2})
	var blade := Pen.curve([Vector2(-4, 4) * size, Vector2(-4, -30) * size, Vector2(1, -40) * size, Vector2(5, -26) * size, Vector2(4, 4) * size])
	s.fill(blade)
	s.path(blade, Pen.INK, {"neat": true, "w": 0.6, "rough": 0.2})
	return s


## A pencil lying along +x, centred: a painted body with one bright edge, bare
## wood at the end, a dark point, and a rubber in a metal ring. The only ochre
## thing he ever carries. broken 1: the half with the point. 2: the other half.
static func pencil(length := 96.0, broken := 0) -> Sketch:
	var s := Sketch.new(77)
	var x0 := -length / 2.0
	var x1 := length / 2.0
	var r := clampf(length * 0.062, 3.6, 8.5)
	var fine := {"neat": true, "rough": 0.12, "w": clampf(r / 9.0, 0.4, 0.8)}
	var hair := {"neat": true, "rough": 0.08, "w": clampf(r / 13.0, 0.3, 0.55)}
	var cone := r * 3.3
	var body0 := x0 + (r * 3.0 if broken != 1 else 0.0)
	var body1 := x1 - (cone if broken != 2 else 0.0)
	var left := [Vector2(body0, -r), Vector2(body0, r)]
	var right := [Vector2(body1, r), Vector2(body1, -r)]
	if broken == 1:
		left = [Vector2(body0 + r * 0.6, -r), Vector2(body0 + r * 1.5, -r * 0.3), Vector2(body0 - r * 0.6, r * 0.25), Vector2(body0 + r * 0.8, r)]
	elif broken == 2:
		right = [Vector2(body1 - r * 0.7, r), Vector2(body1 + r * 0.6, r * 0.3), Vector2(body1 - r * 1.3, -r * 0.2), Vector2(body1 + r * 0.4, -r)]
	var body := PackedVector2Array(left + right)
	s.fill(body, Pen.OCHRE.darkened(0.30))
	s.fill(PackedVector2Array([Vector2(body0 + r * 0.6, -r * 0.95), Vector2(body1 - r * 0.6, -r * 0.95), Vector2(body1 - r * 0.6, -r * 0.2), Vector2(body0 + r * 0.6, -r * 0.2)]), Pen.OCHRE)
	body.append(body[0])
	s.path(body, Pen.OCHRE.lightened(0.18), fine)
	if broken != 2:
		# Bare wood, and the point.
		s.fill(PackedVector2Array([Vector2(body1, -r), Vector2(x1, 0), Vector2(body1, r)]), Pen.INK.darkened(0.12))
		s.fill(PackedVector2Array([Vector2(x1 - cone * 0.42, -r * 0.42), Vector2(x1, 0), Vector2(x1 - cone * 0.42, r * 0.42)]), Color("#0e0e10"))
		s.path(PackedVector2Array([Vector2(body1, -r), Vector2(x1, 0), Vector2(body1, r)]), Pen.INK, hair)
	if broken != 1:
		var ring := x0 + r * 1.6
		s.fill_box(Rect2(x0, -r * 0.9, r * 1.6, r * 1.8), Pen.tone(0.45))
		s.fill_box(Rect2(ring, -r, r * 1.4, r * 2.0), Pen.tone(0.8))
		s.path(Pen.curve([Vector2(ring, -r), Vector2(x0 - r * 0.2, -r * 0.7), Vector2(x0 - r * 0.2, r * 0.7), Vector2(ring, r)]), Pen.INK, hair)
		s.line(Vector2(ring + r * 0.7, -r), Vector2(ring + r * 0.7, r), Pen.PAPER, hair)
	return s


## A jar of pencils, points up, no two the same length: worn down by drawing.
static func pencil_cup(count := 5, dusty := false) -> Node2D:
	var n := Node2D.new()
	var glass := Sketch.new(78)
	var lean := [-0.30, 0.13, -0.08, 0.34, 0.02]
	var long := [66.0, 92.0, 54.0, 74.0, 82.0]
	for i in count:
		var p := pencil(long[i])
		p.scale = Vector2(1.0, 1.25)
		var a: float = -PI / 2 + lean[i]
		p.rotation = a
		p.position = Vector2(-13.0 + i * 26.0 / maxf(1.0, count - 1), -8) + Vector2.from_angle(a) * long[i] * 0.5
		if dusty:
			p.modulate = Color(0.66, 0.66, 0.68)
		n.add_child(p)
	n.add_child(glass)
	# Glass: only an edge, a rim, and the light on it. The pencils show through.
	glass.fill_box(Rect2(-22, -40, 44, 40), Color(Pen.PAPER, 0.45))
	glass.path(PackedVector2Array([Vector2(-23, -42), Vector2(-21, -2), Vector2(21, -2), Vector2(23, -42)]), Pen.INK, {"neat": true, "w": 0.75, "rough": 0.4})
	glass.path(Pen.arc(Vector2(0, -42), Vector2(23, 5), 0, TAU + 0.1), Pen.INK, {"neat": true, "w": 0.55, "rough": 0.2})
	glass.line(Vector2(-15, -32), Vector2(-14, -12), Pen.tone(0.7), {"neat": true, "w": 0.5, "rough": 0.2})
	if dusty:
		for i in 16:
			var p := Vector2(Pen.rnd(i, 8) * 34, -47 + absf(Pen.rnd(i, 9)) * 48)
			glass.line(p, p + Vector2(5, -1), Pen.tone(0.5), {"neat": true, "w": 0.5, "rough": 0.0})
		glass.path(Pen.arc(Vector2(0, 2), Vector2(40, 8), 0.1, PI - 0.1), Pen.tone(0.4), {"neat": true, "w": 0.5})
	return n


static func hot_cup(size := 1.0) -> Sketch:
	var s := Sketch.new(79)
	s.fill_box(Rect2(Vector2(-30, -52) * size, Vector2(60, 52) * size))
	s.sides([Vector2(-30, -52) * size, Vector2(-25, 0) * size, Vector2(25, 0) * size, Vector2(30, -52) * size], Pen.INK, {"rough": 0.7})
	s.path(Pen.arc(Vector2(33, -28) * size, Vector2(15, 14) * size, -PI / 2, PI / 2), Pen.INK, NEAT)
	return s


## A bare, branching tree. Origin: foot of the trunk.
static func tree(height: float, s_id: int, strength := 0.7) -> Sketch:
	var s := Sketch.new(100 + s_id)
	_branch(s, Vector2.ZERO, height * 0.36, -PI / 2 + 0.06 * Pen.rnd(1, s_id), 5, s_id, Pen.tone(strength))
	return s


static func _branch(s: Sketch, from: Vector2, length: float, angle: float, depth: int, id: int, col: Color) -> void:
	if depth <= 0 or length < 9.0:
		return
	var to := from + Vector2.from_angle(angle) * length
	s.path(PackedVector2Array([from, (from + to) / 2 + Vector2(3 * Pen.rnd(id, 11), 0), to]), col, {"neat": true, "w": 0.24 * depth, "rough": 0.7})
	_branch(s, to, length * (0.70 + 0.08 * Pen.rnd(id, 12)), angle - 0.40 - 0.18 * Pen.rnd(id, 13), depth - 1, id * 2 + 1, col)
	_branch(s, to, length * (0.68 + 0.08 * Pen.rnd(id, 14)), angle + 0.40 + 0.18 * Pen.rnd(id, 15), depth - 1, id * 2 + 2, col)


## A wire fence from x0 to x1, standing on y. `gaps` are [from, to] pairs.
static func fence(x0: float, x1: float, y: float, h: float, gaps: Array = [], strength := 0.7) -> Sketch:
	var s := Sketch.new(83)
	var col := Pen.tone(strength)
	var x := x0
	var i := 0
	while x < x1:
		var next := minf(x + 92.0, x1)
		var open := false
		for g: Vector2 in gaps:
			open = open or (x + 46.0 > g.x and x + 46.0 < g.y)
		if not open:
			for k in 3:
				s.line(Vector2(x, y - h * (0.28 + k * 0.3)), Vector2(next, y - h * (0.28 + k * 0.3) + 3 * Pen.rnd(i, 21 + k)), col, {"w": 0.45})
		s.line(Vector2(x, y), Vector2(x + 3 * Pen.rnd(i, 20), y - h), col, {"w": 0.85})
		x = next
		i += 1
	for g: Vector2 in gaps:
		# Cut wires curl back from the break.
		for side: float in [g.x, g.y]:
			var d := 1.0 if side == g.x else -1.0
			for k in 3:
				var wy := y - h * (0.28 + k * 0.3)
				s.path(Pen.curve([Vector2(side - d * 30, wy), Vector2(side + d * 4, wy + 5), Vector2(side + d * 14, wy - 9 + k * 6)]), col, {"neat": true, "w": 0.45})
	return s


## The dosage machine that stands beside every person. Origin: foot, centre.
static func dosage_machine(size := 1.0) -> Sketch:
	var s := Sketch.new(84)
	var r := Rect2(Vector2(-46, -128) * size, Vector2(92, 128) * size)
	s.fill_box(r)
	s.box(r)
	s.ellipse(Vector2(-16, -92) * size, Vector2(12, 12) * size, Pen.INK, {"neat": true, "w": 0.8})
	s.ellipse(Vector2(20, -84) * size, Vector2(8, 10) * size, Pen.INK, {"neat": true, "w": 0.8})
	s.line(Vector2(0, -58) * size, Vector2(2, -18) * size, Pen.tone(0.7), {"neat": true, "w": 0.7})
	return s


## A tag on a wrist, big enough to read.
static func tag(text: String, size := 1.0) -> Node2D:
	var n := Node2D.new()
	var s := Sketch.new(85)
	n.add_child(s)
	var r := Rect2(Vector2(-92, -36) * size, Vector2(184, 72) * size)
	s.fill_box(r, Color("#232327"))
	s.box(r)
	s.ellipse(Vector2(-74, 0) * size, Vector2(6, 6) * size, Pen.INK, {"neat": true, "w": 0.6})
	var l := Label.new()
	l.text = text
	l.add_theme_font_override("font", UiStyle.mono())
	l.add_theme_font_size_override("font_size", int(46 * size))
	l.add_theme_color_override("font_color", Pen.INK)
	l.position = Vector2(-54, -28) * size
	n.add_child(l)
	return n


## A strip of slanting light or paper: the feed tray, with food for one.
static func feed(half := false) -> Sketch:
	var s := Sketch.new(86)
	var w := 34.0 if half else 62.0
	var pts := Pen.curve([Vector2(-w, 0), Vector2(-w * 0.7, -20), Vector2(0, -28), Vector2(w * 0.8, -18), Vector2(w, 0)])
	s.fill(pts)
	s.path(pts, Pen.INK, NEAT)
	s.line(Vector2(-w - 4, 1), Vector2(w + 4, 0), Pen.INK, NEAT)
	return s


## The inspector's board, with a clip and a few lines. Origin: where it is held.
static func clipboard(size := 1.0) -> Sketch:
	var s := Sketch.new(88)
	var board := Rect2(Vector2(-34, -78) * size, Vector2(68, 88) * size)
	s.fill_box(board)
	s.box(board, Pen.INK, {"w": 0.8, "rough": 0.5})
	s.fill_box(Rect2(Vector2(-12, -86) * size, Vector2(24, 13) * size), Pen.INK)
	for i in 3:
		s.line(Vector2(-22, -58 + i * 17) * size, Vector2(22, -57 + i * 17) * size, Pen.tone(0.7), {"neat": true, "w": 0.55})
	return s


## The inspector: a tall coat, a peaked cap, a board held against the chest.
static func inspector(size := 1.0) -> Puppet:
	var p := Puppet.new("inspector", size)
	p.legs = true
	p.rate = 1.1
	p.hold(Puppet.RIGHT, clipboard(size * 0.95), Vector2(-14, -4), -0.06)
	p.set_arm(Puppet.RIGHT, Vector2(22, -196))
	return p
