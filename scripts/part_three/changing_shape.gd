extends CellScene
## Scene 3.9, nights 10 and 11: the moon changes and they do not know why.
## They start to share things.

func build() -> void:
	setup(false, true, 0.6, 700)
	cell.pencil_marks.show()
	cell.pencil_marks.finish()
	cell.pages.show()


func run() -> void:
	# Each night the curve is fatter.
	var sky := CloseViews.SlitView.new(0.6)
	overlay.add_child(sky)
	await wait(1.8)
	for phase: float in [0.7, 0.78]:
		var tw := create_tween()
		tw.tween_property(sky.moon, "modulate:a", 0.0, 0.7)
		tw.tween_callback(func(): sky.moon.phase = phase)
		tw.tween_property(sky.moon, "modulate:a", 1.0, 0.9)
		await tw.finished
		await wait(1.2)
	cell.moon.phase = 0.78
	await close(sky, 1.0)
	await _she_is_afraid()
	await _the_row()
	await _halves_of_feed()
	main.next()


func _she_is_afraid() -> void:
	var g := CloseViews.GinnyView.new()
	g.covered.hide()
	g.ginny.show()
	g.ginny.rate = 5.0
	g.ginny.shake = 1.6
	g.add_brandon(false)
	await open(g)
	g.ginny.look(Vector2(11, -7), 0.09, 0.6)
	await wait(1.2)
	# She taps fast, with no rhythm.
	for i in 13:
		Sound.play("tap_finger", -5.0, randf_range(0.9, 1.15))
		await wait(randf_range(0.07, 0.26))
	await wait(0.4)
	Sound.play("paper", -10.0, 0.7)
	g.ginny.hands_to_band()
	await wait(0.3)
	g.ginny.set_art("ginny_covered")
	await wait(1.4)
	await close(g)
	# Their page comes back through the gap.
	await go_and_press(walker, GAP_X, "look")


func _the_row() -> void:
	var gap := CloseViews.GapView.new()
	gap.open_drip()
	var page := Page.new(["tonight", "second"])
	page.scale = Vector2(0.42, 0.3)
	gap.put_through(page, Vector2(500, 522))
	gap.hers.position = Vector2(520, 500)
	await open(gap)
	Sound.play("paper", -9.0)
	tween_to(gap.hers, "position", Vector2(600, 500), 0.7)
	await tween_to(page, "position", Vector2(800, 522), 0.9).finished
	tween_to(gap.hers, "position", Vector2(260, 500), 0.7)
	await main.say("That?")
	# The moon's shapes in a row. One press each.
	var v := CloseViews.PageView.new(["tonight", "second"])
	v.page.add_part("row")
	await open(v)
	await draw_on(v.page)
	await wait(0.9)
	await close(v)
	page.queue_free()
	page = Page.new(["tonight", "second", "row"])
	page.scale = Vector2(0.42, 0.3)
	gap.put_through(page, Vector2(800, 522))
	gap.his.position = Vector2(850, 502)
	await press("slide it through")
	Sound.play("paper", -9.0)
	tween_to(gap.his, "position", Vector2(716, 500), 1.0)
	await tween_to(page, "position", Vector2(470, 522), 1.2).finished
	tween_to(gap.his, "position", CloseViews.GapView.HIS_REST, 0.8)
	# She follows the row with her hand, left to right, and stops at the empty space.
	var theirs := CloseViews.PageView.new(["tonight", "second", "row"])
	var finger := Hand.new(Hand.Kind.ROUND, Vector2(-0.5, 1), 560, 0.95, 7)
	theirs.put(finger, Vector2(300, 900))
	await open(theirs)
	for x: float in [472.0, 560.0, 647.0, 734.0]:
		await tween_to(finger, "position", Vector2(x, 506), 0.8).finished
		Sound.play("tap_finger", -12.0)
		await wait(0.35)
	await tween_to(finger, "position", Vector2(820, 506), 0.9).finished
	await wait(1.6)
	var ask := CloseViews.GinnyView.new()
	ask.covered.hide()
	ask.ginny.show()
	ask.ginny.look(Vector2(9, 3), 0.03, 0.1)
	await open(ask, 0.4)
	await wait(2.0)
	await close(ask, 0.4)
	# He draws what comes next: a circle. Whole.
	theirs.page.add_part("whole")
	await press("draw what comes next")
	tween_to(finger, "position", Vector2(300, 960), 0.7)
	await wait(0.5)
	stroke_sound()
	theirs.page.draw_next(0.9)
	await wait(3.2)
	overlay.remove_child(gap)
	gap.queue_free()
	await close(theirs)


func _halves_of_feed() -> void:
	await lights_on()
	await wait(0.6)
	# Half of her feed. He pushes it back. She pushes it through again.
	var gap := CloseViews.GapView.new()
	gap.open_drip()
	var food := Props.feed(true)
	food.scale = Vector2(1.5, 1.5)
	gap.put_through(food, Vector2(360, 530))
	gap.hers.position = Vector2(300, 508)
	await open(gap)
	await _push(gap.hers, food, 760.0, 1)
	await his_hand_in(gap)
	await press("push it back")
	await _push(gap.his, food, 480.0, -1)
	tween_to(gap.his, "position", CloseViews.GapView.HIS_REST, 0.6)
	await wait(1.0)
	await _push(gap.hers, food, 770.0, 1)
	tween_to(gap.hers, "position", CloseViews.GapView.HER_REST, 0.6)
	await press("eat")
	await tween_to(gap.his, "position", Vector2(790, 506), 0.5).finished
	tween_to(gap.his, "position", Vector2(1500, 460), 1.0)
	await tween_to(food, "position", Vector2(1440, 480), 1.0).finished
	await wait(1.2)
	await close(gap)
	await lights_out()
	cover_up(0.82)
	await wait(1.4)
	await lights_on()
	# The next lights-on, half of his goes to her.
	gap = CloseViews.GapView.new()
	gap.open_drip()
	food = Props.feed(true)
	food.scale = Vector2(1.5, 1.5)
	gap.put_through(food, Vector2(790, 530))
	gap.his.position = CloseViews.GapView.HIS_REST
	await open(gap)
	await press("give her half")
	await _push(gap.his, food, 500.0, -1)
	tween_to(gap.his, "position", CloseViews.GapView.HIS_REST, 0.8)
	await tween_to(gap.hers, "position", Vector2(440, 506), 0.8).finished
	tween_to(gap.hers, "position", Vector2(120, 500), 1.2)
	tween_to(food, "position", Vector2(170, 526), 1.2)
	await wait(2.0)
	await close(gap)


func _push(hand: Hand, food: Node2D, to_x: float, dir: int) -> void:
	await tween_to(hand, "position", Vector2(food.position.x - dir * 74, 506), 0.5).finished
	Sound.play("paper", -14.0, 0.7)
	tween_to(hand, "position", Vector2(to_x - dir * 74, 506), 0.9)
	await tween_to(food, "position:x", to_x, 0.9).finished
