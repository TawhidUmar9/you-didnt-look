extends CellScene
## Scene 3.8, day 8 and nights 8 and 9: she chooses to take her own cover off.
## They get their word for the moon.

const STILL_SECONDS := 10.0
const HOUSE_PAGE := ["window", "curve", "house", "door", "plate", "lit"]

var _back := 0      # how far she has pulled back


func build() -> void:
	setup(true)
	cell.pencil_marks.show()
	cell.pencil_marks.finish()
	cell.pages.show()


func run() -> void:
	await _the_break()
	await lights_out()
	await _he_waits()
	# Lights on. Lights out. The next night.
	await lights_on(false)
	await wait(1.4)
	await lights_out()
	await _she_lifts_it()
	main.next()


## The scientist takes the house page, draws on it, and gives it back.
func _the_break() -> void:
	var meet := CloseViews.MeetView.new(CloseViews.MeetView.FROM_INSIDE)
	await wait(0.6)
	await open(meet)
	await wait(1.4)
	var p := CloseViews.PageView.new(HOUSE_PAGE)
	await open(p)
	p.page.add_part("fence")
	var his := Hand.new(Hand.Kind.LEAF, Vector2(0.6, 1), 520, 1.0)
	his.grip_pencil()
	p.put(his, Vector2(420, 600))
	for x: Array in [[420, 620], [690, 880]]:
		his.position = Vector2(x[0], 602)
		tween_to(his, "position", Vector2(x[1], 602), 0.8)
		Sound.play("scribble", -9.0)
		p.page.draw_next(0.8)
		await wait(1.2)
	await tween_to(his, "position", Vector2(1100, 1000), 0.8).finished
	var boy := Hand.new(Hand.Kind.ROUND, Vector2(-0.5, 1), 560, 1.0)
	p.put(boy, Vector2(300, 900))
	await press("touch it")
	await tween_to(boy, "position", Vector2(618, 566), 1.0).finished
	await wait(0.8)
	await tween_to(boy, "position", Vector2(676, 474), 0.7).finished
	await wait(0.8)
	var f := CloseViews.FloorView.new(false)
	f.hand.position = Vector2(640, 400)
	await open(f)
	await two_taps(f.hand)
	await wait(1.4)
	overlay.remove_child(meet)
	overlay.remove_child(p)
	meet.queue_free()
	p.queue_free()
	await close(f)


func _he_waits() -> void:
	var g := CloseViews.GinnyView.new()
	var boy := g.add_brandon(true)
	boy.position.x += 160
	await open(g, 0.7)
	await tween_to(boy, "position:x", boy.position.x - 160.0, 1.2).finished
	await press("lift the cover")
	Sound.play("paper", -12.0, 0.7)
	boy.hands_to_band()
	await wait(0.35)
	boy.set_art("brandon_eyes")
	tween_to(GameState, "cover", 0.0, 1.0)
	await wait(1.4)
	# He leans toward her cover. She pulls back. He gives her space.
	boy.look(Vector2(-12, 0), -0.07, 0.8)
	boy.arm(Puppet.LEFT, Vector2(-86, -138), 1.1)
	await tween_to(boy, "position:x", 994.0, 1.2).finished
	_pull_back(g)
	await wait(1.0)
	boy.look(Vector2.ZERO, 0, 0.8)
	boy.arm_rest(Puppet.LEFT, 0.8)
	await tween_to(boy, "position:x", 1080.0, 0.9).finished
	# Leave the moment quiet unless the player restarts the wait.
	var tries := [1]
	await stillness(STILL_SECONDS, func():
		tries[0] += 1
		_pull_back(g)
		main.set_prompt("your movements are scaring her. keep still")
	)
	if tries[0] == 1:
		Progress.earn("ten_seconds")
	main.set_prompt("")
	# She has not gone away. She comes back to where she stood.
	await tween_to(g.covered, "position", CloseViews.GinnyView.at(304, 256), 1.8).finished
	await wait(1.2)
	Sound.play("paper", -14.0, 0.6)
	boy.set_art("brandon")
	tween_to(GameState, "cover", 1.0, 0.5)
	await wait(0.5)
	await close(g)


func _pull_back(g: CloseViews.GinnyView) -> void:
	_back = mini(_back + 1, 5)
	Sound.play("tap_finger", -10.0, 0.7)
	tween_to(g.covered, "position", CloseViews.GinnyView.at(304 - _back * 15, 256 + _back * 13), 0.35)


func _she_lifts_it() -> void:
	var g := CloseViews.GinnyView.new()
	var boy := g.add_brandon(true)
	await open(g, 0.7)
	Sound.play("paper", -14.0, 0.7)
	boy.hands_to_band()
	await wait(0.35)
	boy.set_art("brandon_eyes")
	tween_to(GameState, "cover", 0.0, 1.0)
	await wait(1.8)
	# She leans out over her wall, and pushes her own cover up.
	await tween_to(g.covered, "position", CloseViews.GinnyView.at(318, 264), 1.2).finished
	await wait(1.6)
	Sound.play("paper", -10.0, 0.8)
	g.ginny.blinks = false
	await g.lift_her_cover()
	await wait(0.7)
	# She looks at him first. Then up, past the wall, at the slit in his cell.
	g.ginny.look(Vector2(9, 3), 0.03, 0.8)
	await wait(2.8)
	g.ginny.look(Vector2(11, -7), 0.09, 1.0)
	await wait(1.0)
	var up := CloseViews.SlitView.new(0.66)
	await open(up, 1.0)
	await wait(2.4)
	# One still picture, with no explanation. Long enough to look at all of it.
	var still := CloseViews.View.new()
	var pic := Sprite2D.new()
	pic.texture = load("res://art/childhood_room.png")
	pic.scale = Vector2(2.0, 2.0)
	still.put(pic, Vector2(640, 330))
	overlay.add_child(still)
	Sound.loop("crowd", -34.0, 0.3)
	tween_to(pic, "scale", Vector2(2.14, 2.14), 4.4)
	await wait(4.2)
	still.queue_free()
	Sound.loop("crowd", -11.0, 0.6)
	await wait(0.6)
	await close(up, 0.6)
	g.ginny.rate = 3.4
	await main.speak("...That.", Vector2(610, 6), {"hold": 3.0})
	await wait(0.6)
	await main.speak("That.", Vector2(1010, 40), {"hold": 2.6})
	await main.say("That.", "", {"hold": 3.0})
	await wait(1.0)
