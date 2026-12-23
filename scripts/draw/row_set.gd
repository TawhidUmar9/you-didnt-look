class_name RowSet
extends Node2D
## Row C from the hall: the author's drawing of the last three cells, with
## jointed figures standing in it. C-10, C-11, and C-12 at the end.

const S := 1.163
const OFF := Vector2(120, 0)
const FLOOR_Y := 690.0
## Inspector places, by day. C-10 is the first cell on screen.
const INSPECTOR := {
	7: [Vector2(188, 548), 0.72], 8: [Vector2(214, 578), 0.78], 9: [Vector2(250, 608), 0.84],
	10: [Vector2(292, 636), 0.9], 11: [Vector2(372, 662), 0.98],
}

const SIZE := 0.42

var tubes: Sketch
var inspector: Puppet
var people: Array[Puppet] = []    # C-10, C-11 (Ginny), C-12 (Brandon)


static func art(x: float, y: float) -> Vector2:
	return OFF + Vector2(x, y) * S


func _init(with_brandon := true) -> void:
	var tex: Texture2D = load("res://art/cell_block.png")
	var bg := Sprite2D.new()
	bg.texture = tex
	bg.centered = false
	bg.position = OFF
	bg.scale = Vector2(S, S)
	add_child(bg)
	# The hall goes on past the edges of the drawing.
	var wide := Sketch.new(501)
	add_child(wide)
	wide.line(art(4, 602), Vector2(-20, 712), Pen.tone(0.5))
	wide.line(art(890, 602), Vector2(1300, 712), Pen.tone(0.5))
	# The three people in the drawing are lifted out, and jointed ones stand there.
	for r: Rect2 in [Rect2(256, 88, 92, 139), Rect2(463, 88, 82, 134)]:
		var hide_it := ColorRect.new()
		hide_it.color = Pen.PAPER
		hide_it.position = art(r.position.x, r.position.y)
		hide_it.size = r.size * S
		hide_it.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(hide_it)
	# C-12 in the drawing is a close-up: a hanging bag and a panel, not a
	# person behind the wall. Clear that cell and copy C-10, so he stands
	# with the same wall, hatch and machine as the others.
	if with_brandon:
		var clear := ColorRect.new()
		clear.color = Pen.PAPER
		clear.position = art(624, 28)
		clear.size = Vector2(164, 414) * S
		clear.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(clear)
		_paste(tex, Rect2(206, 226, 164, 218), Vector2(624, 226))
		_paste(tex, Rect2(204, 150, 52, 86), Vector2(632, 150))
	_person("stranger", 304, 230)
	_person("ginny_covered", 506, 226)
	if with_brandon:
		_person("brandon", 726, 230)
	for i in 3:
		var label := UiStyle.label("C-%d" % (10 + i), UiStyle.mono(), 20, Pen.tone(0.85))
		label.position = art([273, 478, 683][i], 37)
		add_child(label)
	# A tube from each machine to an arm.
	tubes = Sketch.new(504)
	add_child(tubes)
	var links := [[Vector2(238, 180), Vector2(272, 196)], [Vector2(458, 188), Vector2(480, 200)]]
	if with_brandon:
		links.append([Vector2(668, 188), Vector2(696, 200)])
	for t: Array in links:
		var a := art(t[0].x, t[0].y)
		var b := art(t[1].x, t[1].y)
		tubes.path(Pen.curve([a, (a + b) / 2 + Vector2(0, 16), b]), Pen.tone(0.75), {"neat": true, "w": 0.45, "rough": 0.4})


func _paste(tex: Texture2D, region: Rect2, at: Vector2) -> void:
	var f := Sprite2D.new()
	f.texture = tex
	f.centered = false
	f.region_enabled = true
	f.region_rect = region
	f.position = art(at.x, at.y)
	f.scale = Vector2(S, S)
	add_child(f)


func _person(who: String, x: float, base: float) -> void:
	var p := Puppet.new(who, SIZE)
	p.breath = Puppet.Breath.HERD
	p.position = art(x, base)
	add_child(p)
	people.append(p)


## What has changed in the last two cells since the day before. He never remarks
## on it. On the first days C-11 is only one more of the twelve.
func set_day(beat: int) -> void:
	place_inspector(beat)
	if people.size() < 3:
		return
	var girl := people[1]
	var boy := people[2]
	if beat >= 3:
		boy.breath = Puppet.Breath.OWN
		boy.rate = 1.4
		boy.look(Vector2(-3, 2), -0.05, 0.01)
	if beat >= 5:
		# Her dose has been running out through a pinhole since last night.
		girl.look(Vector2(4, 3), 0.09, 0.01)
	if beat >= 6:
		girl.breath = Puppet.Breath.OWN
		girl.rate = 1.2
	if beat >= 7:
		boy.position.x -= 26
		boy.set_arm(Puppet.LEFT, Vector2(-88, -104))
	if beat >= 8:
		girl.look(Vector2(10, 1), 0.12, 0.01)
		girl.position.x += 16
	if beat >= 9:
		# One wall between two hands.
		girl.position.x += 34
		girl.set_arm(Puppet.RIGHT, Vector2(84, -100))
	if beat >= 11:
		boy.position.x -= 10
		boy.look(Vector2(-12, 2), -0.12, 0.01)


func place_inspector(beat: int) -> void:
	var at: Array = INSPECTOR.get(beat, [])
	if at.is_empty():
		return
	inspector = Props.inspector(at[1])
	inspector.position = at[0]
	add_child(inspector)
