extends CellScene
## Scene 3.7, night 7: the first thing they share.

func build() -> void:
	setup(true)
	cell.pencil_marks.show()
	cell.pencil_marks.finish()
	cell.pages.show()


func run() -> void:
	await wait(0.6)
	await lights_out()
	cover_up(0.48)
	await wait(1.2)
	await go_and_press(walker, PIPE_X, "take the second page")
	Sound.play("paper", -10.0)
	var v := CloseViews.PageView.new([])
	v.page.add_part("tonight")
	await open(v)
	await draw_on(v.page)
	await wait(0.8)
	await close(v)
	await go_and_press(walker, GAP_X, "reach")
	await _share()
	main.next()


func _share() -> void:
	var gap := CloseViews.GapView.new()
	gap.open_drip()
	var page := Page.new(["tonight"])
	page.scale = Vector2(0.42, 0.3)
	gap.put_through(page, CloseViews.GapView.HIS_REST + Vector2(470, 20))
	await open(gap)
	tween_to(page, "position", CloseViews.GapView.HIS_REST + Vector2(-50, 24), 0.8)
	await his_hand_in(gap)
	await press("slide it through")
	Sound.play("paper", -8.0)
	tween_to(gap.his, "position", Vector2(716, 500), 1.2)
	await tween_to(page, "position", Vector2(540, 520), 1.4).finished
	await tween_to(gap.hers, "position", Vector2(470, 500), 0.8).finished
	Sound.play("paper", -12.0)
	tween_to(gap.his, "position", CloseViews.GapView.HIS_REST, 0.8)
	tween_to(gap.hers, "position", Vector2(210, 500), 1.0)
	await tween_to(page, "position", Vector2(280, 520), 1.0).finished
	# She holds it upside down, and studies it for a long time.
	var upside := CloseViews.PageView.new(["tonight"], 0.95)
	upside.page.rotation = PI
	upside.page.position = Vector2(560, 330)
	var hold_l := Hand.new(Hand.Kind.ROUND, Vector2(-1, 0.35), 520, 1.1, 7)
	hold_l.closed = true
	upside.put(hold_l, Vector2(352, 420))
	await open(upside)
	await wait(4.5)
	# He reaches through the gap and turns it the right way up.
	await press("turn it")
	var reach := Hand.new(Hand.Kind.ROUND, Vector2(1, 0.25), 760, 1.1, 9)
	upside.put(reach, Vector2(1420, 520))
	await tween_to(reach, "position", Vector2(752, 270), 1.3).finished
	Sound.play("paper", -10.0)
	tween_to(upside.page, "rotation", TAU, 1.5)
	tween_to(hold_l, "position", Vector2(560, 610), 1.5)
	await tween_to(reach, "position", Vector2(630, 598), 1.5).finished
	# Their hands touch, and stay a moment too long.
	reach.closed = true
	Sound.loop("crowd", -20.0, 0.6)
	await wait(2.4)
	await main.say("▒▒▒▒.", "", {"hold": 5.0})
	await tween_to(reach, "position", Vector2(1420, 560), 1.4).finished
	Sound.loop("crowd", -11.0, 1.0)
	await close(upside)
	# The page comes back, with a second curve beside his.
	page.queue_free()
	var back := Page.new(["tonight", "second"])
	back.scale = Vector2(0.42, 0.3)
	gap.put_through(back, Vector2(280, 520))
	await wait(1.6)
	Sound.play("scribble", -14.0, 0.8)
	await wait(0.8)
	Sound.play("scribble", -14.0, 0.75)
	await wait(1.0)
	tween_to(gap.hers, "position", Vector2(530, 500), 1.2)
	Sound.play("paper", -9.0)
	await tween_to(back, "position", Vector2(760, 522), 1.6).finished
	tween_to(gap.hers, "position", CloseViews.GapView.HER_REST, 0.8)
	var both := CloseViews.PageView.new(["tonight", "second"])
	await open(both)
	await wait(4.0)
