extends CellScene
## Scene 3.5, day 5 and night 5: the same meeting as in part one, from his side.

const HOUSE_PAGE := ["window", "curve", "house", "door", "plate", "lit"]

const FACE := 1.2


func build() -> void:
	setup(true)
	cell.pencil_marks.show()
	cell.pencil_marks.finish()
	cell.pages.show()


func run() -> void:
	await wait(1.0)
	# It is no longer only a shape. It has a face.
	var him := Puppet.new("player", FACE)
	him.blinks = true
	var v := wall_view(him, 640)
	v.lean(him)
	him.as_silhouette()
	await open(v, 0.7)
	await wait(1.2)
	var face := Puppet.new("player", FACE)
	v.put(face, him.position)
	v.move_child(face, him.get_index() + 1)
	await _fade(face, 1.4)
	him.hide()
	await wait(0.6)
	await press("hold out the page")
	var meet := CloseViews.MeetView.new(CloseViews.MeetView.FROM_INSIDE)
	await open(meet, 0.6)
	await wait(1.8)
	var p := CloseViews.PageView.new(HOUSE_PAGE)
	await open(p, 0.5)
	await wait(1.6)
	await close(p, 0.5)
	overlay.remove_child(meet)
	meet.queue_free()
	# He looks at the page, up at the slit, and back. His face changes.
	face.look(Vector2(-12, 10), 0.03, 0.5)
	await wait(1.0)
	face.look(Vector2(14, -14), -0.06, 0.7)
	await wait(1.4)
	face.look(Vector2(-12, 10), 0.03, 0.6)
	await wait(0.9)
	face.soften(0.85)
	face.look(Vector2.ZERO, 0.0, 0.4)
	await wait(1.6)
	await face.arm(Puppet.RIGHT, Vector2(4, -112), 0.6).finished
	await main.speak("Mine.", Vector2(640, 24))
	await face.arm_rest(Puppet.RIGHT, 0.4).finished
	await main.speak("Knock.", Vector2(640, 24))
	face.soften(0.0)
	await main.say("Mine. Knock.")
	var f := CloseViews.FloorView.new(false)
	f.hand.position = Vector2(640, 400)
	await open(f)
	await call_out(f.hand)
	await wait(0.8)
	await close(f)
	# The face smiles again.
	face.soften(0.65)
	face.look(Vector2(0, 5), 0.02, 0.3)
	await wait(1.4)
	# A hand to his own chest.
	var c := CloseViews.View.new()
	var boy := Puppet.new("brandon", 1.6)
	boy.breath = Puppet.Breath.HELD
	c.put(boy, Vector2(640, 610))
	await open(c)
	await boy.arm(Puppet.LEFT, Vector2(-3, -104), 1.0).finished
	boy.murmur(2, 0.5)
	await main.speak("...Bran. Don.", Vector2(640, 30), {"cps": 1.6})
	await main.say("Brandon.")
	await boy.arm(Puppet.LEFT, Vector2(-92, -124), 0.85).finished
	await wait(2.4)
	await close(c)
	# The scientist looks up at the lens. He does not answer.
	face.soften(0.0)
	face.look(Vector2(20, -16), -0.08, 0.6)
	await wait(2.6)
	await _who_is_he()
	face.look(Vector2(0, 5), 0.02, 0.6)
	await main.say("Mine.", "", {"hold": 2.8})
	await wait(0.6)
	await close(v)
	await _night()
	main.next()


## A hand on your own chest, and then your name: that is how he has just done it.
## So he looks for the one thing the tall one said with a hand on his chest.
func _who_is_he() -> void:
	var mind := MindView.new()
	mind.add("me", ["me"], 440.0)
	mind.add("him", ["tall"], 840.0)
	# There is no cover in here.
	tween_to(GameState, "cover", 0.0, 0.9)
	Sound.loop("crowd", -26.0, 0.9)
	await open(mind, 0.9)
	await mind.draw("me")
	await main.typed(mind.word("me", "Brandon."), 0.7)
	await mind.draw("him")
	await main.typed(mind.word("him", MindView.SMUDGE), 1.7)
	# He remembers. The hand goes up.
	mind.undo("him")
	mind.add("hand", ["tall_hand"], 840.0)
	await mind.draw("hand", 0, 0.4)
	await wait(0.8)
	await main.typed(mind.word("him", "Mine."), 2.6)
	tween_to(GameState, "cover", 1.0, 0.7)
	Sound.loop("crowd", -11.0, 0.9)
	await close(mind, 0.7)


func _fade(n: Node2D, sec: float) -> void:
	n.modulate.a = 0.0
	await tween_to(n, "modulate:a", 1.0, sec).finished


func _night() -> void:
	await lights_out()
	cover_up(0.26)
	await wait(1.2)
	await go_and_press(walker, GAP_X, "reach")
	var gap := CloseViews.GapView.new()
	gap.open_drip()
	await open(gap)
	await his_hand_in(gap)
	await tap_floor(2, gap.his)
	await main.say("Knock.")
	await wait(3.0)    # the hand in the gap does not answer
	await close(gap)
