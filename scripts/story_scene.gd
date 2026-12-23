class_name StoryScene
extends Node2D
## Base of every scene. A scene builds its nodes in build() and plays itself in
## run(), waiting for the player where the script says "Do".
##
## `want` says what the player is being asked for right now. The test run reads it.

## Never emitted. Awaited when something else has taken over and this scene is about to go.
@warning_ignore("unused_signal")
signal never

var main: Node
var fades_in := true
var world := Node2D.new()      # everything in the scene; moved and scaled as the camera
var want := {}
var walkers: Array[Walker] = []

var _presses := 0
var _any_key := 0


func _ready() -> void:
	add_child(world)
	build()
	_start.call_deferred()


func _start() -> void:
	run()


func build() -> void:
	pass


func run() -> void:
	pass


# ---- waiting ---------------------------------------------------------------

func wait(sec: float) -> void:
	await get_tree().create_timer(sec, false).timeout


## Wait for Interact. In part three the drug makes every action late.
func press(prompt := "") -> void:
	main.set_prompt("E   %s" % prompt if prompt != "" else "")
	want = {"type": "press", "prompt": prompt}
	var before := _presses
	while _presses == before:
		await get_tree().process_frame
	want = {}
	main.set_prompt("")
	if GameState.blur > 0.05:
		await wait(GameState.blur)


## Ask for a walk to `x`. Returns when the walker is there.
func walk_to(w: Walker, x: float, prompt := "", near := 24.0) -> void:
	main.set_prompt(prompt)
	want = {"type": "walk", "x": x}
	w.enabled = true
	while absf(w.body.position.x - x) > near:
		want = {"type": "walk", "x": x, "at": w.body.position.x}
		await get_tree().process_frame
	want = {}
	main.set_prompt("")


## Walk to a place, then press Interact there. When `stop` returns true the wait
## is given up. Returns true if it was pressed.
func go_and_press(w: Walker, x: float, prompt: String, near := 60.0, stop := Callable()) -> bool:
	w.enabled = true
	var before := _presses
	var pressed := false
	while not (stop.is_valid() and stop.call()):
		var there := absf(w.body.position.x - x) <= near
		if there:
			main.set_prompt("E   %s" % prompt)
			want = {"type": "press", "prompt": prompt}
		else:
			main.set_prompt("←  →   walk")
			want = {"type": "walk", "x": x, "at": w.body.position.x}
			before = _presses
		want["can_stop"] = stop.is_valid()
		if there and _presses != before:
			pressed = true
			break
		await get_tree().process_frame
	want = {}
	w.enabled = false
	main.set_prompt("")
	if pressed and GameState.blur > 0.05:
		await wait(GameState.blur)
	return pressed


## True while the player holds Interact down.
func holding() -> bool:
	return Input.is_action_pressed("interact") or Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT)


## Hold Interact for `sec` seconds. `on_move` hears how far it has come, 0 to 1.
## Let go and it slips back, but never below `keep`. When `stop` returns true
## the wait is given up. Returns true if it was held to the end. The outline
## around the key on the prompt fills up as it goes.
func hold(prompt: String, sec: float, on_move: Callable, keep := 0.0, stop := Callable()) -> bool:
	main.set_prompt("E     %s" % prompt)
	want = {"type": "hold", "prompt": prompt, "can_stop": stop.is_valid()}
	var done := keep
	while done < 1.0 and not (stop.is_valid() and stop.call()):
		main.show_hold(done, [holding()])
		await get_tree().process_frame
		if get_tree().paused:
			continue
		var step := get_process_delta_time() / sec
		done = clampf(done + step, keep, 1.0) if holding() else maxf(done - step * 1.6, keep)
		on_move.call(done)
	want = {}
	main.set_prompt("")
	return done >= 1.0


const SLOW := 0.24            # two taps closer together than this were rushed
const PATIENCE := 3           # after this many tries, any two taps will do

## Two taps by the player. They only mean "I am here" when they are slow, so this
## returns false when the second one was rushed. `on_tap` makes each one.
func two_slow_taps(prompt: String, on_tap: Callable) -> bool:
	await press(prompt)
	on_tap.call()
	var gap := get_tree().create_timer(SLOW, false)
	await press(prompt)
	on_tap.call()
	return gap.time_left <= 0.0


func choose(options: Array, at := Vector2(640, 610)) -> int:
	want = {"type": "choice", "options": options}
	var i: int = await main.choose(options, at)
	want = {}
	return i


## Wait until no button has been pressed for `sec` seconds. `on_break` runs
## each time the player breaks the stillness, and the wait starts again.
func stillness(sec: float, on_break: Callable) -> void:
	want = {"type": "still"}
	var calm := 0.0
	var seen := _any_key
	while calm < sec:
		await get_tree().process_frame
		if get_tree().paused:
			continue
		calm += get_process_delta_time()
		if _any_key != seen:
			seen = _any_key
			calm = 0.0
			on_break.call()
	want = {}


## Wait for any button at all.
func any_button() -> void:
	want = {"type": "any"}
	var seen := _any_key
	while _any_key == seen:
		await get_tree().process_frame
	want = {}


# ---- picture ---------------------------------------------------------------

func put(node: Node2D, at: Vector2, parent: Node = null) -> Node2D:
	node.position = at
	(parent if parent else world).add_child(node)
	return node


## Move the camera: put `focus` (in world space) at the middle of the screen.
func camera(focus: Vector2, zoom := 1.0, sec := 1.0) -> Tween:
	var tw := create_tween().set_parallel().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	tw.tween_property(world, "position", Vector2(640, 360) - focus * zoom, sec)
	tw.tween_property(world, "scale", Vector2(zoom, zoom), sec)
	return tw


func camera_cut(focus := Vector2(640, 360), zoom := 1.0) -> void:
	world.position = Vector2(640, 360) - focus * zoom
	world.scale = Vector2(zoom, zoom)


## Where a world point is on the screen, for speech.
func on_screen(p: Vector2) -> Vector2:
	return world.position + p * world.scale


func tween_to(node: Object, property: NodePath, value: Variant, sec: float) -> Tween:
	var tw := create_tween().set_trans(Tween.TRANS_SINE)
	tw.tween_property(node, property, value, sec)
	return tw


func appear(node: CanvasItem, sec := 0.5) -> void:
	node.show()
	node.modulate.a = 0.0
	tween_to(node, "modulate:a", 1.0, sec)


func vanish(node: CanvasItem, sec := 0.5) -> void:
	tween_to(node, "modulate:a", 0.0, sec).tween_callback(node.hide)


# ---- input -----------------------------------------------------------------

func _unhandled_input(e: InputEvent) -> void:
	var button: bool = (e is InputEventKey or e is InputEventMouseButton or e is InputEventJoypadButton or e is InputEventAction) and e.is_pressed() and not e.is_echo()
	if button and not e.is_action("pause_game"):
		_any_key += 1
	if e.is_action_pressed("interact") or (e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT):
		if not main.interact_used_by_text():
			_presses += 1
			on_interact()
	elif e.is_action_pressed("move_left"):
		on_direction(Vector2i.LEFT)
	elif e.is_action_pressed("move_right"):
		on_direction(Vector2i.RIGHT)
	elif e.is_action_pressed("move_up"):
		on_direction(Vector2i.UP)
	elif e.is_action_pressed("move_down"):
		on_direction(Vector2i.DOWN)


func on_interact() -> void:
	pass


func on_direction(_dir: Vector2i) -> void:
	pass
