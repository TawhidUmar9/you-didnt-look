extends CellScene
## Scene 3.1, days 1 and 2: almost no control, no words. Then the dose drops.

func build() -> void:
	GameState.blur = 1.0
	setup(true)


func run() -> void:
	await wait(3.0)
	await main.say("▒▒▒▒.")
	brandon.position.y += 46
	await main.say("▒▒▒▒. ▒▒▒▒▒.")
	# Every action happens about a second late.
	await press("stand")
	Sound.play("tap_finger", -8.0, 0.7)
	await tween_to(brandon, "position:y", CellSet.FLOOR_Y, 1.1).finished
	await _feed()
	await _pass_night()
	await _pass_night()
	# A tall shape stops at the low wall. It stays longer than shapes usually stay.
	var shape := tall_shape()
	var v := wall_view(shape, -260)
	await open(v, 0.8)
	Sound.play("step", -14.0, 0.8)
	await tween_to(shape, "position:x", 640.0, 2.8).finished
	await wait(4.2)
	Sound.play("lever", -14.0, 0.8)
	await wait(1.6)
	Sound.play("step", -14.0, 0.8)
	await tween_to(shape, "position:x", 1560.0, 2.8).finished
	await close(v, 0.8)
	await _pass_night()
	# The next lights-on. The blur is thinner. Actions are less late.
	tween_to(GameState, "blur", 0.5, 3.0)
	await wait(2.0)
	await _feed()
	await _something_on_the_floor()
	main.next()


func _feed() -> void:
	var food := Props.feed()
	put(food, Vector2(620, 648), cell)
	appear(food, 0.4)
	await press("feed")
	vanish(food, 0.6)
	Sound.play("tap_finger", -12.0, 0.6)
	await wait(1.0)


func _pass_night() -> void:
	await lights_out()
	await wait(1.2)
	await lights_on()
	await wait(0.8)


func _something_on_the_floor() -> void:
	var shape := tall_shape()
	var v := wall_view(shape, -260)
	await open(v, 0.7)
	await tween_to(shape, "position:x", 620.0, 2.4).finished
	await wait(1.0)
	tween_to(shape, "position:y", shape.position.y + 150, 0.9)
	await wait(1.8)
	tween_to(shape, "position:y", shape.position.y, 0.9)
	await wait(1.2)
	await tween_to(shape, "position:x", 1560.0, 2.4).finished
	# Ochre: the first colour in this part.
	var f := CloseViews.FloorView.new(false)
	f.pencil.show()
	f.hand.position = Vector2(500, 200)
	await open(f, 0.8)
	overlay.remove_child(v)
	v.queue_free()
	await press("pick it up")
	await tween_to(f.hand, "position", Vector2(752, 424), 1.4).finished
	f.hand.closed = true
	await wait(1.0)
	# It leaves a mark on the floor. He makes another mark.
	var marks := [[Vector2(700, 470), Vector2(560, 486)], [Vector2(566, 520), Vector2(700, 528)]]
	for i in 2:
		if i == 1:
			await press("again")
		var m := Sketch.new(840 + i)
		m.line(marks[i][0], marks[i][1], Pen.INK, {"neat": true, "w": 0.8})
		m.reveal = 0.0
		f.marks.add_child(m)
		stroke_sound()
		tween_to(m, "reveal", 1.0, 0.6)
		tween_to(f.pencil, "position", marks[i][1] + Vector2(46, -18), 0.6)
		await tween_to(f.hand, "position", marks[i][1] + Vector2(70, -30), 0.6).finished
		await wait(1.0)
	await main.say("▒▒▒▒.")
