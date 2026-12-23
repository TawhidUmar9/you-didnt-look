class_name CloseViews
## Full-screen close pictures used by parts one and three. Each is a Node2D the
## size of the screen, on its own paper, so it can be shown over any scene.


class View extends Node2D:
	func _init() -> void:
		z_index = 5          # over any arm that lies on a table behind it
		var paper := ColorRect.new()
		paper.color = Pen.PAPER
		paper.position = Vector2(-80, -80)
		paper.size = Vector2(1440, 880)
		paper.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(paper)

	func put(n: Node2D, at: Vector2) -> Node2D:
		n.position = at
		add_child(n)
		return n


## The bathroom mirror, as wide as the screen, and his face in it.
class MirrorView extends View:
	const GLASS := Rect2(96, 26, 1088, 560)

	var him: Puppet
	var _behind: Puppet          # somebody who is not there
	var _beat := 1

	func _init(beat := 1) -> void:
		super()
		_beat = beat
		var shine := Sketch.new(651)
		add_child(shine)
		for i in 3:
			shine.line(Vector2(190 + i * 34, 250 - i * 6), Vector2(330 + i * 26, 84 + i * 10), Pen.tone(0.36), {"w": 0.8})
		if beat == 3:
			_behind = Puppet.new("daughter", 1.5)
			_behind.as_silhouette()
			put(_behind, Vector2(930, 760))
		him = Puppet.new("player", 2.05)
		him.use_guilt = true
		put(him, Vector2(640, 890))
		if GameState.pills > 0:
			him.breath = Puppet.Breath.HERD
		# He comes to the mirror with his eyes on the sink.
		him.look(Vector2(0, 22), 0.0, 0.01)
		# Everything outside the glass, and the frame around it.
		var frame := Sketch.new(652)
		add_child(frame)
		frame.fill_box(Rect2(-60, GLASS.end.y, 1400, 260))
		frame.fill_box(Rect2(-60, -60, 1400, 60 + GLASS.position.y))
		frame.fill_box(Rect2(-60, -60, 60 + GLASS.position.x, 900))
		frame.fill_box(Rect2(GLASS.end.x, -60, 200, 900))
		frame.box(GLASS)
		frame.box(GLASS.grow(15), Pen.tone(0.8), {"w": 0.8})

	func meet_his_eyes() -> void:
		if GameState.seat_seen and GameState.pills == 0:
			# He tries, and cannot.
			him.look(Vector2(4, 4), 0.0, 0.9)
			await get_tree().create_timer(1.5, false).timeout
			him.look(Vector2(-22, 18), -0.05, 0.7)
			return
		him.look(Vector2.ZERO, 0.0, 1.0)
		if _behind:
			await get_tree().create_timer(1.3, false).timeout
			him.look(Vector2(16, -2), 0.04, 0.35)
			create_tween().tween_property(_behind, "modulate:a", 0.0, 0.25)
			await get_tree().create_timer(1.6, false).timeout
			him.look(Vector2.ZERO, 0.0, 0.8)


## The floor just inside the low wall of C-12: a hand, and what is left there.
class FloorView extends View:
	var hand: Hand
	var lens: Lens
	var pencil: Sketch
	var marks: Sketch

	func _init(with_lens := true) -> void:
		super()
		var s := Sketch.new(601)
		add_child(s)
		s.line(Vector2(60, 132), Vector2(1226, 128))
		for i in 6:
			var y := 190.0 + i * i * 9.0 + i * 38.0
			s.line(Vector2(80 - i * 12, y), Vector2(1200 + i * 12, y + 4), Pen.tone(0.42), {"w": 0.6})
		for i in 9:
			s.line(Vector2(250 + i * 98, 136), Vector2(-60 + i * 176, 560), Pen.tone(0.42), {"w": 0.6})
		marks = Sketch.new(602)
		add_child(marks)
		pencil = Props.pencil(118)
		pencil.position = Vector2(760, 430)
		pencil.rotation = -0.22
		pencil.hide()
		add_child(pencil)
		hand = Hand.new(Hand.Kind.ROUND, Vector2(-0.35, -1), 520, 1.5)
		put(hand, Vector2(560, 360))
		# The low wall, seen from the hall side.
		var wall := Sketch.new(603)
		add_child(wall)
		wall.fill_box(Rect2(-40, 566, 1360, 200))
		wall.line(Vector2(-20, 566), Vector2(1300, 562))
		wall.hatch(Rect2(-10, 574, 1300, 150), Pen.tone(0.6), 52.0, 0.5)
		if with_lens:
			lens = Lens.new(Vector2(0, 410), 700, 330)
			put(lens, Vector2(640, 40))


## The gap in the dividing wall, at floor level. Her side is on the left.
class GapView extends View:
	const FLOOR := 520.0
	const HER_REST := Vector2(420, 498)
	const HIS_REST := Vector2(850, 502)

	var hers: Hand
	var his: Hand
	var tube: Sketch
	var drop: Node2D
	var _wall: Sketch
	var _dripping := false

	func _init() -> void:
		super()
		var s := Sketch.new(611)
		add_child(s)
		s.line(Vector2(-20, FLOOR + 24), Vector2(1300, FLOOR + 28))
		for i in 3:
			s.line(Vector2(-20, FLOOR + 64 + i * 52), Vector2(1300, FLOOR + 68 + i * 52), Pen.tone(0.36), {"w": 0.6})
		for i in 11:
			s.line(Vector2(60 + i * 120, FLOOR + 28), Vector2(-40 + i * 142, 760), Pen.tone(0.36), {"w": 0.6})
		tube = Sketch.new(612)
		add_child(tube)
		tube.path(Pen.curve([Vector2(470, -20), Vector2(500, 160), Vector2(520, 300), Vector2(500, 380), Vector2(440, 440)]), Pen.tone(0.85), {"neat": true, "w": 0.7})
		drop = Node2D.new()
		drop.draw.connect(func():
			drop.draw_colored_polygon(PackedVector2Array([Vector2(0, -13), Vector2(6, 0), Vector2(4, 6), Vector2(0, 8), Vector2(-4, 6), Vector2(-6, 0)]), Pen.INK))
		drop.hide()
		put(drop, Vector2(518, 300))
		hers = Hand.new(Hand.Kind.ROUND, Vector2(-1, -0.08), 620, 1.25, 7)
		hers.tag = true
		put(hers, HER_REST)
		his = Hand.new(Hand.Kind.ROUND, Vector2(1, -0.10), 720, 1.25, 9)
		his.tag = true
		put(his, HIS_REST + Vector2(560, 0))
		_wall = Sketch.new(613)
		add_child(_wall)
		_wall.fill_box(Rect2(596, -40, 96, 400))
		_wall.line(Vector2(596, -20), Vector2(598, 362))
		_wall.line(Vector2(692, -20), Vector2(690, 364))
		_wall.line(Vector2(594, 362), Vector2(694, 360))
		_wall.hatch(Rect2(602, 0, 84, 350), Pen.tone(0.5), 40.0, 0.5, {"w": 0.8})

	## Something that passes through the gap: over the hands' side, under the wall.
	func put_through(n: Node2D, from: Vector2, under_hands := true) -> Node2D:
		put(n, from)
		move_child(n, hers.get_index() if under_hands else _wall.get_index())
		return n

	## One drop forms, and falls. Then again, slowly, for as long as it is open.
	func open_drip(repeat := true) -> void:
		_dripping = repeat
		drop.show()
		_fall()

	func _fall() -> void:
		drop.position = Vector2(520, 306)
		drop.scale = Vector2(0.1, 0.1)
		var tw := create_tween()
		tw.tween_property(drop, "scale", Vector2.ONE, 1.6)
		tw.tween_interval(0.5)
		tw.tween_property(drop, "position:y", FLOOR + 10, 0.42).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
		tw.tween_callback(Sound.play.bind("drip", -16.0, 0.8))
		tw.tween_property(drop, "scale", Vector2(1.4, 0.1), 0.08)
		if _dripping:
			tw.tween_interval(2.5)
			tw.tween_callback(_fall)
		else:
			tw.tween_callback(drop.hide)


## Over the low front wall, from inside C-12, toward the hall.
class WallView extends View:
	const TOP := 452.0

	func _init() -> void:
		super()

	## Somebody standing on the other side.
	func stand(figure: Node2D, x := 660.0) -> void:
		put(figure, Vector2(x, TOP + 60))
		move_child(figure, 1)

	## He leans on the wall, so that his face is below the shadow of the eye cover.
	static func lean(p: Puppet) -> void:
		p.position.y = TOP - 14 + p.shoulder_height()

	func build_wall() -> void:
		var wall := Sketch.new(621)
		add_child(wall)
		wall.fill_box(Rect2(-40, TOP, 1360, 340))
		wall.line(Vector2(-20, TOP + 4), Vector2(640, TOP - 2))
		wall.line(Vector2(630, TOP - 1), Vector2(1300, TOP + 3))
		wall.hatch(Rect2(0, TOP + 10, 1280, 270), Pen.INK, 62.0, 0.5)


## The author's sketch "player meets Brandon": a page held out over the low wall.
class MeetView extends View:
	const WALL := 436.0
	const FROM_INSIDE := 130.0      # lower, to clear the shadow of the eye cover

	var him: Puppet
	var hand: Hand
	var page: Page

	func _init(drop := 0.0) -> void:
		super()
		var top := WALL + drop
		var back := Sketch.new(630)
		add_child(back)
		back.line(Vector2(1120, -20), Vector2(1124, top), Pen.tone(0.3))
		him = Puppet.new("player", 1.12)
		him.use_guilt = true
		him.pocket_pencil = GameState.has_pencil
		put(him, Vector2(850, top + 44))
		him.look(Vector2(-12, 9), -0.03, 0.01)
		var wall := Sketch.new(631)
		add_child(wall)
		wall.fill_box(Rect2(-40, top, 1360, 420))
		wall.line(Vector2(-20, top + 3), Vector2(650, top - 2))
		wall.line(Vector2(640, top - 1), Vector2(1300, top + 2))
		wall.hatch(Rect2(0, top + 12, 1280, 280), Pen.tone(0.6), 62.0, 0.5)
		page = Page.new(["window", "curve", "house", "door", "plate", "lit"])
		page.scale = Vector2(0.44, 0.44)
		page.rotation = 0.09
		put(page, Vector2(470, top - 150))
		hand = Hand.new(Hand.Kind.ROUND, Vector2(-0.55, 1), 640, 1.05, 9)
		hand.tag = true
		hand.closed = true
		put(hand, Vector2(400, top - 52))


## C-11 from over the wall, from the author's sketch "Brandon meets Ginny".
class GinnyView extends View:
	const K := 1.66
	const OFF := Vector2(110, 40)
	const WALL_Y := 250.0

	var covered: Puppet          # cover on, as everybody sees her
	var ginny: Puppet            # cover off
	var brandon: Puppet
	var _machine: Sketch

	func _init() -> void:
		super()
		var s := Sketch.new(640)
		add_child(s)
		s.line(at(88, -30), at(90, 252), Pen.tone(0.8))
		s.line(at(464, -30), at(462, 252), Pen.tone(0.8))
		put(Props.dosage_machine(1.3), at(142, 254))
		_machine = Props.dosage_machine(1.3)
		put(_machine, at(520, 254))
		covered = Puppet.new("ginny_covered", 1.55)
		covered.breath = Puppet.Breath.HERD
		put(covered, at(304, 256))
		ginny = Puppet.new("ginny", 1.55)
		ginny.rate = 2.0
		ginny.hide()
		put(ginny, at(304, 258))
		# The low wall in front of them, hatched like the author's.
		var wall := Sketch.new(641)
		add_child(wall)
		wall.fill_box(Rect2(-40, OFF.y + (WALL_Y + 4) * K, 1400, 340))
		wall.line(Vector2(-20, OFF.y + 254 * K), Vector2(660, OFF.y + 250 * K))
		wall.line(Vector2(650, OFF.y + 250 * K), Vector2(1300, OFF.y + 246 * K))
		wall.hatch(Rect2(0, OFF.y + 262 * K, 1280, 260), Pen.tone(0.8), 60.0, 0.5)

	static func at(x: float, y: float) -> Vector2:
		return OFF + Vector2(x, y) * K

	func add_brandon(cover_on := true) -> Puppet:
		_machine.hide()
		brandon = Puppet.new("brandon" if cover_on else "brandon_eyes", 1.3)
		put(brandon, Vector2(1080, OFF.y + 262 * K))
		move_child(brandon, ginny.get_index() + 1)
		return brandon

	## She takes her own cover off, with both hands.
	func lift_her_cover() -> void:
		ginny.position = covered.position
		ginny.set_art("ginny_covered")
		covered.hide()
		ginny.show()
		ginny.hands_to_band()
		await get_tree().create_timer(0.4, false).timeout
		ginny.set_art("ginny")


## Seen across the low wall. He stops checking the tag and meets the boy at eye level.
class EyeLevelView extends View:
	var him: Puppet
	var boy: Puppet

	func _init(cover_on := true) -> void:
		super()
		var s := Sketch.new(651)
		add_child(s)
		s.line(Vector2(290, -20), Vector2(294, 602), Pen.tone(0.3))
		s.line(Vector2(980, -20), Vector2(978, 600), Pen.tone(0.3))
		him = Puppet.new("player", 1.08)
		him.rate = 1.2
		him.pocket_pencil = GameState.has_pencil
		put(him, Vector2(462, 574))
		boy = Puppet.new("brandon" if cover_on else "brandon_eyes", 1.28)
		boy.rate = 1.5
		put(boy, Vector2(806, 536))
		var wall := Sketch.new(652)
		add_child(wall)
		wall.fill_box(Rect2(-20, 444, 1320, 310))
		wall.line(Vector2(-20, 444), Vector2(1300, 444))
		wall.hatch(Rect2(0, 456, 1280, 266), Pen.tone(0.38), 62.0, 0.54)

	func meet() -> void:
		him.look(Vector2(8, 2), 0.045, 1.6)
		boy.look(Vector2(-7, -5), -0.04, 2.0)
		create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT).tween_property(him, "position:y", 608.0, 1.6)


## A page, close enough to read.
class PageView extends View:
	var page: Page

	func _init(parts: Array = [], zoom := 1.12) -> void:
		super()
		page = Page.new(parts)
		page.scale = Vector2(zoom, zoom)
		put(page, Vector2(640, 300))


## The slit, close, from the floor. While it is his part, there is only fog in it.
class SlitView extends View:
	var moon: Moon

	func _init(phase := 0.0) -> void:
		super()
		var r := Rect2(330, 236, 620, 132)
		var s := Sketch.new(661)
		add_child(s)
		s.hatch(Rect2(0, 0, 1280, 720), Pen.tone(0.14), 60.0, 0.4, {"w": 0.7})
		s.fill_box(r, Color("#2f2f33") if phase <= 0.0 else Color("#101014"))
		if phase > 0.0:
			var clip := Control.new()
			clip.clip_contents = true
			clip.position = r.position
			clip.size = r.size
			clip.mouse_filter = Control.MOUSE_FILTER_IGNORE
			add_child(clip)
			moon = Moon.new(56, phase)
			moon.position = r.size / 2
			clip.add_child(moon)
		var frame := Sketch.new(662)
		add_child(frame)
		frame.box(r)
		frame.box(r.grow(14), Pen.tone(0.45), {"w": 0.7})
