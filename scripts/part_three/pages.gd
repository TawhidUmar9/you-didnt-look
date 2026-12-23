extends CellScene
## Scene 3.3, days 3 and 4: he gets paper, and a name. A hand in the gap.

func build() -> void:
	setup(true)
	cell.pencil_marks.show()
	cell.pencil_marks.finish()


func run() -> void:
	await wait(1.0)
	Sound.play("step", -14.0, 0.8)
	await cell.leave_pages()
	await wait(1.2)
	await lights_out()
	cover_up(0.16)
	await wait(1.4)
	await go_and_press(walker, PIPE_X, "take a page")
	Sound.play("paper", -10.0)
	var v := CloseViews.PageView.new([])
	v.page.add_part("window")
	v.page.add_part("curve")
	await open(v)
	await draw_on(v.page)
	await wait(0.9)
	await close(v)
	await _tapping_in_the_gap()
	await lights_on()
	await _a_name()
	main.next()


## A tap. Later, another. No rhythm.
func _tapping_in_the_gap() -> void:
	Sound.play("tap_finger", -6.0)
	brandon.look(Vector2(-10, 4), -0.05, 0.5)
	await wait(2.3)
	Sound.play("tap_finger", -9.0, 0.94)
	await wait(0.7)
	await go_and_press(walker, GAP_X, "look")
	var gap := CloseViews.GapView.new()
	await open(gap)
	for pause: float in [1.1, 2.4, 0.8]:
		await wait(pause)
		gap.hers.tap(5)
		Sound.play("tap_finger", -5.0, randf_range(0.92, 1.02))
	await wait(1.8)
	await close(gap)


func _a_name() -> void:
	var shape := tall_shape(1.2)
	var v := wall_view(shape, 640)
	v.lean(shape)
	await open(v)
	# Its mouth moves. The sound is muffled, as if under water.
	shape.murmur(5, 0.36)
	for i in 5:
		Sound.play("tap_finger", -14.0, 0.45 + 0.05 * (i % 3))
		shape.look(Vector2(0, 3 if i % 2 == 0 else -2), 0.0, 0.2)
		await wait(0.36)
	await wait(0.8)
	# Then it is clear.
	shape.murmur(2, 0.7)
	await main.speak("B... Brandon.", Vector2(640, 40), {"cps": 1.5})
	await wait(0.4)
	await main.say("Bran...")
	await main.say("Brandon.", "", {"hold": 3.5})
	await close(v)
