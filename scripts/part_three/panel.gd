extends CellScene
## Scene 3.11, night 13: a panel comes loose. Behind it is a dark passage.

func build() -> void:
	setup(true)
	cell.pencil_marks.show()
	cell.pencil_marks.finish()
	cell.pages.show()


func run() -> void:
	await wait(0.6)
	await lights_out()
	cover_up(0.95)
	await wait(1.8)
	await go_and_press(walker, 790.0, "pull at the panel")
	Sound.play("panel", -4.0)
	var home := cell.panel_cover.position
	tween_to(cell.panel_cover, "rotation", 0.10, 0.9)
	await tween_to(cell.panel_cover, "position", home + Vector2(-104, -46), 1.0).finished
	await camera(CellSet.PANEL.get_center() + Vector2(-60, 0), 1.9, 1.6).finished
	Sound.loop("wind", -20.0, 1.5)
	await wait(2.6)
	Sound.stop("wind", 1.0)
	await camera(Vector2(640, 360), 1.0, 1.2).finished
	Sound.play("panel", -8.0, 0.95)
	tween_to(cell.panel_cover, "rotation", 0.0, 0.8)
	await tween_to(cell.panel_cover, "position", home, 0.8).finished
	await go_and_press(walker, PIPE_X, "take the third page")
	Sound.play("paper", -10.0)
	# What he saw: a line, a ladder, a small square at the top.
	var v := CloseViews.PageView.new([])
	v.page.add_part("map")
	await open(v)
	await draw_on(v.page)
	await wait(2.0)
	await close(v)
	main.next()
