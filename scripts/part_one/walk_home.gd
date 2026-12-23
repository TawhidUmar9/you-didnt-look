extends StoryScene
## Day 12: the walk, this time to the left, toward home, in the rain.

const DOOR_X := 330.0

var him: Puppet
var walker: Walker


func build() -> void:
	world.add_child(OutsideSet.new())
	world.modulate = Color(0.80, 0.81, 0.84)
	him = Puppet.new("player", 0.52)
	him.legs = true
	him.facing = -0.6
	him.use_guilt = true
	put(him, Vector2(1300, OutsideSet.GROUND + 18))
	walker = Walker.new(him, DOOR_X, 1400, 150.0)
	add_child(walker)
	# Rain in front of him and behind him. He has no umbrella and does not hurry.
	var far := Rain.new(Rect2(-60, -20, 1400, 640), 120, 0.55)
	add_child(far)
	move_child(far, 0)
	var near := Rain.new(Rect2(-60, -20, 1400, 760), 170, 1.0)
	near.ground = 622.0
	add_child(near)
	_follow()


func _process(_delta: float) -> void:
	_follow()


func _follow() -> void:
	world.position.x = -clampf(him.position.x - 760.0, -20.0, OutsideSet.WIDTH - 1280.0)


func run() -> void:
	Sound.loop("wind", -14.0)
	Sound.loop("rain", -6.0, 0.8)
	him.look(Vector2(0, 9), 0.0, 0.1)
	await wait(0.8)
	main.mutter("He'll be waiting for me.")
	await walk_to(walker, DOOR_X, "←   walk", 6.0)
	walker.enabled = false
	await wait(0.6)
	# Cut to black, exactly on the sound.
	Sound.cut()
	Sound.play("door_shut", 0.0)
	main.cut_to()
	await wait(0.7)
	# Only the rain on the roof is left.
	Sound.loop("rain", -20.0, 0.5)
	await wait(3.0)
	main.next()
