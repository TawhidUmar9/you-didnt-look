class_name DoorView
extends Node2D
## The front door from outside, with Ginny at it: the house wall, the ground and
## the lit window around her. Tall enough to look up.

const GROUND := 622.0
const WINDOW := Rect2(1062, 250, 148, 122)
const DOORWAY := Rect2(636, 88, 184, 534)

const AT_DOOR := Vector2(468, GROUND)

var door := Node2D.new()      # shut
var warm: Node2D              # the open door
var him: Puppet
var ginny: Puppet
var sky: NightSky


func _init(with_sky := false) -> void:
	var paper := ColorRect.new()
	paper.color = Pen.PAPER
	paper.position = Vector2(-80, -80)
	paper.size = Vector2(1440, 900)
	paper.mouse_filter = Control.MOUSE_FILTER_IGNORE
	if with_sky:
		sky = NightSky.new(Vector2(640, -420), 104.0, -150.0, 1100.0)
		add_child(sky)
		paper.position.y = -30
	add_child(paper)
	var s := Sketch.new(901)
	add_child(s)
	s.line(Vector2(-20, -28), Vector2(1300, -34))
	s.line(Vector2(-20, 8), Vector2(1300, 4), Pen.tone(0.5), {"w": 0.8})
	s.line(Vector2(-20, GROUND + 2), Vector2(560, GROUND - 1))
	s.line(Vector2(550, GROUND), Vector2(1300, GROUND + 4))
	for i in 4:
		s.line(Vector2(-20 + i * 60, 150 + i * 116), Vector2(240 - i * 30, 148 + i * 116), Pen.tone(0.22), {"w": 0.7})
	var glow := Sprite2D.new()
	glow.texture = Moon.glow_texture()
	glow.modulate = Color(Pen.OCHRE, 0.45)
	glow.position = WINDOW.get_center()
	glow.scale = Vector2(2.2, 2.0)
	add_child(glow)
	var w := Sketch.new(902)
	add_child(w)
	w.fill_box(WINDOW, Pen.OCHRE.darkened(0.12))
	w.hatch(WINDOW.grow(-4), Pen.OCHRE, 15.0, 0.4, {"w": 0.8})
	w.box(WINDOW, Pen.OCHRE)
	w.line(Vector2(WINDOW.get_center().x, WINDOW.position.y), Vector2(WINDOW.get_center().x, WINDOW.end.y), Pen.PAPER, {"w": 0.8})
	var plate := Props.crest(0.33, Pen.INK, 0.7)
	plate.position = Vector2(948, 292)
	add_child(plate)
	add_child(door)
	var d := Sketch.new(904)
	door.add_child(d)
	d.sides([Vector2(DOORWAY.position.x, GROUND), DOORWAY.position, Vector2(DOORWAY.end.x, DOORWAY.position.y), Vector2(DOORWAY.end.x, GROUND)], Pen.INK, {}, false)
	for r: Rect2 in [Rect2(662, 124, 132, 190), Rect2(662, 356, 132, 220)]:
		d.box(r, Pen.tone(0.5), {"w": 0.7})
	d.ellipse(Vector2(798, 352), Vector2(8, 8), Pen.INK, {"neat": true, "w": 0.8, "rough": 0.2})
	ginny = Puppet.new("ginny", 1.1)
	ginny.legs = true
	ginny.rate = 4.6
	ginny.position = AT_DOOR
	ginny.facing = 0.7
	add_child(ginny)
	# The half pencil in the hand she knocks with, the drawing in the other.
	ginny.hold(Puppet.RIGHT, Props.pencil(76, 1), Vector2(4, 0), -1.15)
	var page := Page.new(["house", "door", "lit"])
	page.scale = Vector2(0.2, 0.2)
	ginny.hold(Puppet.LEFT, page, Vector2(-4, 22), -0.06)
	ginny.set_arm(Puppet.LEFT, Vector2(-34, -62))
	ginny.set_arm(Puppet.RIGHT, KNOCK)


const KNOCK := Vector2(136, -140)      # her fist on the door, in her own units


## One knock: her fist comes back and lands, and the door shakes by two pixels.
func knock() -> void:
	Sound.tap_here()
	var arm := create_tween()
	arm.tween_method(func(v: Vector2): ginny.set_arm(Puppet.RIGHT, v), KNOCK + Vector2(5, 0), KNOCK + Vector2(-20, -5), 0.12)
	arm.tween_method(func(v: Vector2): ginny.set_arm(Puppet.RIGHT, v), KNOCK + Vector2(-20, -5), KNOCK, 0.10)
	var tw := create_tween()
	for d: Vector2 in [Vector2(2, 0), Vector2(-2, 1), Vector2(1, 0)]:
		tw.tween_property(door, "position", d, 0.035)
	tw.tween_property(door, "position", Vector2.ZERO, 0.05)


## She lets the hand sink, with the pencil in it.
func lower_hand() -> void:
	ginny.arm(Puppet.RIGHT, Vector2(48, -92), 0.7)


## The door opens. Warm light falls on her.
func open_door() -> void:
	door.hide()
	warm = Node2D.new()
	add_child(warm)
	var floor_light := Polygon2D.new()
	floor_light.polygon = PackedVector2Array([Vector2(DOORWAY.position.x, GROUND), Vector2(DOORWAY.end.x, GROUND), Vector2(DOORWAY.end.x - 120, 760), Vector2(DOORWAY.position.x - 420, 760)])
	floor_light.color = Color(Pen.OCHRE, 0.20)
	warm.add_child(floor_light)
	var s := Sketch.new(903)
	warm.add_child(s)
	s.fill_box(DOORWAY, Pen.PAPER.lerp(Pen.OCHRE, 0.42))
	s.sides([Vector2(DOORWAY.position.x, GROUND), DOORWAY.position, Vector2(DOORWAY.end.x, DOORWAY.position.y), Vector2(DOORWAY.end.x, GROUND)], Pen.INK, {}, false)
	# The door itself, swung inward.
	s.sides([Vector2(DOORWAY.end.x, DOORWAY.position.y), Vector2(DOORWAY.end.x + 46, DOORWAY.position.y + 26), Vector2(DOORWAY.end.x + 48, GROUND - 18), Vector2(DOORWAY.end.x, GROUND)], Pen.tone(0.7), {}, false)
	him = Puppet.new("player", 1.0)
	him.legs = true
	him.position = Vector2(722, GROUND)
	warm.add_child(him)
	him.look(Vector2(-10, 2), -0.03, 0.01)
	move_child(warm, ginny.get_index())
	var on_her := Polygon2D.new()
	on_her.polygon = PackedVector2Array([Vector2(DOORWAY.position.x, DOORWAY.position.y + 60), Vector2(DOORWAY.position.x, GROUND), Vector2(250, GROUND), Vector2(300, 330)])
	on_her.vertex_colors = PackedColorArray([Color(Pen.OCHRE, 0.26), Color(Pen.OCHRE, 0.26), Color(Pen.OCHRE, 0.03), Color(Pen.OCHRE, 0.03)])
	warm.add_child(on_her)


## She points up, with the pencil.
func point_up() -> void:
	ginny.turn_held(Puppet.RIGHT, -1.45)
	ginny.arm(Puppet.RIGHT, Vector2(66, -222), 0.9)
	ginny.look(Vector2(2, -9), 0.05, 0.8)
