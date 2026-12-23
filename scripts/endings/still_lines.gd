extends StoryScene
## Still lines: the third pill. The day shrinks to four pictures. Then two knocks
## that nobody hears. No text.

var _him: Array[Puppet] = []


func build() -> void:
	GameState.numb = 1.0


func run() -> void:
	# Wake, eat, work, sleep. The captions are all smudges, and then they stop.
	var pace := 2.6
	for round_ in 2:
		for picture: Callable in [_wake, _eat, _work, _sleep]:
			_clear()
			picture.call()
			main.cut_in()
			if round_ == 0:
				main.mutter("▒▒▒▒▒. ▒▒▒▒.", "", {"cps": 9.0, "hold": 1.0})
			# His breathing slows until it matches the people in the hall.
			for p in _him:
				p.rate = 1.7 if round_ == 0 else 1.1
				if round_ == 1 and picture == _sleep:
					p.breath = Puppet.Breath.HERD
			await wait(pace)
		pace += 1.0
	Sound.loop("crowd", -16.0, 2.0)
	await wait(5.0)
	Sound.stop("crowd", 2.0)
	await main.fade_out(1.6)
	# Night. His front door, from outside. A small figure stands in the fog.
	_clear()
	var outside := OutsideSet.new(false)
	world.add_child(outside)
	world.modulate = Color(0.75, 0.75, 0.78)
	var small := Puppet.new("ginny", 0.34)
	small.legs = true
	put(small, Vector2(470, OutsideSet.GROUND + 8))
	world.position = Vector2(230, 0)
	var haze := Fog.new()
	haze.density = 2.2
	add_child(haze)
	await main.fade_in(1.6)
	await wait(1.6)
	await tween_to(small, "position:x", 272.0 + 28.0, 3.0).finished
	await main.fade_out(0.6)
	_clear()
	world.position = Vector2.ZERO
	var door := DoorView.new()
	world.add_child(door)
	await main.fade_in(0.6)
	await wait(1.6)
	door.knock()
	await wait(0.35)
	door.knock()
	await wait(3.0)
	# Inside, nothing moves.
	main.cut_to()
	_clear()
	_sleep()
	for p in _him:
		p.breath = Puppet.Breath.HERD
		p.blinks = false
	haze.queue_free()
	await wait(0.3)
	main.cut_in()
	await wait(6.0)
	await main.fade_out(4.0)
	await wait(4.0)
	main.allow_restart()


func _clear() -> void:
	_him.clear()
	for n in world.get_children():
		n.queue_free()


func _wake() -> void:
	var s := Sprite2D.new()
	s.texture = load("res://art/bathroom.png")
	s.scale = Vector2(1.3, 1.3)
	put(s, Vector2(640, 320))


func _eat() -> void:
	var room := KitchenSet.new()
	room.empty_her_place(false)
	world.add_child(room)
	_him.append(room.him)


func _work() -> void:
	world.add_child(ConsoleView.new())


## A bed, a dark window, and him under a blanket.
func _sleep() -> void:
	var s := Sketch.new(931)
	var him := Puppet.new("player", 0.9)
	him.asleep = true
	him.position = Vector2(600, 640)
	world.add_child(him)
	_him.append(him)
	world.add_child(s)
	s.box(Rect2(850, 110, 190, 160), Pen.tone(0.6))
	s.fill_box(Rect2(330, 470, 640, 180))
	s.path(Pen.curve([Vector2(330, 500), Vector2(480, 462), Vector2(640, 474), Vector2(820, 458), Vector2(970, 498)]), Pen.INK, {"neat": true})
	s.line(Vector2(330, 498), Vector2(328, 646))
	s.line(Vector2(970, 496), Vector2(974, 646))
	s.line(Vector2(326, 646), Vector2(976, 648))
	s.line(Vector2(-20, 690), Vector2(1300, 694), Pen.tone(0.6))
