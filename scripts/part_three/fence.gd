extends StoryScene
## Scene 3.12, night 14: he gives her the way out and stays behind.

const ROOF_Y := 250.0
const STRIP_Y := 610.0
const LADDER_X := 900.0
const GAP_X := 2560.0
const WIDTH := 3150.0
const LAMPS := 9
const REACH := 100.0         # as far apart as two people holding hands can be
const TETHER := 170.0        # he will not run farther than this from her
const HOUSE_PAGE := ["window", "curve", "house", "door", "plate", "lit", "fence"]

var brandon: Puppet
var ginny: Puppet
var walker: Walker
var overlay := Node2D.new()
var _holding := false        # her hand is in his: the player is holding Interact
var _joined := false
var _lamps: Array[Node2D] = []


func build() -> void:
	fades_in = false             # the roof ended on a cut
	GameState.cover = 0.0
	_build_place()
	ginny = Puppet.new("ginny", 0.6)
	ginny.rate = 4.0
	put(ginny, Vector2(150, ROOF_Y))
	brandon = Puppet.new("brandon_eyes", 0.6)
	brandon.rate = 4.0
	put(brandon, Vector2(240, ROOF_Y))
	for p: Puppet in [ginny, brandon]:
		p.legs = true
		p.running = true
	_build_fence()
	walker = Walker.new(brandon, 180, LADDER_X, 330)
	walker.stride = 60
	walker.step_db = -10.0
	add_child(walker)
	add_child(overlay)
	_follow()


func _build_place() -> void:
	var s := Sketch.new(891)
	world.add_child(s)
	s.hatch(Rect2(-60, ROOF_Y + 14, 2340, STRIP_Y - ROOF_Y - 20), Pen.tone(0.14), 60.0, 0.4, {"w": 0.6})
	for i in 7:
		s.line(Vector2(-80 + i * 340, ROOF_Y), Vector2(270 + i * 340, ROOF_Y + 3 * Pen.rnd(i, 1)))
	s.line(Vector2(2290, ROOF_Y), Vector2(2292, STRIP_Y))
	for i in 10:
		s.line(Vector2(-80 + i * 340, STRIP_Y + 4), Vector2(270 + i * 340, STRIP_Y + 4 + 4 * Pen.rnd(i, 2)))
	# The outside ladder.
	for x: float in [-30.0, 30.0]:
		s.line(Vector2(LADDER_X + x, ROOF_Y - 40), Vector2(LADDER_X + x + 2, STRIP_Y))
	for i in 9:
		s.line(Vector2(LADDER_X - 30, ROOF_Y + 14 + i * 40), Vector2(LADDER_X + 30, ROOF_Y + 12 + i * 40), Pen.INK, {"w": 0.8})
	# Lamps along the wall, still dark.
	for i in LAMPS:
		var n := Node2D.new()
		n.position = Vector2(250 + i * 250, ROOF_Y + 42)
		world.add_child(n)
		s.path(Pen.curve([n.position + Vector2(-14, -40), n.position + Vector2(-6, -16), n.position + Vector2(0, -8)]), Pen.tone(0.7), {"neat": true, "w": 0.7})
		var beam := Polygon2D.new()
		beam.polygon = PackedVector2Array([Vector2(-10, 0), Vector2(10, 0), Vector2(130, STRIP_Y - ROOF_Y - 40), Vector2(-130, STRIP_Y - ROOF_Y - 40)])
		beam.vertex_colors = PackedColorArray([Color(1, 1, 1, 0.5), Color(1, 1, 1, 0.5), Color(1, 1, 1, 0.07), Color(1, 1, 1, 0.07)])
		n.add_child(beam)
		n.hide()
		_lamps.append(n)
	# Beyond the fence: trees, and the house with its light on.
	for t: Array in [[2440, 260, 3], [2760, 320, 8], [2900, 250, 12]]:
		var tree := Props.tree(t[1], t[2], 0.5)
		tree.position = Vector2(t[0], STRIP_Y)
		world.add_child(tree)
	var house := OutsideSet.build_house(true)
	house.scale = Vector2(0.55, 0.55)
	house.position = Vector2(2840, STRIP_Y - 610.0 * 0.55)
	world.add_child(house)


func _build_fence() -> void:
	# In front of them: the wire they run along. It ends at the gap behind the house.
	world.add_child(Props.fence(980, WIDTH, STRIP_Y + 44, 112.0, [Vector2(GAP_X - 70, GAP_X + 70)], 0.8))
	var s := Sketch.new(892)
	world.add_child(s)
	s.hatch(Rect2(-60, STRIP_Y + 56, WIDTH + 200, 90), Pen.tone(0.2), 58.0, -0.8, {"w": 0.6})


func _process(delta: float) -> void:
	_follow()
	_join_hands()
	if _holding:
		# She runs a little faster than he does, so that she can catch up.
		var gap := brandon.position.x - ginny.position.x
		var far := walker.speed * 1.35 * delta
		var move := clampf(gap - signf(gap) * 84.0, -far, far) if absf(gap) > 84.0 else 0.0
		ginny.position.x += move


## His arm back, her arm forward, and two hands in the middle.
func _join_hands() -> void:
	var gap := brandon.position.x - ginny.position.x
	var joined := _holding and absf(gap) < REACH + 12.0 and absf(gap) > 20.0
	if joined:
		var middle := (brandon.position + ginny.position) / 2 + Vector2(0, -58)
		brandon.set_arm(Puppet.LEFT if gap > 0.0 else Puppet.RIGHT, brandon.units(middle))
		ginny.set_arm(Puppet.RIGHT if gap > 0.0 else Puppet.LEFT, ginny.units(middle))
	elif _joined:
		for i in 2:
			brandon.arm_rest(i, 0.25)
			ginny.arm_rest(i, 0.25)
	_joined = joined


## Run to `x`. She comes only while he has her by the hand, and he will not leave
## without her.
func _run_to(x: float) -> void:
	walker.enabled = true
	while brandon.position.x < x - 8.0 or brandon.position.x - ginny.position.x > REACH:
		_holding = holding()
		walker.max_x = x if _holding else clampf(ginny.position.x + TETHER, brandon.position.x, x)
		main.set_prompt("E     hold her hand          →   run")
		main.show_hold(1.0 if _holding else 0.0, [_holding])
		want = {"type": "hold_walk", "x": x, "at": brandon.position.x}
		await get_tree().process_frame
	want = {}
	main.set_prompt("")
	walker.enabled = false
	brandon.position.x = x


func _follow() -> void:
	world.position.x = -clampf(brandon.position.x - 480.0, 0.0, WIDTH - 1280.0)


func run() -> void:
	Sound.loop("wind", -18.0)
	Sound.loop("siren_far", -5.0, 0.4)
	Sound.loop("hum", -24.0)
	main.cut_in()
	_light_the_wall()
	await wait(1.2)
	# It drops back a little, so that the running can be heard. It does not stop
	# until the light has him.
	Sound.loop("siren_far", -11.0, 5.0)
	Sound.loop("hum", -14.0, 22.0)
	await _run_to(LADDER_X)
	await _down_the_ladder()
	walker.min_x = LADDER_X - 40
	await _run_to(GAP_X)
	_holding = false
	await tween_to(ginny, "position:x", GAP_X + 84.0, 0.5).finished
	await _the_way_out()
	await _let_go()
	await _back_to_the_lights()
	await _his_plate()
	main.next()


func _light_the_wall() -> void:
	for l in _lamps:
		Sound.play("lamp", -4.0)
		l.show()
		l.modulate.a = 0.0
		tween_to(l, "modulate:a", 1.0, 0.12)
		await wait(1.3)


func _down_the_ladder() -> void:
	_holding = false             # it takes both hands
	brandon.climbing = true
	main.set_prompt("↓   climb down")
	want = {"type": "climb_down"}
	var since := 0.0
	while brandon.position.y < STRIP_Y:
		await get_tree().process_frame
		if get_tree().paused:
			continue
		var move := Input.get_axis("move_up", "move_down") * 230.0 * get_process_delta_time()
		brandon.position.y = clampf(brandon.position.y + move, ROOF_Y, STRIP_Y)
		since += absf(move)
		if since > 40.0:
			since = 0.0
			Sound.play("click", -10.0, 0.7)
		if brandon.position.y > ROOF_Y + 150.0:
			ginny.climbing = true
			ginny.position.x = move_toward(ginny.position.x, LADDER_X, 400.0 * get_process_delta_time())
			ginny.position.y = maxf(ROOF_Y, brandon.position.y - 170.0)
	want = {}
	main.set_prompt("")
	brandon.climbing = false
	await tween_to(ginny, "position:y", STRIP_Y, 0.5).finished
	ginny.climbing = false


## He puts the house drawing in her hand, and taps the drawn door twice.
func _the_way_out() -> void:
	var p := CloseViews.PageView.new(HOUSE_PAGE)
	var holds := Hand.new(Hand.Kind.ROUND, Vector2(-1, 0.4), 520, 1.1, 7)
	holds.closed = true
	p.put(holds, Vector2(410, 420))
	var his := Hand.new(Hand.Kind.ROUND, Vector2(0.7, 1), 620, 1.1, 9)
	p.put(his, Vector2(980, 860))
	overlay.add_child(p)
	appear(p, 0.4)
	await wait(0.7)
	await tween_to(his, "position", Vector2(690, 474), 0.8).finished
	await wait(0.3)
	his.tap(10)
	Sound.tap_here()
	await wait(0.35)
	his.tap(10)
	Sound.tap_here()
	await wait(1.5)
	vanish(p, 0.4)
	await wait(0.4)
	p.queue_free()


func _let_go() -> void:
	# He pushes her through the gap. Neither of them lets go.
	await tween_to(ginny, "position:x", GAP_X + 170.0, 0.6).finished
	var v := CloseViews.View.new()
	# The cut end of the fence between them.
	var wire := Sketch.new(893)
	v.add_child(wire)
	for k in 4:
		wire.line(Vector2(-20, 90 + k * 170), Vector2(430 - 24 * (k % 2), 96 + k * 168), Pen.tone(0.32), {"w": 0.7})
		wire.path(Pen.curve([Vector2(430 - 24 * (k % 2), 96 + k * 168), Vector2(462, 104 + k * 168), Vector2(470, 82 + k * 168)]), Pen.tone(0.32), {"neat": true, "w": 0.7})
	# Her hand lies over his.
	var own := Hand.new(Hand.Kind.ROUND, Vector2(-1, 0.10), 900, 2.0, 9)
	own.tag = true
	v.put(own, OWN)
	var hers := Hand.new(Hand.Kind.ROUND, Vector2(1, -0.30), 900, 1.85, 7)
	hers.tag = true
	v.put(hers, HERS)
	overlay.add_child(v)
	appear(v, 0.4)
	await _until_let_go(own, hers)
	# His hand opens. Hers does not.
	Sound.loop("hum", -20.0, 0.8)
	Sound.loop("siren_far", -19.0, 1.2)
	tween_to(own, "position", OWN + Vector2(-26, 16), 1.0)
	tween_to(hers, "position", HERS + Vector2(-18, 10), 1.3)
	await wait(1.9)
	# Gently, with the other one.
	var other := Hand.new(Hand.Kind.ROUND, Vector2(-0.25, 1), 700, 1.85, 9)
	other.tag = true
	v.put(other, Vector2(560, 1000))
	await tween_to(other, "position", Vector2(700, 470), 1.4).finished
	await wait(0.7)
	await wait(0.3)
	tween_to(other, "position", Vector2(800, 420), 1.8)
	await tween_to(hers, "position", HERS + Vector2(170, -40), 1.8).finished
	await wait(0.7)
	tween_to(own, "position", OWN + Vector2(-420, 60), 1.2)
	tween_to(other, "position", Vector2(560, 1000), 1.0)
	await wait(0.9)
	vanish(v, 0.5)
	await wait(0.5)
	v.queue_free()


const OWN := Vector2(590, 396)
const HERS := Vector2(664, 378)

## The button that has held her hand all the way here. Nothing else goes on until
## the player lets it up.
func _until_let_go(own: Hand, hers: Hand) -> void:
	var held := 0.0
	var squeeze := 0.0
	while held < 0.9 or holding():
		if get_tree().paused:
			pass
		elif holding():
			held += get_process_delta_time()
			want = {"type": "hold"} if held < 0.9 else {"type": "release"}
			# The hint comes late: some hands know already.
			main.set_prompt("let go     E" if held > 3.0 else "")
			if held > 3.0:
				main.show_hold(1.0, [true])
		else:
			held = 0.0
			want = {"type": "hold"}
			main.set_prompt("E     hold her hand")
			main.show_hold(0.0, [false])
		squeeze = lerpf(squeeze, 1.0 if holding() else 0.0, 0.1)
		own.position = OWN + Vector2(7 * squeeze, 0)
		hers.position = HERS + Vector2(-9 * squeeze, randf_range(-0.8, 0.8))
		await get_tree().process_frame
	want = {}
	main.set_prompt("")


## He turns and runs back along the fence, away from the gap, toward the lights.
func _back_to_the_lights() -> void:
	Sound.loop("siren_far", -4.0, 2.2)      # he is running toward it
	brandon.look(Vector2(-14, 0), -0.06, 0.2)
	var steps := create_tween().set_loops()
	steps.tween_callback(Sound.play.bind("step", -9.0))
	steps.tween_interval(0.19)
	var run_back := create_tween()
	run_back.tween_property(brandon, "position:x", GAP_X - 1150.0, 3.6)
	await wait(2.4)
	# A beam of light passes over him.
	var beam := Polygon2D.new()
	beam.polygon = PackedVector2Array([Vector2(-30, -80), Vector2(30, -80), Vector2(330, 760), Vector2(-330, 760)])
	beam.color = Color(1, 1, 1, 0.5)
	beam.position = Vector2(-500, 0)
	add_child(beam)
	Sound.play("beam", -2.0)
	tween_to(beam, "position:x", 520.0, 1.1)
	await wait(1.0)
	steps.kill()
	# No fade. It has him.
	main.cut_to(Color(1, 1, 1))
	Sound.cut()
	beam.queue_free()
	await wait(1.6)


## Cut to his plate, seen from where he sits. No sound. No caption. Nobody.
func _his_plate() -> void:
	set_process(false)
	walker.queue_free()
	world.queue_free()
	var plate := SteakView.new()
	add_child(plate)
	main.cut_in()
	await plate.look_closer(5.5)
	# Somebody cuts. Somebody eats.
	await plate.cut_a_piece()
	await wait(2.6)
	main.cut_to()
	await wait(1.2)
