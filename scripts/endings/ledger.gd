extends StoryScene
## Ledger: he refused to sign. The column runs down to nothing.

func build() -> void:
	GameState.wobble = 0.0


func _process(_delta: float) -> void:
	GameState.wobble = 0.0


func run() -> void:
	var slip := Slip.new(Vector2(680, 304), false, 30)
	slip.position = Vector2(640, 208)
	add_child(slip)
	await wait(1.0)
	await main.typed(slip.print_line("Still asleep ... 2,800"))
	await main.typed(slip.print_line("Transfers ... 0"), 1.0)
	await main.typed(slip.print_line("Rations ... 6 weeks"), 1.6)
	await main.typed(slip.print_line("Rations ... 1 week"), 1.8)
	await main.typed(slip.print_line("Rations ... 0"), 1.4)
	await main.typed(slip.print_line("Unfilled ration cards ... 2,100"), 2.4)
	await main.fade_out(1.2)
	slip.queue_free()
	# The stamp taps stop. A room of dark consoles. A cold cup.
	for c: Array in [[Vector2(-40, 20), 0.42], [Vector2(420, 0), 0.42], [Vector2(880, 24), 0.42], [Vector2(230, 190), 0.72]]:
		var con := ConsoleView.new(["RATIONS", "LABOUR", "TIME"], true, false)
		con.powered = false
		con.position = c[0]
		con.scale = Vector2(c[1], c[1])
		con.modulate = Color(0.6, 0.6, 0.62) if c[1] > 0.5 else Color(0.36, 0.36, 0.4)
		world.add_child(con)
	put(Props.hot_cup(0.8), Vector2(860, 276))
	await main.fade_in(2.4)
	await wait(3.0)
	await main.roll_credits().finished
	main.allow_restart()
