class_name Walker
extends Node
## Moves one figure left and right with the player's keys, within limits.

signal stepped

var body: Puppet
var enabled := false
var min_x := 0.0
var max_x := 1280.0
var speed := 170.0
var stride := 35.0          # pixels between two footsteps
var step_db := -16.0
var delay := 0.0            # seconds before a key press is felt

var _since := 0.0
var _held: Array = []       # [time left, direction], for late actions
var _dir := 0.0


func _init(puppet: Puppet, from: float, to: float, px_per_sec := 170.0) -> void:
	body = puppet
	min_x = from
	max_x = to
	speed = px_per_sec


func _process(delta: float) -> void:
	var asked := Input.get_axis("move_left", "move_right") if enabled else 0.0
	if delay > 0.02:
		_held.append([delay, asked])
		for h: Array in _held:
			h[0] -= delta
		while not _held.is_empty() and _held[0][0] <= 0.0:
			_dir = _held.pop_front()[1]
	else:
		_held.clear()
		_dir = asked
	if not enabled:
		_dir = 0.0
	var x := clampf(body.position.x + _dir * speed * delta, min_x, max_x)
	var moved := absf(x - body.position.x)
	body.position.x = x
	body.walking = moved > 0.01
	_since += moved
	if _since >= stride:
		_since = 0.0
		Sound.play("step", step_db, randf_range(0.9, 1.1))
		stepped.emit()
