extends LedgerRoom
## Scene 2.3: the real decision. Nothing else works.

var _moved := [0.0, 0.0, 0.0]
var _last: Array[float] = []
var _weeks := 0


func build() -> void:
	super()
	steam.hide()     # the cup is cold
	console.position.y = 110
	cup.position.y = 228
	console.set_values([0.5, 0.5, 0.25] as Array[float])


func run() -> void:
	await wait(0.9)
	await open_sheet(Vector2(740, 210), 10)
	await ledger([row("Month 4: first sowing", "failed"), row("At full rations", "11 weeks"), row("Lab-grown programme", "no yield")], 0.5)
	main.caption_y = main.CAPTION_LOW
	_last = console.values.duplicate()
	_on_turned(0)
	console.turned.connect(_on_turned)
	console.live = true
	want = {"type": "try_knobs", "console": console}
	main.mutter("Start with the portions.")
	var said_rations := false
	var said_labour := false
	# Whatever he turns, the needle stays in the red.
	while true:
		await get_tree().process_frame
		if _moved[0] > 0.12 and not said_rations and not main.caption.is_busy():
			said_rations = true
			main.mutter("Even half portions won't last.")
		elif _moved[1] > 0.12 and not said_labour and not main.caption.is_busy():
			said_labour = true
			main.mutter("How long can they work on that?")
		if said_rations and said_labour and _moved[2] > 0.12 and not main.caption.is_busy():
			break
	want = {}
	console.live = false
	await main.say("We'll run out before we can cut the first stalk.")
	await close_sheet()
	await open_sheet(Vector2(740, 190), 18)
	await ledger([row("Remaining sleepers", "2,800")])
	# The one time anybody writes it down. He takes the word out again.
	var plain := sheet.print_line("Sign: transfer to meat stock. Food to harvest.")
	await main.typed(plain, 1.8)
	plain.strike_out("MEAT", 3.0)
	while plain.is_striking():
		await get_tree().process_frame
	await wait(0.7)
	await main.say("Just \"stock\". Nobody would sign the other word.")
	await ledger(["Refuse: leave asleep. Food for %d weeks." % _weeks])
	await main.say("I gave every one of them a date to wake up.")
	await main.say("If I sign, I cross out all those dates.")
	shadow.show()
	shadow.modulate.a = 0.0
	tween_to(shadow, "modulate:a", 1.0, 1.4)
	await wait(1.6)
	await main.speak("I'm still hungry.", Vector2(1090, 128))
	await wait(0.8)
	await main.speak("I know.", Vector2(560, 650))
	await wait(0.8)
	await main.say("There isn't another way. I've looked for one.")
	await wait(0.8)   # the words are gone before the choice stands in their place
	var i: int = await choose(["SIGN", "REFUSE"], Vector2(640, 664))
	if i == 1:
		main.ending("ledger")
		await never
	Sound.play("stamp_big", 0.0)
	sheet.clear()
	sheet.initial(Vector2(182, 130))
	console.needle = 0.9
	await ledger([row("Stock assigned to rows A, B, C", "2,800"), row("Ration shortfall", "0 weeks")])
	await wait(1.0)
	await main.say("Green.")
	await wait(1.4)
	await main.say("Thank God.")
	main.next()


func _on_turned(i: int) -> void:
	_moved[i] += absf(console.values[i] - _last[i])
	_last = console.values.duplicate()
	var portion := 50 + roundi(50 * console.values[0])
	var hands := 600 + 100 * roundi(12 * console.values[1])
	var hours := 6 + roundi(8 * console.values[2])
	_weeks = floori(11.0 * 100 / portion)
	# Replanting takes 90 weeks less one week per 600 daily hours in the fields.
	var harvest := 90 - roundi(hands * hours / 600.0)
	forecast("PORTION %d%%    %4d HANDS    %2d HR SHIFTS" % [portion, hands, hours], _weeks, harvest, "WEEKS")
