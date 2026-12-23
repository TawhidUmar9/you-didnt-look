extends CellScene
## Scene 3.11, night 14: out through the panel, along the passage, up the ladder.
## No guards and no timing. The third page sits in the corner as a map.

const LADDER_X := 1720.0
const HATCH_Y := 150.0
const TUNNEL_FLOOR := 600.0
const CLIMB_SPEED := 105.0

var ginny: Puppet
var map: Page
var _leading := false


func build() -> void:
	setup(true, false, 1.0)
	cell.pencil_marks.show()
	cell.pencil_marks.finish()
	cell.pages.show()


func run() -> void:
	await wait(0.6)
	await lights_out()
	cover_up(1.0)
	await wait(2.4)
	await go_and_press(walker, GAP_X, "reach")
	var gap := CloseViews.GapView.new()
	gap.open_drip()
	await open(gap)
	await his_hand_in(gap)
	await call_out(gap.his)
	await wait(1.3)
	await two_taps(gap.hers)
	await wait(1.8)
	await close(gap)
	await _tubes_out()
	await _she_comes()
	await go_and_press(walker, 790.0, "open the panel")
	Sound.play("panel", -4.0)
	tween_to(cell.panel_cover, "rotation", 0.10, 0.9)
	await tween_to(cell.panel_cover, "position", Vector2(-104, -46), 1.0).finished
	await wait(0.5)
	await main.fade_out(0.8)
	await _passage()
	main.next()


func _tubes_out() -> void:
	var tube := Sketch.new(871)
	tube.path(Pen.curve([Vector2.ZERO, Vector2(-30, 60), Vector2(-90, 40), Vector2(-96, -60)]), Pen.tone(0.7), {"neat": true, "w": 0.6})
	put(tube, brandon.position + Vector2(-80, -88), cell)
	cell.tube_on = false
	Sound.play("tap_finger", -8.0, 1.3)
	await tween_to(tube, "position", CellSet.DOSING + Vector2(60, -6), 0.7).finished
	Sound.play("drip", -12.0, 0.7)
	await wait(0.6)
	# She watches, and does the same.
	var g := CloseViews.GinnyView.new()
	g.covered.hide()
	g.ginny.show()
	var hers := Sketch.new(872)
	hers.path(Pen.curve([Vector2.ZERO, Vector2(-60, 30), Vector2(-130, -30), Vector2(-180, -10)]), Pen.tone(0.75), {"neat": true, "w": 0.6})
	g.put(hers, Vector2(530, 380))
	await open(g)
	await wait(1.4)
	Sound.play("tap_finger", -8.0, 1.3)
	await tween_to(hers, "position", Vector2(470, 520), 0.7).finished
	await wait(1.4)
	await close(g)


## She climbs over her low wall, and into his cell.
func _she_comes() -> void:
	ginny = Puppet.new("ginny", 0.92)
	ginny.rate = 2.6
	ginny.legs = true
	ginny.climbing = true
	put(ginny, Vector2(500, 980), cell)
	Sound.play("step", -12.0)
	await tween_to(ginny, "position", Vector2(540, 700), 1.5).finished
	Sound.play("step", -10.0)
	await tween_to(ginny, "position", Vector2(560, CellSet.FLOOR_Y), 0.8).finished
	ginny.climbing = false
	await wait(0.8)
	_leading = true


func _process(delta: float) -> void:
	super(delta)
	if _leading and ginny:
		# She keeps a step behind him.
		var gap := walker.body.position.x - ginny.position.x
		var want_x := walker.body.position.x - signf(gap) * 105.0
		var move := clampf(want_x - ginny.position.x, -walker.speed * delta, walker.speed * delta) if absf(gap) > 105.0 else 0.0
		ginny.position.x += move
		ginny.walking = absf(move) > 0.05


func _passage() -> void:
	_leading = false
	walker.set_process(false)
	cell.queue_free()
	Sound.stop("crowd", 1.0)
	Sound.loop("hum", -24.0, 1.0)
	Sound.loop("wind", -24.0, 2.0)
	GameState.cover = 0.0
	var set_ := _build_passage()
	world.add_child(set_)
	ginny = Puppet.new("ginny", 0.62)
	ginny.rate = 2.6
	ginny.legs = true
	put(ginny, Vector2(60, TUNNEL_FLOOR), set_)
	brandon = Puppet.new("brandon_eyes", 0.62)
	brandon.legs = true
	put(brandon, Vector2(180, TUNNEL_FLOOR), set_)
	walker.body = brandon
	walker.min_x = 120
	walker.max_x = LADDER_X
	walker.speed = 190
	walker.set_process(true)
	map = Page.new(["map"])
	map.scale = Vector2(0.3, 0.3)
	map.position = Vector2(1170, 108)
	add_child(map)
	_leading = true
	var follow := func():
		world.position.x = -clampf(brandon.position.x - 460.0, 0.0, 820.0)
	get_tree().process_frame.connect(follow)
	tree_exiting.connect(func(): get_tree().process_frame.disconnect(follow))
	await main.fade_in(0.9)
	await walk_to(walker, LADDER_X, "←  →   walk", 10.0)
	walker.enabled = false
	brandon.position.x = LADDER_X
	await _climb()
	await press("open the hatch")
	Sound.play("panel", -5.0)
	# The hatch had an alarm on it. Right overhead at first; then the lid is
	# open, the wind takes some of it, and it follows them out onto the roof.
	Sound.loop("siren", -5.0, 0.15)
	Sound.loop("siren_far", -30.0, 0.1)
	brandon.look(Vector2(8, -10), 0.08, 0.15)
	ginny.look(Vector2(-6, -8), -0.08, 0.15)
	var light := Polygon2D.new()
	light.polygon = PackedVector2Array([Vector2(LADDER_X - 56, 40), Vector2(LADDER_X + 56, 40), Vector2(LADDER_X + 150, TUNNEL_FLOOR), Vector2(LADDER_X - 150, TUNNEL_FLOOR)])
	light.vertex_colors = PackedColorArray([Color(Pen.MOON, 0.5), Color(Pen.MOON, 0.5), Color(Pen.MOON, 0.03), Color(Pen.MOON, 0.03)])
	set_.add_child(light)
	appear(light, 1.2)
	await wait(3.6)
	Sound.loop("siren_far", -9.0, 2.0)
	Sound.stop("siren", 4.5)
	await wait(1.4)
	await main.fade_out(1.2)
	Sound.carried.append("siren_far")


func _climb() -> void:
	brandon.climbing = true
	main.set_prompt("↑   climb")
	want = {"type": "climb"}
	var since := 0.0
	while brandon.position.y > HATCH_Y + 260.0:
		await get_tree().process_frame
		if get_tree().paused:
			continue
		var dir := Input.get_axis("move_up", "move_down")
		var move := dir * CLIMB_SPEED * get_process_delta_time()
		brandon.position.y = minf(brandon.position.y + move, TUNNEL_FLOOR)
		since += absf(move)
		if since > 34.0:
			since = 0.0
			Sound.play("click", -14.0, 0.7)
		ginny.position.y = clampf(brandon.position.y + 210.0, 0.0, TUNNEL_FLOOR)
		if ginny.position.y < TUNNEL_FLOOR:
			_leading = false
			ginny.climbing = true
			ginny.position.x = move_toward(ginny.position.x, LADDER_X, 200.0 * get_process_delta_time())
	want = {}
	main.set_prompt("")


func _build_passage() -> Node2D:
	var n := Node2D.new()
	var s := Sketch.new(873)
	n.add_child(s)
	for i in 6:
		s.line(Vector2(-40 + i * 330, TUNNEL_FLOOR + 6), Vector2(300 + i * 330, TUNNEL_FLOOR + 6 + 4 * Pen.rnd(i, 2)))
	for i in 5:
		s.line(Vector2(-40 + i * 330, 372), Vector2(302 + i * 330, 370 + 4 * Pen.rnd(i, 3)), Pen.tone(0.8))
	s.hatch(Rect2(-40, 60, 1640, 304), Pen.tone(0.16), 58.0, 0.4, {"w": 0.6})
	s.hatch(Rect2(-40, TUNNEL_FLOOR + 18, 2200, 110), Pen.tone(0.18), 58.0, -0.6, {"w": 0.6})
	for x: float in [340.0, 760.0, 1180.0]:
		s.line(Vector2(x, 374), Vector2(x + 3, TUNNEL_FLOOR), Pen.tone(0.35), {"w": 0.8})
	# Pipes along the back.
	for y: float in [420.0, 446.0]:
		s.line(Vector2(-40, y), Vector2(1590, y + 4), Pen.tone(0.4), {"w": 0.7})
	# The shaft and the ladder.
	s.line(Vector2(1602, 368), Vector2(1600, 40), Pen.tone(0.8))
	s.line(Vector2(1860, 40), Vector2(1862, TUNNEL_FLOOR), Pen.tone(0.8))
	for x: float in [-38.0, 38.0]:
		s.line(Vector2(LADDER_X + x, 70), Vector2(LADDER_X + x + 2, TUNNEL_FLOOR))
	for i in 12:
		s.line(Vector2(LADDER_X - 38, 110 + i * 42), Vector2(LADDER_X + 38, 108 + i * 42), Pen.INK, {"w": 0.8})
	s.box(Rect2(LADDER_X - 62, 22, 124, 40))
	s.ellipse(Vector2(LADDER_X, 56), Vector2(12, 7), Pen.INK, {"neat": true, "w": 0.7})
	return n
