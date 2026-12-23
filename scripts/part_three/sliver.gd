extends CellScene
## Scene 3.2, night 2: the centre of the game. The cover slips and he sees the moon.

func build() -> void:
	GameState.blur = 0.5
	setup(true)


func run() -> void:
	await wait(1.2)
	tween_to(GameState, "blur", 0.0, 5.0)
	await lights_out()
	# He rubs at the strap of his cover.
	await press("scratch")
	Sound.play("scribble", -10.0, 0.7)
	brandon.arm(Puppet.RIGHT, Vector2(50, -176), 0.25)
	brandon.look(Vector2(5, 0), 0.04, 0.12)
	await wait(0.4)
	brandon.look(Vector2(-5, 0), -0.04, 0.12)
	await wait(0.35)
	GameState.blur = 0.0
	moon_phase = 0.10
	await _push_it_up()
	await wait(1.0)
	# He stops breathing for one breath. The others go on.
	brandon.breath = Puppet.Breath.HELD
	brandon.look(Vector2(14, -6), 0.07, 1.6)
	camera(Vector2(790, 270), 1.42, 3.6)
	await wait(4.4)
	# Then faster, in his own rhythm.
	brandon.breath = Puppet.Breath.OWN
	brandon.rate = 3.6
	await wait(2.2)
	# What he sees. The word tries three times. It does not come.
	var sky := CloseViews.SlitView.new(moon_phase)
	await open(sky, 1.6)
	await wait(1.8)
	for i in 3:
		await main.say("▒▒▒▒.", "", {"hold": 1.6})
		await wait(0.5)
	await wait(0.8)
	await close(sky, 1.0)
	await _draw_window()
	await wait(1.4)
	await camera(Vector2(640, 360), 1.0, 1.0).finished
	await lights_on()
	await wait(1.2)
	main.next()


## The darkness is as heavy as the player's own hand. The first try gets away from
## him. The second one stays, for as long as it is held.
func _push_it_up() -> void:
	var lift := func(done: float):
		# Both hands on the band, and the band on its way up.
		for i in 2:
			brandon.set_arm(i, Vector2(Puppet.SIDE[i] * 49.0, -174.0 - 26.0 * done))
		# A little light at first, then all of it.
		GameState.cover = 1.0 - done * done * (3.0 - 2.0 * done)
		brandon.look(Vector2(randf_range(-1, 1), -3.0 * done), 0.03 * done, 0.05)
	Sound.play("paper", -14.0, 0.55)
	await hold("push it up", 2.6, func(done: float): lift.call(done * 0.42))
	Sound.play("paper", -8.0, 0.75)
	brandon.look(Vector2.ZERO, 0.0, 0.2)
	await tween_to(GameState, "cover", 1.0, 0.22).finished
	await wait(0.9)
	Sound.play("paper", -10.0, 0.6)
	await hold("push it up", 1.8, func(done: float): lift.call(done * 0.42))
	# Past the eyes. This time he sees something, and does not let it drop.
	covered = false
	brandon.set_art("brandon_eyes")
	brandon.breath = Puppet.Breath.HERD
	cell.show_moon(moon_phase, 4.0)
	await hold("push it up", 5.2, lift, 0.42)
	GameState.cover = 0.0
	for i in 2:
		brandon.arm_rest(i, 1.2)


## Four strokes make a rectangle, low on the wall behind the pipe.
func _draw_window() -> void:
	brandon.look(Vector2.ZERO, 0.0, 0.8)
	tween_to(brandon, "position:x", 742.0, 1.6)
	await camera(CellSet.WALL_DRAWING + Vector2(-90, 0), 1.9, 2.0).finished
	cell.pencil_marks.show()
	await draw_on(cell.pencil_marks)
