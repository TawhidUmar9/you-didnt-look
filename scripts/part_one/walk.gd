extends StoryScene
## Scene 1.3: forty steps, door to gate.

const GATE_STOP := OutsideSet.GATE_X - 70.0
const START := 330.0
const THOUGHTS := {
	2: "Her pencil's digging into your ribs.",
	3: "What if they find the pencil? They'll ask whose it is. There's only one house here with pencils in it.",
	4: "Three pages. She'd use that up before breakfast.",
	5: "Brandon. Where did you get that from?",
	6: "I left her drawing on the table.",
	7: "I nearly said goodbye to her.",
	8: "I can see the gap from here.",
	12: "I'll check on them before rounds.",
}

var him: Puppet
var walker: Walker
var _beat := 1


func build() -> void:
	_beat = GameState.beat()
	world.add_child(OutsideSet.new())
	him = Puppet.new("player", 0.52)
	him.use_guilt = true
	him.legs = true
	him.pocket_pencil = GameState.has_pencil
	him.facing = 0.6
	# After the first day the walk starts further along.
	var first := _beat == 1 and GameState.refusals == 0
	put(him, Vector2(START if first else 1060.0, OutsideSet.GROUND + 18))
	walker = Walker.new(him, 200, GATE_STOP + 20)
	walker.stride = (GATE_STOP - START) / 40.0      # door to gate is forty steps
	add_child(walker)
	_follow()


func _process(_delta: float) -> void:
	_follow()


func _follow() -> void:
	world.position.x = -clampf(him.position.x - 520.0, -20.0, OutsideSet.WIDTH - 1280.0)


func run() -> void:
	Sound.loop("wind", -10.0)
	walker.enabled = true
	want = {"type": "walk", "x": GATE_STOP, "at": him.position.x}
	main.set_prompt("←  →   walk")
	if GameState.day == 1:
		main.mutter("Forty steps from the door to the gate. You counted once.")
	elif THOUGHTS.has(_beat):
		main.mutter(THOUGHTS[_beat])
	else:
		main.mutter("You could walk this with your eyes shut.")
	await walk_to(walker, GATE_STOP, "←  →   walk")
	walker.enabled = false
	while main.caption.is_typing():
		await get_tree().process_frame
	await wait(0.9)
	main.next()
