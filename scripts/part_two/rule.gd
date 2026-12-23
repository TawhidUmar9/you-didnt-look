extends LedgerRoom
## Scene 2.4: he dictates the rules that part one lives under, and draws the crest.

const RULES := [
	"The product is lab-grown.",
	"Stock is kept calm. Dosage by row.",
	"Stock does not look up. Eye covers.",
	"The sick and the unproductive are\ntransferred for care.",
	"Initial each day's transfers by row.",
]


func build() -> void:
	super()
	steam.hide()
	console.needle = 0.9
	console.set_values([0.5, 0.6, 0.5] as Array[float])


func run() -> void:
	await wait(1.0)
	await open_sheet(Vector2(740, 520), 40)
	await ledger(RULES.slice(0, 1), 0.9)
	await main.say("Nothing ever grew in that lab.")
	await main.say("Nobody needs to know what's on their plate.")
	await ledger(RULES.slice(1), 0.9)
	await main.speak("I never wanted this. We do what we have to, to survive.", Vector2(600, 560), {"cps": 3.2})
	await wait(0.6)
	await _draw_crest()
	await main.say("It'll hold. It has to.")
	await close_sheet()
	Sound.play("tap_stamp", -4.0)
	console.powered = false
	await wait(1.4)
	# In the doorway, a small hand takes his.
	world.modulate = Color(0.6, 0.6, 0.62)
	await camera(Vector2(1120, 488), 4.0, 1.8).finished
	var his := Hand.new(Hand.Kind.LEAF, Vector2(-0.35, -1), 260, 0.62)
	put(his, Vector2(1110, 342))
	var small := Hand.new(Hand.Kind.ROUND, Vector2(0.75, 0.9), 260, 0.5)
	small.closed = true
	put(small, Vector2(1236, 620))
	tween_to(his, "position", Vector2(1150, 470), 1.0)
	await tween_to(small, "position", Vector2(1159, 503), 1.5).finished
	await wait(2.5)
	main.next()


## Pencil taps: the only ones in part two.
func _draw_crest() -> void:
	var crest := Props.crest(0.74, Pen.INK, 0.8)
	crest.position = Vector2(0, 392)
	crest.reveal = 0.0
	sheet.add_child(crest)
	var pencil := Props.pencil(110)
	pencil.rotation = 2.3
	sheet.add_child(pencil)
	const TAPS := 12
	for i in TAPS:
		var to := float(i + 1) / TAPS
		Sound.play("tap_pencil", -2.0, randf_range(0.92, 1.08))
		var a := TAU * to - PI / 2
		tween_to(pencil, "position", crest.position + Vector2(cos(a) * 66, sin(a) * 74) + Vector2(38, -42), 0.24)
		await tween_to(crest, "reveal", to, 0.28).finished
		await wait(0.1)
	vanish(pencil, 0.5)
	await wait(1.0)
