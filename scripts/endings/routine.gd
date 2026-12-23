extends StoryScene
## Standard dose: he kept the standard dose three days in a row.
## The credits roll over breakfast. The same two lines never stop.

func build() -> void:
	var room := KitchenSet.new()
	world.add_child(room)


func run() -> void:
	Sound.loop("room", -20.0)
	await wait(1.6)
	await _two_lines()
	var credits: Credits = main.roll_credits()
	credits.finished.connect(main.allow_restart)
	while true:
		await _two_lines()


func _two_lines() -> void:
	await main.speak("You didn't look.", Vector2(KitchenSet.LEFT_X, 172), {"hold": 1.4})
	await wait(0.3)
	await main.speak("It's very good.", Vector2(KitchenSet.RIGHT_X, 100), {"hold": 1.4})
	await wait(0.5)
