extends CellScene
## Scene 3.4, night 4: he sees the house. He tries to reach the girl, and then
## helps her the only way he knows.

func build() -> void:
	setup(true)
	cell.pencil_marks.show()
	cell.pencil_marks.finish()
	cell.pages.show()


func run() -> void:
	await wait(0.8)
	await lights_out()
	cover_up(0.2)
	await wait(1.2)
	await go_and_press(walker, PIPE_X, "climb")
	tween_to(brandon, "position", Vector2(880, 500), 1.2)
	Sound.play("step", -12.0, 1.2)
	await wait(1.4)
	var view := SlitDown.new()
	await open(view, 0.8)
	await wait(4.0)
	var v := CloseViews.PageView.new(["window", "curve"])
	for part: String in ["house", "door", "plate", "lit"]:
		v.page.add_part(part)
	await open(v, 0.7)
	await draw_on(v.page)
	await wait(1.4)
	overlay.remove_child(view)
	view.queue_free()
	await close(v)
	await tween_to(brandon, "position", Vector2(780, CellSet.FLOOR_Y), 0.9).finished
	await _the_hand()
	main.next()


func _the_hand() -> void:
	await go_and_press(walker, GAP_X, "reach")
	var gap := CloseViews.GapView.new()
	await open(gap)
	await wait(0.8)
	gap.hers.tap(5)
	Sound.play("tap_finger", -5.0)
	await his_hand_in(gap)
	# Once, the way the hand does.
	await press("tap")
	gap.his.tap(6)
	Sound.play("tap_finger", -3.0)
	await main.say("▒▒▒▒▒.")
	await wait(2.4)   # the hand does not answer
	# Her drip tube hangs close to the gap.
	var pencil := Props.pencil(96)
	gap.put(pencil, CloseViews.GapView.HIS_REST + Vector2(-40, -20))
	pencil.rotation = PI + 0.5
	await press("prick the tube")
	tween_to(gap.his, "position", Vector2(626, 382), 1.1)
	await tween_to(pencil, "position", Vector2(576, 352), 1.1).finished
	Sound.play("click", -8.0, 1.5)
	await wait(0.6)
	tween_to(pencil, "position", Vector2(830, 484), 1.0)
	tween_to(gap.his, "position", CloseViews.GapView.HIS_REST, 1.0)
	gap.open_drip(false)
	await wait(4.4)
	await close(gap)


## What he sees from the pipe: a fence, trees, one house with one lit window.
class SlitDown extends CloseViews.View:
	func _init() -> void:
		super()
		var clip := Control.new()
		clip.clip_contents = true
		clip.position = Vector2(90, 150)
		clip.size = Vector2(1100, 330)
		clip.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(clip)
		var sky := ColorRect.new()
		sky.color = Color("#0e0e12")
		sky.size = clip.size
		clip.add_child(sky)
		var moon := Moon.new(27, 0.2)
		moon.position = Vector2(850, 66)
		clip.add_child(moon)
		for t: Array in [[120, 150, 4], [260, 190, 9], [860, 170, 13], [1010, 200, 6]]:
			var tree := Props.tree(t[1], t[2], 0.5)
			tree.position = Vector2(t[0], 316)
			clip.add_child(tree)
		var house := OutsideSet.build_house(true)
		house.scale = Vector2(0.62, 0.62)
		house.position = Vector2(400, -64)
		clip.add_child(house)
		var fence := Props.fence(-40, 1140, 326, 62.0)
		clip.add_child(fence)
		var s := Sketch.new(851)
		add_child(s)
		s.box(Rect2(90, 150, 1100, 330))
		s.box(Rect2(66, 126, 1148, 378), Pen.tone(0.5), {"w": 0.8})
