extends StoryScene
## Scenes 1.2 and 1.10, and every breakfast of part one.
## Her steak never steams, her drawing is always the same, and she never reacts.
## On day 6 he looks.

var room: KitchenSet
var _beat := 1
var _leaving := false


func build() -> void:
	_beat = GameState.beat()
	room = KitchenSet.new()
	world.add_child(room)
	room.him.blinks = true
	if GameState.has_pencil or _beat > 1:
		var i := room.cup.get_index()
		var at := room.cup.position
		room.cup.queue_free()
		room.cup = Props.pencil_cup(4)
		room.cup.position = at
		room.add_child(room.cup)
		room.move_child(room.cup, i)
	if GameState.seat_seen:
		room.empty_her_place(false)
		room.dust()


func run() -> void:
	Sound.loop("room", -20.0)
	if GameState.seat_seen:
		await _one_plate()
	elif _beat == 6:
		await _empty_seat()
	else:
		await _breakfast()
	main.next()


# ---- days 1 to 5 -----------------------------------------------------------

func _breakfast() -> void:
	# Day 1 in full; after that a shorter form.
	var full := _beat == 1 and GameState.refusals == 0
	# From day 3 he is already sitting: the same morning, with less of it left.
	var standing := _beat < 3
	if standing:
		_stand()
	await wait(1.4 if full else 0.8)
	# On the other days the bathroom has said it already.
	if _beat in StoryFlow.FROM_THE_KITCHEN:
		await main.say("Day %d. Morning." % GameState.day)
	await _two_lines()
	if _beat == 2:
		await main.say("Same drawing as yesterday. She must really like that one.")
	if standing:
		await press("Sit")
		await tween_to(room.him, "position", Vector2(KitchenSet.RIGHT_X, 520), 0.9).finished
		room.take_up()
		await wait(0.3)
	await _eat(3 if full else 1)
	if standing:
		await main.say("Eat. You'll be late again.")
	# Only once: he never takes a second one.
	if _beat == 1 and not GameState.has_pencil:
		await _take_pencil()
	await press("Leave")
	await _to_the_door()
	# The first morning, and the last one before he looks.
	if _beat in [1, 5]:
		await main.say("She's drawing. Let her draw.")


func _two_lines() -> void:
	await main.speak("You didn't look.", Vector2(KitchenSet.LEFT_X, 172))
	await wait(0.4)
	# He does not turn his head.
	await main.speak("It's very good.", Vector2(minf(room.him.position.x, 960), 96))


## He is on his feet by the door, hands empty.
func _stand() -> void:
	room.put_down()
	room.him.position = Vector2(980, 600)


func _eat(cuts: int) -> void:
	for i in cuts:
		await press("Eat")
		await room.bite(i + 1 if cuts == 3 else 3)
	await wait(0.5)


## One pencil from the cup into his coat pocket. No caption.
func _take_pencil() -> void:
	GameState.has_pencil = true
	var him := room.him
	room.put_down()
	him.arms_over()
	him.look(Vector2(-7, 5), -0.03, 0.4)
	await him.arm_to(Puppet.LEFT, room.cup.position + Vector2(12, -64), 0.7).finished
	Sound.play("click", -16.0, 1.3)
	var old := room.cup
	room.cup = Props.pencil_cup(4)
	room.cup.position = old.position
	room.add_child(room.cup)
	room.move_child(room.cup, old.get_index())
	old.queue_free()
	him.hold(Puppet.LEFT, Props.pencil(60), Vector2.ZERO, -1.3)
	await wait(0.25)
	# Her pencil. He looks at it for a moment before he hides it.
	await him.arm(Puppet.LEFT, Vector2(-40, -132), 0.7).finished
	await wait(0.8)
	await him.arm(Puppet.LEFT, Vector2(-26, -112), 0.45).finished
	Sound.play("paper", -18.0)
	him.drop(Puppet.LEFT)
	him.pocket_pencil = true
	await wait(0.3)
	him.arm_rest(Puppet.LEFT, 0.5)
	him.look(Vector2.ZERO, 0.0, 0.4)
	await wait(0.6)
	him.arms_over(false)


func _to_the_door() -> void:
	room.put_down()
	Sound.play("step", -14.0)
	await tween_to(room.him, "position", Vector2(1040, 604), 1.3).finished
	# He stops for half a second. She does not look up.
	await wait(0.5)


# ---- day 6: the empty seat -------------------------------------------------

const CHAIR := Vector2(452, 420)


func _empty_seat() -> void:
	_stand()
	await wait(1.0)
	await main.speak("You didn't look.", Vector2(KitchenSet.LEFT_X, 172))
	await wait(0.8)
	await press("Look")
	# He turns his head.
	room.him.blinks = false
	room.him.look(Vector2(-26, 5), -0.10, 1.6)
	await wait(1.7)
	# A hard cut, on his look: the chair, close, and nobody in it.
	Sound.cut()
	room.empty_her_place(true)
	room.dust()
	_age_the_drawing()
	camera_cut(CHAIR, 1.95)
	await wait(2.4)
	await _what_it_sounded_like()
	# Silence. No taps. Only the lines, coming apart.
	GameState.add_guilt(maxf(0.0, 0.9 - GameState.guilt))
	await wait(3.6)
	await main.say("I didn't look.", "", {"cps": 3.2, "numb": 0.0, "hold": 3.0})
	GameState.seat_seen = true
	GameState.add_guilt(-0.1)
	await _slip_under_drawing()
	await camera(Vector2(640, 360), 1.0, 1.8).finished
	# His steak is steaming. He does not sit down. He leaves.
	await wait(1.2)
	await _to_the_door()


## What the kitchen used to sound like, and the last evening it did. She is in
## the chair for as long as each sound lasts, and then she is not. The picture
## creeps closer all the while.
func _what_it_sounded_like() -> void:
	camera(CHAIR + Vector2(0, -8), 2.35, 19.0)
	Sound.loop("rumble", -16.0, 2.0)
	# Laughing.
	Sound.play("laugh", -4.0)
	_she_is_there(true)
	room.her.look(Vector2(5, -6), 0.10, 0.2)
	room.her.murmur(7, 0.28, 0.7)
	for i in 5:
		tween_to(room.her, "position:y", 480.0 if i % 2 == 0 else 487.0, 0.18)
		await wait(0.2)
	await wait(0.9)
	_she_is_there(false)
	await wait(1.0)
	# Laughing again, and holding something up for him to see.
	Sound.play("laugh_again", -5.0)
	_she_is_there(true)
	var shown := Page.new(["hers"])
	shown.scale = Vector2(0.2, 0.2)
	put(shown, Vector2(KitchenSet.LEFT_X + 66, 424), room)
	room.her.arms_over()
	room.her.set_arm(Puppet.RIGHT, room.her.units(Vector2(KitchenSet.LEFT_X + 48, 452)))
	room.her.look(Vector2(9, -4), 0.06, 0.2)
	room.her.murmur(6, 0.3, 0.6)
	await wait(2.2)
	shown.queue_free()
	_she_is_there(false)
	await wait(1.1)
	# The winter she was ill.
	Sound.loop("rumble", -11.0, 2.0)
	for i in 2:
		Sound.play("cough", -7.0 - 2.0 * i, 1.0 - 0.05 * i)
		_she_is_there(true)
		room.her.set_arm(Puppet.LEFT, Vector2(-8, -146))
		room.her.look(Vector2(0, 14), 0.05, 0.12)
		room.her.murmur(2, 0.22, 0.4)
		await wait(1.05)
		_she_is_there(false)
		await wait(0.7 + 0.3 * i)
	# Two knocks. Whoever it was, they came to the door.
	Sound.here(1.0)
	await wait(1.7)
	_she_is_there(true)
	room.her.set_arm(Puppet.LEFT, Vector2(-30, -60))
	room.her.look(Vector2(13, 0), 0.0, 0.3)
	Sound.play("door_open", -5.0)
	Sound.loop("rumble", -5.0, 1.6)
	await wait(0.8)
	for i in 4:
		Sound.play("step", -9.0 + i * 1.5, 0.72)
		await wait(0.42)
	_she_is_there(false)
	# She calls out, from the far end of the house. The door shuts on it.
	Sound.play("scream", -3.0)
	await wait(1.75)
	Sound.cut()
	Sound.play("door_shut", 0.0)
	await wait(0.5)


func _she_is_there(on: bool) -> void:
	room.her_drawing = false
	room.her.visible = on
	room.chair_left.visible = on
	room.chair_left_in.visible = not on
	room.her.position.y = 486.0


## Yellow, and curled at the corners.
func _age_the_drawing() -> void:
	var curl := Sketch.new(41)
	room.drawing.add_child(curl)
	var h := Page.SIZE / 2
	for c: Vector2 in [Vector2(-1, -1), Vector2(1, -1), Vector2(1, 1)]:
		var k := c * h
		curl.fill(PackedVector2Array([k * 1.04, k - Vector2(c.x * 74, 0), k - Vector2(0, c.y * 92)]))
		curl.path(Pen.curve([k - Vector2(c.x * 74, 0), k - Vector2(c.x * 62, c.y * 66), k - Vector2(0, c.y * 92)]), Pen.YELLOWED, {"neat": true})


func _slip_under_drawing() -> void:
	tween_to(room.drawing, "position", room.drawing.position + Vector2(-46, 10), 0.8)
	Sound.play("paper", -12.0)
	await wait(1.0)
	var slip := Slip.new(Vector2(500, 128))
	slip.position = Vector2(640, 250)
	add_child(slip)
	appear(slip, 0.5)
	await wait(0.7)
	await main.typed(slip.print_line("Transferred for care."), 2.6)
	vanish(slip, 0.6)
	await wait(0.7)


# ---- from day 7: one chair, one plate --------------------------------------

func _one_plate() -> void:
	await wait(0.8)
	if _beat == 7:
		await main.say("One plate. I've only ever washed one.")
	if await _get_it_down():
		if _beat != 7:
			await main.say("I eat. I go to work.")
		await press("Leave")
	else:
		GameState.plates_left += 1
		await main.say("I'm not hungry.")
	await _to_the_door()


## The fork does not want to go up. The player can hold it there until he eats,
## or walk away from the plate. Returns true if he ate.
func _get_it_down() -> bool:
	await room.cut(1)
	await wait(0.2)
	_leaving = false
	# It comes up quickly, and hangs in front of his mouth.
	var up := func(done: float): room.lift(1.0 - pow(1.0 - done, 1.8))
	var ate: bool = await hold("Eat          →   leave it", 2.4, up, 0.0, func(): return _leaving)
	if ate:
		room.lift(1.0)
		await wait(0.15)
		await room.swallow()
		await wait(0.7)
	else:
		await room.give_up()
		Sound.play("fork_down", -14.0)
		await wait(0.5)
	return ate


func on_direction(dir: Vector2i) -> void:
	if dir == Vector2i.RIGHT:
		_leaving = true
