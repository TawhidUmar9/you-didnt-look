extends LedgerRoom
## Scene 2.2: the first step is easy.

const FULL_CREW := 0.9


func run() -> void:
	await wait(0.8)
	await open_sheet(Vector2(740, 184), 14)
	await ledger(["Proposal: wake 1,200 sleepers as labour."])
	console.set_values([0.3, 0.0, 0.25] as Array[float])
	console.only = 1
	console.select(1)
	_on_turned(1)
	console.turned.connect(_on_turned)
	console.live = true
	want = {"type": "raise", "console": console, "to": FULL_CREW}
	main.mutter("Labour first.")
	while console.values[1] < FULL_CREW:
		await get_tree().process_frame
	want = {}
	console.live = false
	await wait(0.6)
	await main.say("If I wake them, I have to feed them.")
	await main.say("Nine months sooner. Eight months of food gone.")
	await main.say("I've bought us a month.")
	await press("Approve waking 1,200")
	Sound.play("stamp_big", -9.0)
	await wait(0.25)
	sheet.initial(Vector2(182, 130))
	await ledger(["Approved. 2,100 awake."], 1.2)
	main.next()


## The ship carries fourteen months of food for the original nine hundred.
func _on_turned(_i: int) -> void:
	var wake := 100 * floori(12 * minf(console.values[1] / FULL_CREW, 1.0))
	var food := floori(900.0 * 14 / (900 + wake))
	var harvest := roundi(26.0 - 9.0 * wake / 1200)
	forecast("WAKE %4d    AWAKE %4d    ASLEEP %4d" % [wake, 900 + wake, 4000 - wake], food, harvest, "MONTHS")
