extends StoryScene
## Scene 3.11, the roof: the quietest scene in the game. The moon is whole.
## It goes on for as long as the player leaves the controls alone. Nothing on the
## screen says so: a lamp clicks on somewhere below, and that is the only hint.

const DEAF_SECONDS := 20.0      # nobody should end this by accident

var brandon: Puppet
var ginny: Puppet
var lamps_lit := 0              # the test run waits for the first one

var _t := 0.0
var _lamps: Array[Polygon2D] = []


func build() -> void:
	GameState.cover = 0.0
	var sky := NightSky.new(Vector2(640, 158), 92.0, 470.0)
	world.add_child(sky)
	# Far below: one lit window.
	var house := OutsideSet.build_house(true)
	house.scale = Vector2(0.2, 0.2)
	house.position = Vector2(985, 376)
	world.add_child(house)
	var roof := Sketch.new(881)
	world.add_child(roof)
	roof.fill(PackedVector2Array([Vector2(-60, 566), Vector2(1340, 560), Vector2(1340, 800), Vector2(-60, 800)]))
	brandon = Puppet.new("brandon_eyes", 0.96)
	brandon.legs = true
	put(brandon, Vector2(500, 580))
	ginny = Puppet.new("ginny", 0.96)
	ginny.legs = true
	put(ginny, Vector2(770, 580))
	var edge := Sketch.new(882)
	world.add_child(edge)
	edge.fill_box(Rect2(-60, 572, 1400, 240))
	edge.line(Vector2(-20, 570), Vector2(520, 574))
	edge.line(Vector2(512, 572), Vector2(1300, 566))
	edge.line(Vector2(-20, 604), Vector2(1300, 600), Pen.tone(0.5), {"w": 0.8})
	edge.hatch(Rect2(0, 612, 1280, 110), Pen.tone(0.26), 64.0, 0.6)
	# The lamps on the wall below, seen from above: their light, coming nearer.
	for x: float in [1230.0, 1010.0, 200.0, 640.0]:
		var glow := Polygon2D.new()
		glow.polygon = PackedVector2Array([Vector2(x - 40, 572), Vector2(x + 40, 572), Vector2(x + 190, 330), Vector2(x - 190, 330)])
		glow.vertex_colors = PackedColorArray([Color(1, 1, 1, 0.34), Color(1, 1, 1, 0.34), Color(1, 1, 1, 0.0), Color(1, 1, 1, 0.0)])
		glow.hide()
		world.add_child(glow)
		world.move_child(glow, brandon.get_index())
		_lamps.append(glow)


func _process(delta: float) -> void:
	_t += delta


## Every button is ignored for the first twenty seconds.
func _unhandled_input(e: InputEvent) -> void:
	if _t >= DEAF_SECONDS:
		super(e)


func run() -> void:
	Sound.loop("wind", -25.0, 3.0)
	# The alarm goes on, below them. They stop listening to it, but it never stops.
	Sound.loop("siren_far", -13.0, 3.0)
	ginny.rate = 5.2
	brandon.breath = Puppet.Breath.HELD
	brandon.blinks = false
	ginny.look(Vector2(-10, -8), -0.08, 2.0)
	await wait(2.2)
	# He watches her watching.
	brandon.look(Vector2(14, 0), 0.05, 1.4)
	await wait(5.0)
	# Then both slow down together, and it is not the rhythm of the others.
	brandon.breath = Puppet.Breath.OWN
	brandon.rate = 3.2
	brandon.breathe_with(ginny)
	Sound.loop("siren_far", -22.0, 9.0)
	for r: float in [4.2, 3.2, 2.3, 1.6, 1.35]:
		tween_to(ginny, "rate", r, 1.6)
		await tween_to(brandon, "rate", r, 1.6).finished
		brandon.breathe_with(ginny)
	brandon.blinks = true
	brandon.look(Vector2(10, -8), 0.07, 2.4)
	await wait(2.8)
	Sound.loop("siren_far", -30.0, 6.0)
	await main.speak("All.", Vector2(500, 262), {"hold": 3.2})
	await wait(6.5)
	# Not looking away.
	await main.speak("All.", Vector2(770, 262), {"hold": 3.6})
	await wait(1.6)
	await main.say("All.", "", {"hold": 4.0})
	var cue := create_tween()
	for i in _lamps.size():
		cue.tween_interval(7.0 if i == 0 else 9.0)
		cue.tween_callback(_lamp_on.bind(i))
	await any_button()
	cue.kill()
	# A lamp ends it, with no fade: the light is on them, and then they are running.
	Sound.play("lamp", 0.0)
	for g in _lamps:
		g.show()
		g.modulate.a = 1.0
	brandon.look(Vector2(20, 4), 0.08, 0.12)
	ginny.look(Vector2(16, 4), 0.06, 0.12)
	await wait(0.55)
	main.cut_to()
	Sound.carried.append("siren_far")
	main.next()


func _lamp_on(i: int) -> void:
	lamps_lit = i + 1
	if lamps_lit == _lamps.size():
		Progress.earn("roof")
	# With each lamp it comes back a little.
	Sound.loop("siren_far", -25.0 + 4.0 * i, 3.0)
	Sound.play("lamp", -16.0 + 3.0 * i)
	_lamps[i].show()
	_lamps[i].modulate.a = 0.0
	tween_to(_lamps[i], "modulate:a", 0.35 + 0.15 * i, 0.12)
