extends LedgerRoom
## Scene 2.1: the problem, as he sees it. Numbers. He looks away, and looks again.

const LINES := [
	["Awake", "900"], ["Sleepers", "4,000"], ["Seed stores", "intact"],
	["Animal embryo stores", "failed"], ["Rations", "14 months"], ["First harvest", "26 months"],
]


func _init() -> void:
	fades_in = false


func run() -> void:
	await main.card("A hundred and fifty years earlier")
	await main.fade_in()
	await main.say("The ship is down. I kept the ration book all the way from Earth.")
	await main.say("Nine hundred of us are awake. The rest are still asleep.")
	await open_sheet(Vector2(740, 358))
	await _read()
	await wait(0.6)
	vanish(sheet, 0.4)
	await wait(0.6)
	await drink()
	# Nothing on it has changed.
	appear(sheet, 0.4)
	await wait(1.8)
	await ledger([row("Shortfall", "12 months")])
	await main.say("Food for fourteen months. First harvest in twenty-six.")
	await main.say("That's a year with nothing to eat. A whole year.")
	await main.say("The sleepers don't eat. That's the only reason we could bring so many.")
	main.next()


func _read() -> void:
	await ledger([row("Ship's ration accountant", "Landing + 1 day")], 0.5)
	for l: Array in LINES:
		await ledger([row(l[0], l[1])], 0.2)
