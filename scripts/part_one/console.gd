extends StoryScene
## Scene 1.4 and every shift after it: three needles, one slip.
## From day 7 the slip asks questions. On day 12 the inspector is already there.
## Days 1 to 3 and 6 are the job as it is. On the others something is off: row C
## will not stay asleep (4, and worse on 7), or there is nothing left to turn (5, 8).

const REASONS := ["VALVE FAULT", "RECALIBRATION", "LEAVE BLANK"]
const FOUND := ["none found.", "none ordered."]
## Transferred from rows A, B and C, by day. Row C is his row. It stays at none
## until the day after he gives one of them a name.
const SLIPS := {1: [2, 1, 0], 2: [3, 1, 0], 3: [1, 2, 0], 4: [2, 2, 0], 5: [2, 1, 1], 6: [4, 2, 1]}
const SLIPPING := {4: 0.035, 7: 0.07}
const SLIP_UP := Vector2(640, 300)

var console: ConsoleView
var slip: Slip
var _beat := 1
var _first := true


func build() -> void:
	_beat = GameState.beat()
	_first = _beat == 1 and GameState.refusals == 0
	console = ConsoleView.new()
	if not _first:
		# A shorter shift: the knobs are nearly where he left them.
		console.set_values([0.47, 0.52, 0.55] as Array[float])
	if _beat > 2:
		console.set_values([0.62, 0.36, 0.5] as Array[float])
	if SLIPPING.has(_beat):
		console.set_values([0.42, 0.36, 0.66] as Array[float])
		console.slipping = SLIPPING[_beat]
	elif _beat == 5:
		console.set_values([0.63, 0.36, 0.7] as Array[float])
	world.add_child(console)


func run() -> void:
	Sound.loop("hum", -16.0)
	if _beat == 12:
		await _suspended()
	else:
		if _beat == 5:
			await wait(0.9)
			await main.say("All green already. You haven't touched it.")
		elif _beat == 8:
			await wait(0.6)
			main.mutter("It starts asking before I've sat down.")
		else:
			await _turn_knobs()
		if _beat >= 7:
			await _question()
		else:
			await _slip()
	main.next()


## No instructions are given.
func _turn_knobs() -> void:
	await wait(0.7 if _first else 0.3)
	if _first:
		main.mutter("Row A, row B, row C. How much each row is given, to keep it calm. Get them all into the green.")
	elif _beat == 4:
		main.mutter("Row C won't stay asleep.")
	elif _beat == 7:
		main.mutter("Row C again. It's slipping faster.")
	console.live = true
	want = {"type": "knobs", "console": console}
	await console.all_green
	want = {}
	Sound.play("lamp", -14.0)
	await wait(0.3)
	if _first:
		await main.say("All green. That's it. That's the whole job.")


func _print_slip(size: Vector2) -> void:
	slip = Slip.new(size)
	slip.position = Vector2(640, 512)
	slip.scale = Vector2(0.5, 0.05)
	world.add_child(slip)
	Sound.play("printer", -8.0)
	await tween_to(slip, "scale", Vector2(0.5, 0.35), 0.9).finished
	var tw := create_tween().set_parallel().set_trans(Tween.TRANS_SINE)
	tw.tween_property(slip, "scale", Vector2.ONE, 0.6)
	tw.tween_property(slip, "position", SLIP_UP, 0.6)
	Sound.play("paper", -16.0)
	await tw.finished


func _slip() -> void:
	await _print_slip(Vector2(700, 178))
	await main.typed(slip.print_line("Row A: %d transferred. Row B: %d. Row C: %d." % SLIPS[_beat]))
	if _beat == 5:
		await wait(0.8)
		await main.say("One. From your row.")
	await main.typed(slip.print_line("Initial here."), 0.2)
	await press("Initial")
	Sound.play("scribble", -8.0)
	slip.initial(Vector2(-70, 54))
	await wait(0.7)
	match _beat:
		1:
			await main.say("Three today. Sign it and move on.")
			await main.typed(slip.print_line("Inspection due: Row C."), 1.4)
		4:
			await main.say("Four. Sign it and move on.")
		6:
			await main.typed(slip.print_line("Inspector assigned: Row C."), 1.6)


func _question() -> void:
	await _print_slip(Vector2(720, 178))
	if _beat == 7:
		await main.typed(slip.print_line("C-12: flow below standard. Reason?"))
	else:
		await main.typed(slip.print_line("C-11: flow below standard.\nC-12: flow below standard. Reason?"))
	var i: int = await choose(REASONS, Vector2(640, 606))
	if i == 2:
		await wait(1.6)
		main.ending("empty_cell")
		await never
	GameState.set("excuse_%d" % _beat, i)
	await main.typed(slip.print_line(REASONS[i]), 0.6)
	GameState.add_guilt(GameState.LOG_RISK)
	var answer: String = ["Valve fault.", "Recalibration."][i]
	if _beat == 7:
		await main.say(answer)
	else:
		await main.say(answer + " Two in the same row.")


# ---- day 12 ----------------------------------------------------------------

func _suspended() -> void:
	console.set_values([0.63, 0.36, 0.7] as Array[float])
	var inspector := Props.inspector(1.35)
	put(inspector, Vector2(900, 640))
	# He is holding the scientist's inspection pad: three stubs where pages were.
	var pad := Props.clipboard(1.35)
	for i in 3:
		pad.line(Vector2(-38 + i * 25, -88), Vector2(-30 + i * 25, -104 + 6 * i), Pen.INK, {"w": 0.6, "neat": true})
	inspector.hold(Puppet.RIGHT, pad, Vector2(-14, -4), -0.06)
	inspector.set_arm(Puppet.RIGHT, Vector2(34, -196))
	inspector.look(Vector2(-10, 5), -0.03, 0.1)
	await wait(1.8)
	slip = Slip.new(Vector2(640, 214))
	slip.position = Vector2(440, 210)
	slip.scale = Vector2(1, 0.1)
	world.add_child(slip)
	Sound.play("printer", -8.0)
	await tween_to(slip, "scale", Vector2.ONE, 0.8).finished
	await main.typed(slip.print_line("Inspection pad: 3 pages missing."), 0.9)
	# His own words, read back to him.
	for day: int in [7, 8]:
		var i: int = GameState.get("excuse_%d" % day)
		await main.typed(slip.print_line("Day %d. %s: %s" % [day + GameState.refusals, REASONS[i], FOUND[i]]), 0.9)
	await main.typed(slip.print_line("Leave of absence. Six months."), 1.4)
	await main.speak("Go home. We all do what we have to.", Vector2(900, 118))
	await main.say("I never got to the row.")
