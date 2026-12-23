extends CellScene
## Scene 3.10, day 12: the scientist does not come. Nobody is protecting them now.

func build() -> void:
	setup(true)
	cell.pencil_marks.show()
	cell.pencil_marks.finish()
	cell.pages.show()


func run() -> void:
	# Lights on. The low wall, and nobody behind it.
	var v := CloseViews.WallView.new()
	v.build_wall()
	# The same rain he is walking home in.
	Sound.loop("rain", -25.0, 2.0)
	await wait(0.8)
	await open(v)
	await wait(3.4)
	# A different shape, with a clipboard. It pushes the lever back up, and walks on.
	var shape := Props.inspector(1.4)
	v.stand(shape, -300)
	Sound.play("step", -12.0, 0.7)
	await tween_to(shape, "position:x", 620.0, 2.4).finished
	await wait(0.9)
	await _lever_up()
	Sound.play("step", -12.0, 0.7)
	await tween_to(shape, "position:x", 1600.0, 2.4).finished
	await wait(0.6)
	await main.say("Mine?")
	var hand := Hand.new(Hand.Kind.ROUND, Vector2(-0.5, 1), 420, 1.3)
	v.put(hand, Vector2(560, 900))
	await tween_to(hand, "position", Vector2(620, CloseViews.WallView.TOP - 8), 0.8).finished
	await tap_floor(2, hand)
	await main.say("Knock.")
	await wait(3.4)   # nobody comes
	await close(v)
	if not await _the_drug_returns():
		await main.fade_out(1.6)
		main.ending("asleep")
		return
	await _break_the_pencil()
	main.next()


func _lever_up() -> void:
	var p := CloseViews.View.new()
	var s := Sketch.new(861)
	p.add_child(s)
	s.box(Rect2(440, 100, 400, 430))
	s.ellipse(Vector2(530, 180), Vector2(27, 29))
	s.ellipse(Vector2(530, 260), Vector2(15, 17), Pen.INK, {"neat": true, "w": 0.8})
	s.box(Rect2(656, 186, 28, 250), Pen.tone(0.8), {"w": 0.8})
	var handle := Sketch.new(862)
	handle.fill_box(Rect2(-46, -19, 92, 38), Color("#2c2c30"))
	handle.box(Rect2(-46, -19, 92, 38))
	p.put(handle, Vector2(670, 404))
	await open(p, 0.4)
	await wait(0.5)
	Sound.play("lever", -3.0)
	await tween_to(handle, "position:y", 226.0, 0.3).finished
	await wait(1.0)
	await close(p, 0.4)


const WORDS := ["That. Mine. Knock. Brandon.", "▒▒▒▒. Mine. Knock. Brandon.", "▒▒▒▒. ▒▒▒▒. ▒▒▒▒▒. Brandon.", "▒▒▒▒. ▒▒▒▒. ▒▒▒▒▒. Bran▒▒▒."]
const EACH_WORD := 8.0        # seconds before the next one goes

var _creep: Tween
var _under := false


## The blur creeps back in, and actions begin to arrive late again. Returns false
## if the player lets it come.
func _the_drug_returns() -> bool:
	_creep = tween_to(GameState, "blur", 0.85, 9.0)
	await wait(4.0)
	_words_go()
	var pricked := await go_and_press(walker, TUBE_X, "prick your own tube", 60.0, func(): return _under)
	if not pricked:
		return false
	_creep.kill()
	main.caption.complete()
	main.caption.skip_hold()
	main.fade_to(0.0, 1.0)
	brandon.breath = Puppet.Breath.OWN
	brandon.hold(Puppet.RIGHT, Props.pencil(56), Vector2(-10, 0), PI + 0.1)
	brandon.look(Vector2(-8, 8), -0.05, 0.4)
	await brandon.arm(Puppet.RIGHT, Vector2(-14, -92), 0.7).finished
	Sound.play("click", -6.0, 1.5)
	await wait(0.4)
	brandon.drop(Puppet.RIGHT)
	brandon.arm_rest(Puppet.RIGHT, 0.6)
	brandon.look(Vector2.ZERO, 0.0, 0.6)
	Sound.play("drip", -10.0, 0.8)
	await tween_to(GameState, "blur", 0.0, 3.5).finished
	await wait(0.8)
	return true


## Everything he has learned, going again, one word at a time. When his name goes
## it is too late. The tube is two steps away all the while. The walker stops
## listening the moment he pricks it, and from then on nothing more goes.
func _words_go() -> void:
	await wait(4.0)
	for i in WORDS.size():
		if not walker.enabled:
			return
		main.mutter(WORDS[i], "", {"hold": EACH_WORD - 3.0})
		if i > 0:
			main.fade_to(0.16 * i, 3.0)
			brandon.look(Vector2(0, 5.0 * i), 0.02 * i, 3.0)
			walker.speed = 135.0 - 22.0 * i
		if i == 2:
			brandon.breath = Puppet.Breath.HERD
		await wait(EACH_WORD)
	_under = walker.enabled


func _break_the_pencil() -> void:
	Sound.stop("rain", 4.0)
	await lights_out()
	cover_up(0.88)
	await wait(1.2)
	var v := CloseViews.View.new()
	var left := Hand.new(Hand.Kind.ROUND, Vector2(-1, 0.6), 620, 1.35)
	var right := Hand.new(Hand.Kind.ROUND, Vector2(1, 0.6), 620, 1.35)
	left.closed = true
	right.closed = true
	var whole := Props.pencil(300)
	v.put(whole, Vector2(640, 330))
	v.put(left, Vector2(540, 340))
	v.put(right, Vector2(760, 340))
	await open(v)
	await _pull(whole, left, right)
	# Two pieces, not the same length.
	Sound.cut()
	Sound.play("pencil_crack", 3.0)
	whole.queue_free()
	var long := Props.pencil(172, 2)
	var short := Props.pencil(118, 1)
	long.position = Vector2(560, 330)
	long.rotation = -0.12
	short.position = Vector2(740, 336)
	short.rotation = 0.22
	v.add_child(long)
	v.add_child(short)
	v.move_child(long, 1)
	v.move_child(short, 1)
	tween_to(left, "position", Vector2(480, 352), 0.12)
	tween_to(right, "position", Vector2(800, 360), 0.12)
	tween_to(long, "position", Vector2(500, 340), 0.12)
	tween_to(short, "position", Vector2(782, 348), 0.12)
	await wait(2.4)
	Sound.loop("crowd", -11.0, 4.0)
	Sound.loop("hum", -26.0, 4.0)
	await _swap()
	overlay.remove_child(v)
	v.queue_free()


## Both hands at once: left and right held together, until it gives. A mouse uses
## its two buttons. A controller uses its two shoulder buttons, or its triggers, or
## both sticks pulled apart.
func _pull(whole: Node2D, left: Hand, right: Hand) -> void:
	const SECONDS := 1.7
	want = {"type": "pull"}
	var strain := 0.0
	var creak := 0.0
	while strain < 1.0:
		var keys := ["LB", "RB"] if Pad.active else ["←", "→"]
		var l := _hand_down("move_left", MOUSE_BUTTON_LEFT, JOY_BUTTON_LEFT_SHOULDER, JOY_AXIS_TRIGGER_LEFT)
		var r := _hand_down("move_right", MOUSE_BUTTON_RIGHT, JOY_BUTTON_RIGHT_SHOULDER, JOY_AXIS_TRIGGER_RIGHT)
		main.set_prompt("%s     %s     break it, both hands" % keys)
		main.show_hold(strain, [l, r], keys)
		await get_tree().process_frame
		if get_tree().paused:
			continue
		var step := get_process_delta_time() / SECONDS
		strain = strain + step if l and r else maxf(strain - step * 2.0, 0.0)
		# One hand alone only moves it.
		var lean := (1.0 if r else 0.0) - (1.0 if l else 0.0)
		var tremble := Vector2(randf_range(-1, 1), randf_range(-1, 1)) * 4.0 * strain
		whole.position = Vector2(640 + lean * 14, 330) + tremble
		whole.rotation = lean * 0.05
		left.position = Vector2(540 + lean * 14 + strain * 12, 340 + strain * 12) + tremble
		right.position = Vector2(760 + lean * 14 - strain * 12, 340 + strain * 12) + tremble
		creak -= get_process_delta_time()
		if l and r and creak <= 0.0:
			creak = 0.3
			Sound.play("scribble", -14.0 + 8.0 * strain, 0.5)
	want = {}
	main.set_prompt("")


func _hand_down(action: String, mouse: MouseButton, shoulder: JoyButton, trigger: JoyAxis) -> bool:
	if Input.is_action_pressed(action) or Input.is_mouse_button_pressed(mouse):
		return true
	var right := mouse == MOUSE_BUTTON_RIGHT
	return ([0] + Input.get_connected_joypads()).any(func(d: int):
		return Input.is_joy_button_pressed(d, shoulder) or Input.get_joy_axis(d, trigger) > Pad.PUSH \
			or (right and Input.get_joy_axis(d, JOY_AXIS_RIGHT_X) > Pad.PUSH))


## She takes the shorter one, holds it against his, and swaps them.
func _swap() -> void:
	var gap := CloseViews.GapView.new()
	var long := Props.pencil(172, 2)
	var short := Props.pencil(118, 1)
	gap.put_through(long, Vector2(1420, 470), false)
	gap.put_through(short, Vector2(1410, 506), false)
	gap.hers.closed = true
	await open(gap, 0.0)       # a hard cut: he has already decided
	await press("hold them out")
	tween_to(long, "position", Vector2(700, 470), 1.0)
	tween_to(short, "position", Vector2(690, 506), 1.0)
	await tween_to(gap.his, "position", Vector2(800, 500), 1.0).finished
	await wait(0.6)
	await tween_to(gap.hers, "position", Vector2(560, 512), 0.8).finished
	tween_to(gap.hers, "position", Vector2(440, 512), 0.8)
	await tween_to(short, "position", Vector2(520, 508), 0.8).finished
	await wait(1.4)
	# Against his: hers is shorter.
	tween_to(gap.hers, "position", Vector2(556, 520), 0.9)
	await tween_to(short, "position", Vector2(676, 508), 0.9).finished
	await wait(1.6)
	await tween_to(gap.hers, "position", Vector2(560, 478), 0.4).finished
	tween_to(gap.hers, "position", Vector2(420, 482), 1.0)
	await tween_to(long, "position", Vector2(500, 474), 1.0).finished
	await wait(0.4)
	await tween_to(gap.his, "position", Vector2(760, 510), 0.5).finished
	tween_to(gap.his, "position", CloseViews.GapView.HIS_REST, 0.9)
	await tween_to(short, "position", Vector2(800, 506), 0.9).finished
	await wait(2.4)
