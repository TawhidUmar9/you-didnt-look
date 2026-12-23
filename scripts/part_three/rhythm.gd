extends CellScene
## Scene 3.6, days 6 and 7: she answers with his two taps.

func build() -> void:
	setup(true)
	cell.pencil_marks.show()
	cell.pencil_marks.finish()
	cell.pages.show()


func run() -> void:
	# Same quiet pause at the wall as day six, seen from inside.
	await wait(0.8)
	var v := CloseViews.EyeLevelView.new()
	await open(v, 0.7)
	v.meet()
	await wait(2.6)
	# In part one this is where the other one thinks "Brandon."
	await main.say("Mine.")
	await wait(0.6)
	await close(v, 0.7)
	await lights_out()
	cover_up(0.38)
	await wait(1.6)
	await two_taps(null, -4.0)
	await wait(1.0)
	await two_taps(null, -4.0)
	await wait(0.8)
	await main.say("Knock.")
	# He holds his breath.
	brandon.breath = Puppet.Breath.HELD
	brandon.look(Vector2(-16, 4), -0.08, 0.5)
	Sound.loop("crowd", -16.0, 0.5)
	await wait(3.2)
	brandon.breath = Puppet.Breath.OWN
	Sound.loop("crowd", -11.0, 1.0)
	await lights_on()
	await _he_looks_away()
	main.next()


## At her tube, at the drop. At Brandon. Then away, and on.
func _he_looks_away() -> void:
	var him := Puppet.new("player", 1.2)
	him.shake = 1.5
	var v := wall_view(him, 520)
	v.lean(him)
	await open(v)
	him.look(Vector2(-22, 6), -0.10, 0.7)
	await wait(1.6)
	var gap := CloseViews.GapView.new()
	gap.his.hide()
	gap.open_drip()
	await open(gap, 0.4)
	await wait(2.2)
	await close(gap, 0.4)
	him.look(Vector2(8, 4), 0.04, 0.7)
	await wait(2.0)
	him.look(Vector2(26, -2), 0.02, 0.6)
	await wait(0.9)
	him.walking = true
	Sound.play("step", -14.0)
	await tween_to(him, "position:x", 1560.0, 2.6).finished
	await close(v)
