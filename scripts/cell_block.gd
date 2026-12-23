extends StoryScene
## Row C, by day. Scenes 1.5 to 1.9, the end of 1.10, and days 7 and 8 of 1.11.
## The hall is always here; each day opens its own close pictures over it.

const DOOR_X := 250.0
const CELL_X := 946.0         # in front of C-12

var hall: RowSet
var him: Puppet
var walker: Walker
var overlay := Node2D.new()   # close pictures go here
var _beat := 1
var _first := true


func build() -> void:
	_beat = GameState.beat()
	_first = _beat == 1 and GameState.refusals == 0
	hall = RowSet.new()
	hall.set_day(_beat)
	world.add_child(hall)
	him = Puppet.new("player", 0.6)
	him.use_guilt = true
	him.legs = true
	him.pocket_pencil = GameState.has_pencil
	put(him, Vector2(DOOR_X if _first else 470.0, RowSet.FLOOR_Y))
	walker = Walker.new(him, 215, 1010)
	add_child(walker)
	add_child(overlay)


func run() -> void:
	Sound.loop("hum", -15.0)
	Sound.loop("crowd", -17.0)
	await _walk_the_row()
	match _beat:
		1: await _notice_him()
		2: await _pencil()
		3: await _blank_pages()
		4: await _naming()
		5: await _mine_knock()
		6: await _eye_level()
		7: await _girl()
		8: await _gap_in_fence()
	if _beat == 1:
		await _lever()
	else:
		main.next()


# ---- the hall --------------------------------------------------------------

func _walk_the_row() -> void:
	walker.enabled = true
	want = {"type": "walk", "x": CELL_X, "at": him.position.x}
	main.set_prompt("←  →   walk")
	await wait(1.0)
	if _first:
		main.mutter("Count them before you start.")
		await _reach(420.0)
		main.mutter("All twelve.")
		await _reach(650.0)
		main.mutter("Last one. C-12.")
	elif _beat == 6:
		await main.say("Her slip didn't have her name on it either.")
	elif _beat == 7:
		await main.say("The inspector. On my row.")
	await go_and_press(walker, CELL_X, "inspect", 46.0)


func _reach(x: float) -> void:
	while him.position.x < x or main.caption.is_typing():
		want = {"type": "walk", "x": CELL_X, "at": him.position.x}
		await get_tree().process_frame


func _open(v: Node2D, sec := 0.6) -> void:
	overlay.add_child(v)
	appear(v, sec)
	await wait(sec)


func _close(v: Node2D, sec := 0.6) -> void:
	vanish(v, sec)
	await wait(sec)
	v.queue_free()


## Wait until the light is off the cell, then Interact. Pressing in the light is a strike.
func _when_dark(lens: Lens, prompt: String) -> void:
	while true:
		await _press_watched(lens, prompt)
		if not lens.lit:
			return
		if await _strike():
			await never
		main.set_prompt("")


func _press_watched(lens: Lens, prompt: String) -> void:
	main.set_prompt("E   %s" % prompt)
	var before := _presses
	while _presses == before:
		want = {"type": "lens", "lit": lens.lit}
		await get_tree().process_frame
	want = {}
	main.set_prompt("")


## Returns true when he is caught.
func _strike() -> bool:
	GameState.lens_strikes += 1
	GameState.add_guilt(0.2)
	Sound.play("lamp", -4.0)
	if GameState.lens_strikes >= 2:
		await wait(1.2)
		main.ending("empty_cell")
		return true
	await main.say("The lens. Did it see that? No way to know.")
	return false


# ---- day 1 -----------------------------------------------------------------

func _brandon_close() -> Node2D:
	var v := CloseViews.View.new()
	var s := Sketch.new(701)
	v.add_child(s)
	s.line(Vector2(330, -20), Vector2(334, 540), Pen.tone(0.35))
	s.line(Vector2(960, -20), Vector2(958, 540), Pen.tone(0.35))
	var b := Puppet.new("brandon", 1.62)
	b.breath = Puppet.Breath.HERD
	b.name = "Boy"
	v.put(b, Vector2(640, 546))
	var tag := Props.tag("B759", 0.62)
	tag.rotation = -0.07
	v.put(tag, Vector2(900, 600))
	return v


func _notice_him() -> void:
	var v := _brandon_close()
	await _open(v)
	await main.say("B759. He's too thin.")
	await wait(0.5)
	await _her_face(v)
	await main.say("Stop it.")
	await main.say("The log only wants what you saw. He's thin. That's all you write.")
	await _close(v)


## Her face, where his was. It flickers in, and then it stays, long enough to be
## sure: she looks up from a drawing, smiles, and starts to say something.
func _her_face(v: Node2D) -> void:
	var boy: Puppet = v.get_node("Boy")
	var her := Puppet.new("daughter", 2.0)
	her.blinks = false
	her.position = Vector2(640, 610)
	her.hold(Puppet.RIGHT, Props.pencil(120), Vector2(10, 0), 2.35)
	her.set_arm(Puppet.RIGHT, Vector2(-14, -52))
	her.set_arm(Puppet.LEFT, Vector2(-52, -40))
	her.look(Vector2(-3, 10), -0.05, 0.01)
	v.add_child(her)
	her.hide()
	for blink: Array in [[0.10, 0.45], [0.16, 0.22]]:
		boy.hide()
		her.show()
		await wait(blink[0])
		her.hide()
		boy.show()
		await wait(blink[1])
	boy.hide()
	her.show()
	Sound.loop("hum", -32.0, 0.2)
	Sound.loop("crowd", -40.0, 0.2)
	Sound.play("laugh", -17.0)
	await wait(0.7)
	her.look(Vector2(0, -3), 0.05, 0.5)
	await wait(1.1)
	her.murmur(4, 0.3, 0.5)
	await wait(1.5)
	her.hide()
	boy.show()
	Sound.loop("hum", -15.0, 0.1)
	Sound.loop("crowd", -17.0, 0.1)
	await wait(0.9)


func _lever() -> void:
	var p := LeverPanel.new()
	await _open(p)
	await main.say("B759. His dose.", "", {"hold": 0.6})
	main.set_prompt("↑  ↓   move the lever          E   confirm")
	p.live = true
	want = {"type": "lever", "panel": p}
	var low: bool = await p.confirmed
	want = {}
	main.set_prompt("")
	await wait(0.4)
	if low:
		GameState.dosage_low = true
		GameState.add_guilt(0.15)
		if GameState.refusals == 0:
			Progress.earn("first_time")
		await main.say("You turn it down. Only a little. Nobody checks these. Probably.")
		main.next()
	else:
		await main.say("Standard dose. Same as always. Go home.")
		main.repeat_day()


# ---- day 2: the pencil -----------------------------------------------------

func _pencil() -> void:
	var close := _brandon_close()
	await _open(close)
	await wait(1.2)
	var v := CloseViews.FloorView.new()
	await _open(v)
	# The hand is moving slowly. A line. A line. A corner.
	v.marks.path(PackedVector2Array([Vector2(520, 336), Vector2(740, 330)]), Pen.tone(0.34), {"neat": true, "w": 0.7})
	v.marks.path(PackedVector2Array([Vector2(742, 330), Vector2(748, 436)]), Pen.tone(0.34), {"neat": true, "w": 0.7})
	v.marks.reveal = 0.0
	var tw := create_tween().set_loops()
	tw.tween_property(v.hand, "position", Vector2(520, 366), 0.8).set_trans(Tween.TRANS_SINE)
	tw.tween_property(v.hand, "position", Vector2(740, 360), 2.2).set_trans(Tween.TRANS_SINE)
	tw.parallel().tween_property(v.marks, "reveal", 0.67, 2.2)
	tw.tween_property(v.hand, "position", Vector2(748, 466), 1.5).set_trans(Tween.TRANS_SINE)
	tw.parallel().tween_property(v.marks, "reveal", 1.0, 1.5)
	tw.tween_interval(0.7)
	await main.say("Hang on. His hand's moving.")
	await main.say("A line, then another one. A corner. He's drawing.")
	await main.say("She used to do that. On the table, with nothing in her hand, before you got her paper.")
	await _when_dark(v.lens, "leave the pencil")
	# From his pocket to the floor, just inside the low wall. He says nothing.
	var his := Hand.new(Hand.Kind.LEAF, Vector2(0.25, 1), 420, 1.3)
	his.closed = true
	v.put(his, Vector2(840, 780))
	v.pencil.position = Vector2(800, 700)
	v.pencil.show()
	var down := create_tween().set_parallel().set_trans(Tween.TRANS_SINE)
	down.tween_property(his, "position", Vector2(836, 530), 1.1)
	down.tween_property(v.pencil, "position", Vector2(800, 448), 1.1)
	await down.finished
	Sound.play("click", -12.0)
	his.closed = false
	await wait(0.3)
	tween_to(his, "position", Vector2(860, 860), 1.0)
	GameState.add_guilt(GameState.LOG_RISK)
	GameState.has_pencil = false
	await wait(0.7)
	await main.say("If anyone asks, it fell out of your pocket.")
	# It stops. The hand slowly closes over the pencil.
	tw.kill()
	tween_to(v.marks, "modulate:a", 0.0, 1.2)
	await wait(1.1)
	await tween_to(v.hand, "position", Vector2(790, 440), 2.4).finished
	v.hand.closed = true
	v.pencil.rotation = -0.22
	await wait(1.8)
	overlay.remove_child(close)
	close.queue_free()


# ---- inside C-12 -----------------------------------------------------------

func _inside(lens_on := true) -> Array:
	var v := CloseViews.View.new()
	var cell := CellSet.new()
	cell.pencil_marks.finish()
	v.add_child(cell)
	var lens: Lens = null
	if lens_on:
		lens = Lens.new(Vector2(0, 590), 760, 290)
		v.put(lens, Vector2(664, 34))
	return [v, cell, lens]


# ---- day 3 -----------------------------------------------------------------

func _blank_pages() -> void:
	var inside := _inside()
	var v: Node2D = inside[0]
	var cell: CellSet = inside[1]
	var lens: Lens = inside[2]
	cell.pencil_marks.hide()
	await _open(v)
	await wait(1.0)
	await main.say("There's something behind the pipe.")
	cell.pencil_marks.show()
	await _zoom(v, CellSet.WALL_DRAWING + Vector2(-20, 0), 1.9, 1.6)
	await main.say("A little rectangle, in pencil, on the wall.")
	# He looks up. High in the cell wall is the slit: the same shape.
	await _zoom(v, CellSet.SLIT.get_center() + Vector2(-70, 110), 1.9, 2.0)
	await wait(0.8)
	await main.say("It's the window. He drew the one thing he can see.")
	await _zoom(v, Vector2(640, 360), 1.0, 1.4)
	await _when_dark(lens, "leave three pages")
	# Three blank pages, torn from the inspection pad and folded.
	for i in 3:
		Sound.play("paper", -10.0, 0.95 + 0.06 * i)
		await wait(0.42)
	await cell.leave_pages()
	GameState.add_guilt(GameState.LOG_RISK)
	await main.say("The pad's three pages short now. You'll say they tore.")


func _zoom(v: Node2D, focus: Vector2, z: float, sec: float) -> void:
	var tw := create_tween().set_parallel().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	tw.tween_property(v, "position", Vector2(640, 360) - focus * z, sec)
	tw.tween_property(v, "scale", Vector2(z, z), sec)
	await tw.finished


# ---- day 4 -----------------------------------------------------------------

func _naming() -> void:
	var inside := _inside(false)
	var v: Node2D = inside[0]
	(inside[1] as CellSet).pages.show()
	await _open(v)
	await _zoom(v, CellSet.WALL_DRAWING + Vector2(0, 40), 1.9, 1.5)
	var p := CloseViews.PageView.new(["window", "curve"])
	await _open(p)
	await wait(0.8)
	await main.say("The window again. This time there's a thin curve in it.")
	await main.say("That's the moon. When did you last look up?")
	var c := _brandon_close()
	await _open(c)
	overlay.remove_child(v)
	v.queue_free()
	var boy: Puppet = c.get_node("Boy")
	boy.breath = Puppet.Breath.OWN
	await wait(0.6)
	boy.look(Vector2(12, 4), 0.05, 1.2)
	await wait(1.3)
	# A sound comes out. It is not a word.
	boy.murmur(3, 0.34)
	for i in 3:
		Sound.play("tap_finger", -10.0, 0.6 + 0.06 * i)
		await wait(0.34)
	await wait(0.9)
	await main.speak("B. Seven five nine.", Vector2(920, 60), {"cps": 2.4})
	await wait(3.2)
	await main.speak("B... Brandon.", Vector2(920, 60), {"cps": 1.5})
	await wait(0.6)
	# His mouth makes the shape of the word. No sound.
	boy.murmur(2, 0.6)
	await wait(1.8)
	await main.say("You said that out loud.")


# ---- day 5 -----------------------------------------------------------------

func _mine_knock() -> void:
	var meet := CloseViews.MeetView.new()
	await _open(meet)
	await wait(1.6)
	var p := CloseViews.PageView.new(["window", "curve", "house", "door", "plate", "lit"])
	await _open(p)
	await wait(0.8)
	await main.say("He's added something under the moon.")
	await main.say("A house. A door, and a little shield next to it with a circle inside.")
	# Up at the slit. Then back at the page.
	var up := CloseViews.SlitView.new()
	await _open(up, 0.9)
	await wait(1.6)
	await _close(up, 0.9)
	await wait(0.5)
	await main.say("There's only one house on that side of the wall.")
	await main.say("That's your door.")
	await _close(p)
	# The face barely changes. He recognises something the boy remembered.
	var smile := CloseViews.View.new()
	var wall := Sketch.new(711)
	var him_big := Puppet.new("player", 1.25)
	him_big.use_guilt = true
	smile.put(him_big, Vector2(640, 560))
	smile.add_child(wall)
	wall.fill_box(Rect2(-40, 500, 1360, 300))
	wall.line(Vector2(-20, 502), Vector2(1300, 498))
	wall.hatch(Rect2(0, 510, 1280, 230), Pen.tone(0.7), 62.0, 0.5)
	await _open(smile)
	him_big.look(Vector2(-6, 10), 0.045, 0.9)
	await wait(1.6)
	him_big.soften(0.7, 2.4)
	# For about a second the lines hold still, as if nothing were wrong.
	GameState.guilt_override = 0.0
	tween_to(GameState, "wobble", 0.0, 0.7)
	await wait(2.2)
	GameState.guilt_override = -1.0
	tween_to(GameState, "wobble", 1.0, 0.6)
	await wait(0.6)
	overlay.remove_child(meet)
	meet.queue_free()
	# He touches the drawn house, then his own chest.
	var page := CloseViews.PageView.new(["window", "curve", "house", "door", "plate", "lit"])
	await _open(page)
	var finger := Hand.new(Hand.Kind.LEAF, Vector2(0.55, 1), 520, 1.1)
	page.put(finger, Vector2(900, 760))
	await tween_to(finger, "position", Vector2(660, 470), 0.9).finished
	await wait(0.5)
	await _close(page, 0.5)
	him_big.look(Vector2(-6, 8), -0.04, 0.4)
	await him_big.arm(Puppet.RIGHT, Vector2(4, -112), 0.6).finished
	await main.speak("Mine.", Vector2(910, 110))
	await wait(0.4)
	page = CloseViews.PageView.new(["window", "curve", "house", "door", "plate", "lit"])
	finger = Hand.new(Hand.Kind.LEAF, Vector2(0.55, 1), 520, 1.1)
	page.put(finger, Vector2(760, 540))
	await _open(page, 0.4)
	await tween_to(finger, "position", Vector2(716, 520), 0.5).finished
	finger.tap()
	await main.speak("Knock.", Vector2(960, 110))
	await _close(page, 0.4)
	# Brandon taps the floor twice.
	var floor_view := CloseViews.FloorView.new(false)
	floor_view.hand.position = Vector2(640, 400)
	await _open(floor_view, 0.5)
	await wait(0.5)
	await _two_taps(floor_view.hand)
	await wait(1.4)
	overlay.remove_child(smile)
	smile.queue_free()
	# A hand to his own chest.
	var c := _brandon_close()
	var boy: Puppet = c.get_node("Boy")
	boy.breath = Puppet.Breath.HELD
	await _open(c)
	await boy.arm(Puppet.LEFT, Vector2(-3, -104), 1.0).finished
	await wait(0.6)
	boy.murmur(2, 0.5)
	await main.speak("...Bran. Don.", Vector2(640, 28), {"cps": 1.6})
	# He points at the scientist, and waits.
	await boy.arm(Puppet.LEFT, Vector2(-92, -124), 0.85).finished
	await wait(2.0)
	await main.say("He wants your name.")
	var eye := Lens.new(Vector2(0, 600), 700, 300)
	c.put(eye, Vector2(640, 26))
	appear(eye, 0.6)
	await main.say("You look up at the lens instead.")
	await wait(0.6)


## A hand on the floor, twice.
func _two_taps(hand: Hand) -> void:
	hand.tap(12)
	Sound.tap_here()
	await wait(0.35)
	hand.tap(12)
	Sound.tap_here()


# ---- day 6 -----------------------------------------------------------------

func _eye_level() -> void:
	var v := CloseViews.EyeLevelView.new()
	v.boy.breath = Puppet.Breath.OWN
	await _open(v)
	v.meet()
	await wait(2.6)
	await main.say("Brandon.", "", {"numb": 0.0})
	await wait(1.4)


# ---- day 7 -----------------------------------------------------------------

func _girl() -> void:
	# Not facing the front: his hand is flat on the wall between the cells.
	var c := _brandon_close()
	var boy: Puppet = c.get_node("Boy")
	boy.breath = Puppet.Breath.HELD
	boy.position.x = 512
	boy.look(Vector2(-20, 2), -0.05, 0.1)
	boy.set_arm(Puppet.LEFT, Vector2(-97, -132))
	await _open(c)
	await main.say("His hand's flat on the wall. Like it's warm.")
	var g := CloseViews.GinnyView.new()
	var tag := Props.tag("G204", 0.56)
	tag.rotation = 0.05
	g.put(tag, Vector2(596, 520))
	await _open(g)
	# One drop hangs from her tube.
	var gap := CloseViews.GapView.new()
	gap.his.hide()
	gap.drop.show()
	gap.drop.position = Vector2(520, 306)
	await wait(1.6)
	await _open(gap)
	gap.hers.tap()
	await main.say("G204. Her hand's moving too.")
	await _zoom(gap, Vector2(530, 310), 2.0, 1.6)
	await wait(0.8)
	var look := _brandon_close()
	(look.get_node("Boy") as Puppet).breath = Puppet.Breath.HELD
	await _open(look, 0.4)
	await wait(1.0)
	await _close(look, 0.4)
	await main.say("A pinhole. About as wide as a pencil point.")
	await main.say("I didn't see that. I didn't see anything.")


# ---- day 8 -----------------------------------------------------------------

func _gap_in_fence() -> void:
	var meet := CloseViews.MeetView.new()
	var lens := Lens.new(Vector2(-60, 560), 720, 300)
	meet.put(lens, Vector2(620, 30))
	await _open(meet)
	await _when_dark(lens, "take the page")
	Sound.play("paper", -10.0)
	var p := CloseViews.PageView.new(["window", "curve", "house", "door", "plate", "lit"])
	await _open(p)
	await wait(0.6)
	# One line for the fence, with a break in it.
	p.page.add_part("fence")
	var his := Hand.new(Hand.Kind.LEAF, Vector2(0.6, 1), 520, 1.0)
	his.grip_pencil()
	p.put(his, Vector2(420, 600))
	Sound.play("scribble", -8.0)
	tween_to(his, "position", Vector2(620, 602), 0.8)
	p.page.draw_next(0.8)
	await wait(1.3)
	Sound.play("scribble", -8.0)
	his.position = Vector2(690, 604)
	tween_to(his, "position", Vector2(880, 602), 0.8)
	p.page.draw_next(0.8)
	await wait(1.1)
	GameState.add_guilt(GameState.LOG_RISK)
	tween_to(his, "position", Vector2(1100, 1000), 0.8)
	await main.say("There's a gap in the fence. I kept meaning to report it.")
	# Brandon touches the gap on the page. Then the drawn door.
	var boy := Hand.new(Hand.Kind.ROUND, Vector2(-0.5, 1), 560, 1.0)
	p.put(boy, Vector2(300, 900))
	await tween_to(boy, "position", Vector2(618, 566), 1.2).finished
	await wait(0.9)
	await tween_to(boy, "position", Vector2(676, 474), 0.7).finished
	await wait(0.9)
	var f := CloseViews.FloorView.new(false)
	f.hand.position = Vector2(640, 400)
	await _open(f, 0.5)
	await wait(0.4)
	await _two_taps(f.hand)
	await wait(1.8)
