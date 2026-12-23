extends CellScene
## Asleep: he did not prick his own tube, and the drug took everything back. Two
## taps in the gap, and nobody to answer them. No knock on the door.

func build() -> void:
	setup(true)
	brandon.breath = Puppet.Breath.HERD
	cell.pencil_marks.show()
	cell.pencil_marks.finish()
	cell.pages.show()


func run() -> void:
	await _he_forgets()
	await _she_calls()
	await _no_knock()
	await main.roll_credits().finished
	main.allow_restart(true)


## Inside his head. The moon goes, then the tall one, then his own name.
func _he_forgets() -> void:
	GameState.cover = 0.0
	GameState.blur = 0.55
	var mind := MindView.new()
	mind.add("moon", ["window", "curve"], 260.0, 0.85, 460.0)
	mind.add("him", ["tall"], 640.0, 0.85)
	mind.add("me", ["me"], 1010.0, 0.85)
	for thing: Array in [["moon", "That."], ["him", "Mine."], ["me", "Brandon."]]:
		mind.draw_at_once(thing[0])
		mind.word(thing[0], thing[1], true).complete()
	overlay.add_child(mind)
	Sound.loop("crowd", -20.0, 2.0)
	await wait(3.4)
	for id: String in ["moon", "him"]:
		mind.word(id, MindView.SMUDGE)
		await wait(1.1)
		mind.rub_out(id)
		await wait(1.5)
	await wait(0.8)
	await main.typed(mind.word("me", "Bran▒▒▒."), 0.9)
	await main.typed(mind.word("me", "▒▒▒▒▒▒▒."), 1.2)
	mind.rub_out("me", 2.6)
	tween_to(GameState, "blur", 0.9, 2.6)
	tween_to(GameState, "cover", 1.0, 2.6)
	Sound.loop("crowd", -9.0, 3.0)
	await wait(3.4)
	await close(mind, 1.2)


func _she_calls() -> void:
	await wait(2.6)
	await lights_out()
	await wait(2.2)
	await two_taps(null, -4.0)
	await wait(2.6)
	var gap := CloseViews.GapView.new()
	gap.open_drip()
	await open(gap, 0.8)
	await wait(1.2)
	await two_taps(gap.hers)
	await wait(3.4)
	await two_taps(gap.hers)
	await wait(4.0)
	await main.fade_out(1.6)
	overlay.remove_child(gap)
	gap.queue_free()


## The last night of part one again. The fork stops in the air. Then it goes on.
func _no_knock() -> void:
	walker.queue_free()
	walker = null
	cell.queue_free()
	GameState.cover = 0.0
	GameState.blur = 0.0
	Sound.stop_all(1.0)
	var room := KitchenSet.new()
	room.empty_her_place(false)
	room.dust()
	room.set_night()
	world.add_child(room)
	Sound.loop("room", -20.0)
	await main.fade_in(1.6)
	await wait(1.4)
	await main.say("I leave the light on.", "pencil")
	await room.cut(1)
	await wait(0.4)
	var up := create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	up.tween_method(room.lift, 0.0, 0.8, 1.2)
	await up.finished
	Sound.stop_all(0.1)
	room.him.blinks = false
	await wait(5.0)     # this is where the two knocks were
	room.him.blinks = true
	Sound.loop("room", -20.0, 1.5)
	up = create_tween()
	up.tween_method(room.lift, 0.8, 1.0, 0.5)
	await up.finished
	await room.swallow()
	await wait(2.4)
