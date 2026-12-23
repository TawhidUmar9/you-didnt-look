extends StoryScene
## Scene 1.12: the routine with nothing in it. He leaves his light on.

var room: KitchenSet


func build() -> void:
	room = KitchenSet.new()
	room.empty_her_place(false)
	room.dust()
	room.set_rain()
	world.add_child(room)


func run() -> void:
	Sound.loop("room", -20.0)
	Sound.loop("rain", -15.0)      # it has not stopped since yesterday
	await _morning()
	await _at_the_window()
	await _the_light()
	await _one_more_morning()
	await _that_night()


func _morning() -> void:
	await wait(1.2)
	await room.bite(1)
	await wait(1.8)


func _at_the_window() -> void:
	await main.fade_out(0.8)
	room.put_down()
	room.him.facing = -0.8
	room.him.position = Vector2(850, 560)
	camera_cut(Vector2(680, 300), 1.55)
	room.him.look(Vector2(-14, 0), -0.05, 0.1)
	await main.fade_in(0.8)
	await wait(1.0)
	main.caption_y = main.CAPTION_LOW      # below the plate
	await main.say("Forty steps to the gate. I'm not allowed near it.")
	await main.say("I don't even know if he's still in there.")
	await wait(0.9)
	await main.say("I couldn't save my baby girl.", "", {"cps": 11.0, "hold": 2.0})
	await main.say("I couldn't save him.", "", {"cps": 11.0, "hold": 3.2})
	await wait(0.8)


func _the_light() -> void:
	await main.fade_out(0.9)
	main.caption_y = main.CAPTION_RECT.position.y
	# By nightfall it is over: the sky is clear, for anyone who can see it.
	room.set_rain(false)
	Sound.stop("rain", 2.5)
	room.set_night()
	room.him.facing = 0.8
	room.steak_right.hide()
	room.steam.hide()
	room.him.position = Vector2(860, 560)
	room.him.look(Vector2(12, 0), 0.03, 0.1)
	camera_cut(Vector2(950, 340), 1.7)
	await main.fade_in(0.9)
	await wait(0.6)
	# His hand goes to the light switch, and stops.
	await room.him.arm_to(Puppet.RIGHT, KitchenSet.SWITCH + Vector2(-16, 12), 1.5).finished
	await wait(1.2)
	await main.say("He can see this house from his window.")
	await room.him.arm_rest(Puppet.RIGHT, 1.3).finished
	await main.say("I leave the light on.")
	await main.fade_out(0.9)


## Only the caption, and the plate.
func _one_more_morning() -> void:
	room.set_night(false)
	room.him.hide()
	camera_cut(Vector2(794, 460), 2.1)
	await wait(0.6)
	await main.fade_in(0.7)
	await main.say("Morning.")
	await main.fade_out(0.8)


func _that_night() -> void:
	camera_cut()
	room.set_night()
	room.him.show()
	room.him.look(Vector2.ZERO, 0.0, 0.1)
	room.him.facing = 0.0
	room.him.position = Vector2(KitchenSet.RIGHT_X, 520)
	room.take_up()
	room.set_cuts(0)
	room.steak_right.show()
	room.steam.strength = 1.0
	room.steam.show()
	await wait(1.0)
	await main.fade_in(1.2)
	await wait(1.4)
	await press("Eat")
	await room.cut(1)
	await wait(0.6)
	# The fork goes up again, in the player's own hand.
	await hold("Eat", 1.5, func(done: float): room.lift(done * 0.86))
	Sound.stop_all(0.1)
	Sound.tap_here()  # it stops in the air
	room.him.blinks = false
	await wait(0.35)
	Sound.tap_here()
	await wait(3.2)
	main.cut_to()
	await wait(1.6)
	await main.card("End of part one", 2.6)
	main.next()
