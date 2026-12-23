extends StoryScene
## The open door: the player finished all three parts. This time he looks.

const BRANDONS_PAGE := ["window", "curve", "house", "door", "plate", "lit", "fence"]

var room: KitchenSet
var ginny: Puppet


func build() -> void:
	GameState.guilt_override = 0.58
	room = KitchenSet.new()
	room.empty_her_place(false)
	room.chair_left.show()
	room.steak_right.hide()
	room.steam.hide()
	room.cup.hide()
	room.drawing.hide()          # the table is clear
	room.put_down()
	room.fork.hide()
	KitchenSet.hands_on_table(room.him)
	room.plate_left.show()
	room.plate_left.position.x = KitchenSet.LEFT_X + 6
	room.open_sky()
	world.add_child(room)
	for x: float in [KitchenSet.LEFT_X + 6, KitchenSet.RIGHT_X - 6]:
		put(Props.bread(0.95), Vector2(x, KitchenSet.TABLE_Y + 1), room)
	ginny = Puppet.new("ginny", 0.82)
	ginny.rate = 1.6
	put(ginny, Vector2(KitchenSet.LEFT_X, 500), room)
	room.move_child(ginny, room.table.get_index())
	KitchenSet.hands_on_table(ginny, 50.0)
	# Two drawings, side by side, with the others.
	for i: int in [3, 4]:
		room.wall_pages[i].hide()
	var hers := Page.new(["hers"], true, true)
	var his := Page.new(BRANDONS_PAGE)
	for p: Array in [[hers, Vector2(164, 316)], [his, Vector2(290, 312)]]:
		(p[0] as Page).scale = Vector2(0.27, 0.27)
		put(p[0], p[1], room)
		var pin := Sketch.new(921)
		pin.ellipse(Vector2(0, -238), Vector2(9, 9), Pen.INK, {"neat": true})
		(p[0] as Page).add_child(pin)
	room.him.use_guilt = false
	room.him.rate = 1.5
	camera_cut(Vector2(228, 312), 2.4)


func run() -> void:
	Sound.loop("room", -24.0)
	await wait(4.0)
	await camera(Vector2(640, 360), 1.0, 3.0).finished
	room.him.look(Vector2(-14, 8), -0.045, 1.2)
	await main.say("I keep looking at the door.", "pencil")
	await main.say("She does too.", "pencil")
	await _the_tag()
	await _two_taps_on_the_table()
	await _a_circle()
	# The pencil stops. For the first time since the first morning, nothing in the
	# picture moves but them.
	tween_to(GameState, "guilt_override", 0.0, 4.0)
	tween_to(GameState, "wobble", 0.0, 4.0)
	# Through the window, pale in the daylight: the moon.
	await camera(KitchenSet.WINDOW.get_center() + Vector2(10, 0), 3.0, 3.0).finished
	await wait(3.0)
	await camera(Vector2(640, 360), 1.0, 2.6).finished
	await wait(5.0)
	await main.fade_out(3.0)
	await main.roll_credits().finished
	main.allow_restart()


## He turns the tag on her wrist toward the light, and reads it.
func _the_tag() -> void:
	var v := CloseViews.View.new()
	var arm := Hand.new(Hand.Kind.ROUND, Vector2(-1, 0.25), 640, 2.0, 7)
	v.put(arm, Vector2(760, 330))
	var tag := Props.tag("G204", 1.0)
	tag.rotation = -0.9
	tag.scale = Vector2(1.0, 0.35)
	v.put(tag, Vector2(590, 372))
	var his := Hand.new(Hand.Kind.LEAF, Vector2(0.8, 1), 620, 1.2)
	v.put(his, Vector2(980, 760))
	add_child(v)
	appear(v, 0.6)
	await wait(1.0)
	await tween_to(his, "position", Vector2(664, 440), 1.1).finished
	his.closed = true
	await wait(0.2)
	tween_to(tag, "scale", Vector2(1.25, 1.25), 1.2)
	await tween_to(tag, "rotation", 0.04, 1.2).finished
	await wait(1.8)
	await main.speak("G... Ginny.", Vector2(640, 130), {"cps": 1.4, "hold": 3.0})
	vanish(v, 0.6)
	await wait(1.0)
	v.queue_free()


func _two_taps_on_the_table() -> void:
	await wait(0.8)
	await _tap_twice(ginny, Puppet.RIGHT)
	# She turns her head toward the facility wall, and waits. Nothing comes.
	ginny.look(Vector2(12, -3), 0.08, 1.0)
	await wait(1.0)
	Sound.stop("room", 0.4)
	await wait(4.0)
	room.him.look(Vector2(-18, 12), -0.07, 1.0)
	await wait(1.4)
	await _tap_twice(room.him, Puppet.LEFT)
	tween_to(GameState, "guilt_override", 0.32, 5.0)
	await wait(0.5)
	ginny.look(Vector2.ZERO, 0.0, 1.0)
	Sound.loop("room", -24.0, 3.0)
	await wait(2.4)


func _tap_twice(who: Puppet, side: int) -> void:
	await wait(0.5)
	for i in 2:
		who.tap_hand(side, 9.0)
		Sound.tap_here()
		await wait(0.35)
	await wait(0.9)


## A circle, not quite closed.
func _a_circle() -> void:
	var v := CloseViews.PageView.new([])
	v.page.add_part("circle")
	var fist := Hand.new(Hand.Kind.ROUND, Vector2(0.5, 1), 620, 1.05, 7)
	fist.tag = true
	fist.grip_pencil(1)
	v.put(fist, Vector2(660, 220))
	add_child(v)
	appear(v, 0.6)
	await wait(1.0)
	v.page.draw_next(4.4)
	Sound.play("scribble", -14.0, 0.6)
	var c := v.page.position + Vector2(0, -10) * v.page.scale
	for i in 23:
		var a := -1.35 + (TAU - 0.37) * i / 22.0
		var to := c + Vector2(cos(a) * 112, sin(a) * 108) * v.page.scale
		if i % 4 == 2:
			Sound.play("scribble", -18.0, 0.55)
		await tween_to(fist, "position", to - fist.reach(), 0.2).finished
	await wait(0.6)
	await tween_to(fist, "position", Vector2(980, 960), 0.9).finished
	await wait(1.4)
	vanish(v, 0.6)
	# She holds it up, and says nothing. He looks at it.
	var up := Page.new(["circle"])
	up.scale = Vector2(0.27, 0.27)
	put(up, Vector2(KitchenSet.LEFT_X + 96, 440), room)
	ginny.arm_to(Puppet.RIGHT, Vector2(KitchenSet.LEFT_X + 74, 408), 1.0)
	ginny.look(Vector2(9, -2), 0.05, 0.8)
	await tween_to(up, "position", Vector2(KitchenSet.LEFT_X + 100, 366), 1.0).finished
	v.queue_free()
	await wait(1.0)
	room.him.look(Vector2(-24, 4), -0.09, 1.4)
	await wait(2.8)
	# This time he waits for her to finish and notices the gap.
	await main.speak("You left a little bit open.", Vector2(KitchenSet.RIGHT_X, 100))
	await wait(1.2)
	room.him.look(Vector2(-10, 2), -0.03, 1.4)
	await wait(1.0)
	room.him.soften(0.65, 2.6)
	await main.speak("It's very good.", Vector2(KitchenSet.RIGHT_X, 100), {"hold": 3.2})
	await wait(0.6)
	await wait(1.0)
