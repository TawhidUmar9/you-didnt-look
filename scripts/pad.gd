extends Node
## Autoload. Lets a controller play the game: turns the left stick into the same
## four directions as the arrow keys, and words the prompts for whatever the
## player touched last. The buttons themselves are in the input map.

signal changed

const PUSH := 0.5            # the stick counts as pushed from here
const LET_GO := 0.35         # and as let go below this, so it cannot flicker
const TURN := 1.4            # how much stronger the other axis must be to take over
const ACTIONS := {
	Vector2i.LEFT: "move_left", Vector2i.RIGHT: "move_right",
	Vector2i.UP: "move_up", Vector2i.DOWN: "move_down",
}
const BUTTONS := {"E": "A", "Y": "Y", "N": "B", "R": "Y", "Esc": "Menu"}

var active := false:         # true while a controller is what the player uses
	set(v):
		if v != active:
			active = v
			changed.emit()

var _sticks := {}            # device: Vector2
var _dir := Vector2i.ZERO
var _key_name := RegEx.create_from_string("(?<=^|\\s{3})(E|Y|N|R|Esc)(?=\\s{3}|$)")


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	Input.joy_connection_changed.connect(_on_connection)


## A prompt is written with the names of the keys. Give it the names of the buttons.
func words(text: String) -> String:
	if not active:
		return text
	var out := ""
	var from := 0
	for m in _key_name.search_all(text):
		out += text.substr(from, m.get_start() - from) + BUTTONS[m.get_string()]
		from = m.get_end()
	return out + text.substr(from)


func _input(e: InputEvent) -> void:
	if e is InputEventJoypadButton:
		if e.pressed:
			_use(true)
	elif e is InputEventJoypadMotion:
		if e.axis == JOY_AXIS_LEFT_X or e.axis == JOY_AXIS_LEFT_Y:
			var v: Vector2 = _sticks.get(e.device, Vector2.ZERO)
			v["x" if e.axis == JOY_AXIS_LEFT_X else "y"] = e.axis_value
			_sticks[e.device] = v
			_push(_direction())
	elif e is InputEventKey or e is InputEventMouseButton:
		if e.pressed:
			_use(false)
	elif e is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_HIDDEN:
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE


func _use(pad: bool) -> void:
	active = pad
	Input.mouse_mode = Input.MOUSE_MODE_HIDDEN if pad else Input.MOUSE_MODE_VISIBLE


## One of four directions, never two: a slanted push must not turn a knob and
## choose the next one at the same time.
func _direction() -> Vector2i:
	var v := Vector2.ZERO
	for s: Vector2 in _sticks.values():
		if s.length() > v.length():
			v = s
	if v.length() < (PUSH if _dir == Vector2i.ZERO else LET_GO):
		return Vector2i.ZERO
	var across := absf(v.x) > absf(v.y)
	if _dir != Vector2i.ZERO:
		across = absf(v.x) * TURN > absf(v.y) if _dir.x != 0 else absf(v.x) > absf(v.y) * TURN
	return Vector2i(int(signf(v.x)), 0) if across else Vector2i(0, int(signf(v.y)))


## A stick sends many small movements. The game hears one press and one release.
func _push(dir: Vector2i) -> void:
	if dir == _dir:
		return
	if _dir != Vector2i.ZERO:
		_send(ACTIONS[_dir], false)
	_dir = dir
	if _dir != Vector2i.ZERO:
		_use(true)
		_send(ACTIONS[_dir], true)


func _send(action: String, down: bool) -> void:
	var e := InputEventAction.new()
	e.action = action
	e.pressed = down
	Input.parse_input_event(e)


## A controller that goes away must not leave him walking.
func _on_connection(device: int, connected: bool) -> void:
	if not connected:
		_sticks.erase(device)
		_push(_direction())
