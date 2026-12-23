extends StoryScene
## Scene 2.5: the crest holds still while everything around it changes:
## paper, a stamp, a sleeve, a gate, a metal plate beside a door. It takes a
## hundred and fifty years for everybody to stop minding.

const CENTRE := Vector2(640, 330)
const YEARS := [
	"YEAR 1. COMPLAINTS: 212.",
	"YEAR 20. COMPLAINTS: 31.",
	"YEAR 60. COMPLAINTS: 4.",
	"YEAR 110. COMPLAINTS: 1.",
	"YEAR 150. COMPLAINTS: 0.",
]

var _around: Array[Node2D] = []
var _tapping := true


func build() -> void:
	GameState.wobble = 0.0
	for i in 5:
		var s := Sketch.new(820 + i)
		_frame(s, i)
		s.position = CENTRE
		s.visible = i == 0
		world.add_child(s)
		_around.append(s)
	put(Props.crest(0.95), CENTRE)


func _process(_delta: float) -> void:
	GameState.wobble = 0.0


func _frame(s: Sketch, i: int) -> void:
	match i:
		0:   # paper
			s.box(Rect2(-300, -290, 600, 590))
			for k in 4:
				s.line(Vector2(-250, -240 + k * 26), Vector2(230 - k * 60, -242 + k * 26), Pen.tone(0.4), {"w": 0.6})
		1:   # a stamp
			s.ellipse(Vector2.ZERO, Vector2(170, 172))
			s.ellipse(Vector2.ZERO, Vector2(192, 194), Pen.tone(0.8), {"w": 0.8})
			s.sides([Vector2(-60, -196), Vector2(-44, -310), Vector2(44, -312), Vector2(62, -196)], Pen.INK, {}, false)
		2:   # a uniform sleeve
			s.path(Pen.curve([Vector2(-150, -350), Vector2(-190, -120), Vector2(-170, 160), Vector2(-150, 360)]), Pen.INK)
			s.path(Pen.curve([Vector2(150, -350), Vector2(210, -100), Vector2(190, 160), Vector2(160, 360)]), Pen.INK)
			s.line(Vector2(-164, 210), Vector2(186, 206))
			s.line(Vector2(-162, 240), Vector2(182, 238))
		3:   # a gate
			s.sides([Vector2(-330, 370), Vector2(-328, -230), Vector2(332, -234), Vector2(334, 370)], Pen.INK, {}, false)
			s.line(Vector2(0, 118), Vector2(2, 370))
			s.line(Vector2(0, -232), Vector2(1, -112))
			for x: float in [-260.0, 190.0]:
				s.box(Rect2(x, 150, 74, 220), Pen.tone(0.6))
		4:   # a metal plate beside a door
			s.box(Rect2(-128, -146, 260, 300))
			for c: Vector2 in [Vector2(-108, -126), Vector2(112, -126), Vector2(-108, 134), Vector2(112, 134)]:
				s.ellipse(c, Vector2(5, 5), Pen.INK, {"neat": true, "w": 0.6, "rough": 0.3})
			s.line(Vector2(-300, -400), Vector2(-298, 400))
			s.line(Vector2(-324, -400), Vector2(-326, 400), Pen.tone(0.6))


func run() -> void:
	_stamps()
	await wait(1.0)
	main.stamp_line(YEARS[0])
	await wait(2.8)
	for i in range(1, 5):
		_around[i].show()
		_around[i].modulate.a = 0.0
		tween_to(_around[i], "modulate:a", 1.0, 0.45)
		tween_to(_around[i - 1], "modulate:a", 0.0, 0.45)
		main.stamp_line(YEARS[i])
		await wait(2.7)
	_tapping = false
	main.speech.clear()
	await wait(1.4)
	# Then one pencil tap.
	Sound.play("tap_pencil", 0.0)
	await wait(1.6)
	await main.fade_out(0.8)
	for n in world.get_children():
		n.queue_free()
	var outside := OutsideSet.new(true)
	world.add_child(outside)
	# A light is on inside. It is night.
	world.modulate = Color(0.8, 0.8, 0.84)
	world.position = Vector2(150, -20)
	world.scale = Vector2(1.08, 1.08)
	Sound.loop("wind", -14.0)
	await main.fade_in(1.6)
	await wait(4.0)
	main.next()


## Faster and faster.
func _stamps() -> void:
	var gap := 0.62
	while _tapping:
		Sound.play("tap_stamp", -6.0)
		await wait(gap)
		gap = maxf(0.06, gap * 0.955)
