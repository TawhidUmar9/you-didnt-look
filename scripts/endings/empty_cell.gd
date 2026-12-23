extends StoryScene
## Empty cell: he was caught. Then breakfast, exactly as it was the morning before.

func build() -> void:
	world.add_child(RowSet.new(false))


func run() -> void:
	Sound.loop("hum", -16.0)
	Sound.loop("crowd", -18.0)
	await wait(3.0)
	await main.fade_out(0.8)
	for n in world.get_children():
		n.queue_free()
	var cell := CellSet.new()
	cell.pencil_marks.hide()
	world.add_child(cell)
	# Behind the pipe: the pencil, snapped.
	for half: Array in [[2, Vector2(872, 484), 0.35], [1, Vector2(912, 490), -0.5]]:
		var p := Props.pencil(44, half[0])
		p.rotation = half[2]
		put(p, half[1], cell)
	await main.fade_in(0.8)
	await wait(1.6)
	await camera(Vector2(850, 440), 1.9, 3.0).finished
	await wait(2.4)
	var slip := Slip.new(Vector2(700, 130))
	slip.position = Vector2(640, 230)
	add_child(slip)
	appear(slip, 0.4)
	await wait(0.5)
	await main.typed(slip.print_line("Row C: 1 transferred. Initial here."))
	await press("Initial")
	Sound.play("scribble", -8.0)
	slip.initial()
	await wait(0.7)
	await main.say("Sign it and move on.")
	await main.fade_out(1.0)
	slip.queue_free()
	cell.queue_free()
	camera_cut()
	Sound.stop_all(0.6)
	Sound.loop("room", -20.0)
	var room := KitchenSet.new()
	world.add_child(room)
	if GameState.seat_seen:
		room.empty_her_place(false)
		room.dust()
	await main.fade_in(1.2)
	if not GameState.seat_seen:
		await main.speak("You didn't look.", Vector2(KitchenSet.LEFT_X, 172))
		await main.speak("It's very good.", Vector2(KitchenSet.RIGHT_X, 100))
	await main.roll_credits().finished
	main.allow_restart()
