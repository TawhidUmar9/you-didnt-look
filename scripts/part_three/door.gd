extends StoryScene
## Scene 3.13, night 14: the knock from the end of part one, from the other side.
## The player is now Ginny.

const HOUSE_X := 3100.0
const LOOK_UP_X := 1650.0
const GROUND := 612.0

var ginny: Puppet
var walker: Walker
var far := Node2D.new()       # slower trees behind
var moon: Moon
var _tilt := 0.0
var _running := true


func build() -> void:
	GameState.cover = 0.0
	# The moon is above the picture until she looks up. It moves along with her.
	moon = Moon.new(58, 1.0)
	add_child(moon)
	move_child(moon, 0)
	add_child(far)
	move_child(far, 1)
	for i in 16:
		var t := Props.tree(230 + 60 * Pen.rnd(i, 71), i + 50, 0.26)
		t.position = Vector2(i * 150 + 40 * Pen.rnd(i, 72), GROUND - 20)
		far.add_child(t)
	for i in 16:
		var t := Props.tree(370 + 70 * Pen.rnd(i, 73), i + 70, 0.62)
		t.position = Vector2(180 + i * 176 + 60 * Pen.rnd(i, 74), GROUND + 6)
		world.add_child(t)
	var house := OutsideSet.build_house(true)
	house.position = Vector2(HOUSE_X - 330, GROUND - 610)
	world.add_child(house)
	var s := Sketch.new(911)
	world.add_child(s)
	for i in 11:
		s.line(Vector2(-100 + i * 330, GROUND + 4), Vector2(240 + i * 330, GROUND + 4 + 4 * Pen.rnd(i, 1)))
	s.hatch(Rect2(-100, GROUND + 14, 3700, 90), Pen.tone(0.2), 58.0, -0.8, {"w": 0.6})
	ginny = Puppet.new("ginny", 0.62)
	ginny.rate = 5.0
	put(ginny, Vector2(260, GROUND + 14))
	ginny.legs = true
	ginny.running = true
	# Half a pencil in one fist, the drawing in the other.
	ginny.hold(Puppet.RIGHT, Props.pencil(44, 1), Vector2(6, 0), -0.7)
	var page := Page.new(["house", "door", "lit"])
	page.scale = Vector2(0.12, 0.12)
	ginny.hold(Puppet.LEFT, page, Vector2(0, 22), 0.1)
	walker = Walker.new(ginny, 240, HOUSE_X - 40, 300)
	walker.stride = 58
	walker.step_db = -11.0
	add_child(walker)
	_follow()


func _process(_delta: float) -> void:
	if _running:
		_follow()


func _follow() -> void:
	var x := clampf(ginny.position.x - 420.0, 0.0, HOUSE_X - 700.0)
	world.position = Vector2(-x, _tilt)
	far.position = Vector2(-x * 0.55, _tilt * 0.9)
	moon.position = Vector2(850, -150 + _tilt * 1.05)


func run() -> void:
	Sound.loop("wind", -12.0)
	Sound.loop("siren_far", -17.0, 1.0)     # behind her, and farther with every step
	walker.enabled = true
	want = {"type": "walk", "x": HOUSE_X - 60, "at": ginny.position.x}
	main.set_prompt("→   run")
	await wait(1.6)
	main.mutter("▒▒▒▒.")
	await _run_past(LOOK_UP_X)
	Sound.loop("siren_far", -50.0, 9.0)
	# She looks up once.
	ginny.look(Vector2(8, -8), 0.07, 0.4)
	tween_to(self, "_tilt", 270.0, 1.6)
	await _run_past(LOOK_UP_X + 420.0)
	main.mutter("That.")
	await _run_past(LOOK_UP_X + 900.0)
	ginny.look(Vector2.ZERO, 0.0, 0.4)
	tween_to(self, "_tilt", 0.0, 1.6)
	await walk_to(walker, HOUSE_X - 50, "→   run", 14.0)
	walker.enabled = false
	await wait(0.5)
	await main.fade_out(0.6)
	await _at_the_door()
	main.next()


func _run_past(x: float) -> void:
	while ginny.position.x < x:
		want = {"type": "walk", "x": HOUSE_X - 60, "at": ginny.position.x}
		await get_tree().process_frame


func _at_the_door() -> void:
	_running = false
	world.hide()
	far.hide()
	moon.hide()
	Sound.loop("wind", -18.0)
	var stage := Node2D.new()
	add_child(stage)
	var v := DoorView.new(true)
	stage.add_child(v)
	await main.fade_in(0.7)
	await wait(1.6)
	await _compare()
	# Two knocks: the ones from the end of part one. A rushed pair is only noise,
	# and nobody inside puts down a fork.
	for i in PATIENCE:
		if await two_slow_taps("knock", v.knock):
			break
		await wait(3.0)
	await wait(1.7)
	Sound.play("fork_down", -10.0)
	await wait(1.1)
	for i in 4:
		Sound.play("step", -13.0 + i, 0.9)
		await wait(0.52)
	Sound.play("door_open", -4.0)
	v.open_door()
	appear(v.warm, 0.5)
	await wait(1.6)
	# He looks at the half pencil in her hand.
	v.lower_hand()
	v.him.look(Vector2(-22, 10), -0.08, 0.7)
	await wait(0.9)
	var tw := create_tween().set_parallel().set_trans(Tween.TRANS_SINE)
	tw.tween_property(stage, "scale", Vector2(1.7, 1.7), 1.6)
	tw.tween_property(stage, "position", Vector2(640, 360) - Vector2(540, 470) * 1.7, 1.6)
	await tw.finished
	await wait(2.4)
	tw = create_tween().set_parallel().set_trans(Tween.TRANS_SINE)
	tw.tween_property(stage, "scale", Vector2.ONE, 1.4)
	tw.tween_property(stage, "position", Vector2.ZERO, 1.4)
	await tw.finished
	await main.speak("...That.", Vector2(400, 226), {"hold": 2.6})
	v.point_up()
	await wait(1.6)
	v.him.look(Vector2(-6, -14), 0.05, 1.2)
	await wait(1.2)
	# The screen tilts up with him: the sky, for the first time from his side.
	Sound.stop("wind", 4.0)
	await tween_to(stage, "position:y", 760.0, 5.0).finished
	await wait(6.5)
	await main.fade_out(2.2)


## The drawn door, the real door.
func _compare() -> void:
	var v := CloseViews.View.new()
	var s := Sketch.new(912)
	v.add_child(s)
	s.sides([Vector2(800, 640), Vector2(804, 120), Vector2(1010, 116), Vector2(1014, 640)], Pen.INK, {}, false)
	s.line(Vector2(620, 640), Vector2(1300, 644))
	var crest := Props.crest(0.62)
	crest.position = Vector2(1140, 300)
	v.add_child(crest)
	var page := Page.new(["window", "curve", "house", "door", "plate", "lit", "fence"])
	page.rotation = -0.05
	v.put(page, Vector2(400, 760))
	var fist := Hand.new(Hand.Kind.ROUND, Vector2(-0.5, 1), 420, 1.1, 7)
	fist.closed = true
	v.put(fist, Vector2(250, 1000))
	add_child(v)
	appear(v, 0.5)
	tween_to(fist, "position", Vector2(250, 570), 1.1)
	await tween_to(page, "position", Vector2(400, 330), 1.1).finished
	await wait(3.0)
	vanish(v, 0.5)
	await wait(0.6)
	v.queue_free()
