class_name PauseMenu
extends CanvasLayer
## Esc, or Menu on a controller: stop the world, change the volume, or leave.

signal to_title
signal quit

const SCREEN_HINT := "F11   full screen"
const KEYS := "←  →  or  A  D   move, choose        E   interact\n↑  ↓   lever and knobs        Esc   pause        " + SCREEN_HINT
const BUTTONS := "Left stick or D-pad   move, choose, lever, knobs\nA   interact        B   back        Menu   pause"

static var IN_BROWSER := OS.has_feature("web")
# Window managers can take several frames to report a mode change.
static var _full_screen := not IN_BROWSER
var _choice: Choice


func _ready() -> void:
	layer = 20
	process_mode = Node.PROCESS_MODE_ALWAYS
	var dim := ColorRect.new()
	dim.color = Color(0.05, 0.05, 0.06, 0.955)
	dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(dim)
	var title := UiStyle.label("Paused", UiStyle.hand(), 60)
	title.position = Vector2(340, 130)
	title.size = Vector2(600, 80)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	add_child(title)
	var lines := ["Back to the game", "Sound: 100%", "Full screen: on", "Moving lines: on", "Leave to the title"]
	if not IN_BROWSER:
		lines.append("Quit")
	_choice = Choice.new(lines, true, UiStyle.hand(), 34, 6.0)
	_choice.position = Vector2(640, 250)
	add_child(_choice)
	_choice.chosen.connect(_on_chosen)
	var keys := UiStyle.label(KEYS, UiStyle.hand(), 24, Pen.tone(0.7))
	keys.position = Vector2(240, 610)
	keys.size = Vector2(800, 70)
	keys.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	add_child(keys)
	Pad.changed.connect(func(): keys.text = BUTTONS if Pad.active else KEYS)
	hide()


func open() -> void:
	_labels()
	_choice.select(0)
	show()
	get_tree().paused = true


func close() -> void:
	hide()
	get_tree().paused = false


func _labels() -> void:
	_choice.set_text(1, "Sound: %d%%" % roundi(Sound.volume * 100))
	_choice.set_text(2, "Full screen: %s" % ("on" if _full_screen else "off"))
	_choice.set_text(3, "Moving lines: %s" % ("on" if GameState.moving_lines > 0.0 else "off"))


func _on_chosen(i: int) -> void:
	match i:
		0:
			close()
		1:
			# Each press steps down by a quarter, then wraps to full.
			Sound.volume = Sound.volume - 0.25 if Sound.volume > 0.1 else 1.0
			Sound.save_volume()
			Sound.play("tap_pencil")
			_labels()
		2:
			toggle_full_screen()
			_labels()
		3:
			# For anyone the moving pencil makes uncomfortable.
			GameState.moving_lines = 0.0 if GameState.moving_lines > 0.0 else 1.0
			_remember("lines", GameState.moving_lines > 0.0)
			_labels()
		4:
			close()
			to_title.emit()
		5:
			close()
			quit.emit()


func _unhandled_input(e: InputEvent) -> void:
	if not visible:
		return
	if e.is_action_pressed("full_screen"):
		toggle_full_screen()
		_labels()
		get_viewport().set_input_as_handled()
	elif e.is_action_pressed("pause_game") or e.is_action_pressed("back"):
		close()
		get_viewport().set_input_as_handled()


static func _set_full_screen(full: bool) -> void:
	_full_screen = full
	DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN if full else DisplayServer.WINDOW_MODE_WINDOWED)


static func toggle_full_screen() -> void:
	_set_full_screen(not _full_screen)
	_remember("full", _full_screen)


static func _remember(key: String, value: bool) -> void:
	var cfg := ConfigFile.new()
	cfg.load(Sound.settings_path)      # keep the other settings
	cfg.set_value("screen", key, value)
	cfg.save(Sound.settings_path)


## In a browser Esc leaves full screen, and the game never hears the key. Returns
## true once each time that happens, so that the game can pause as Esc should.
static var _seen_full := false

static func browser_took_esc() -> bool:
	if not IN_BROWSER:
		return false
	if DisplayServer.window_get_mode() == DisplayServer.WINDOW_MODE_FULLSCREEN:
		_seen_full = true
		return false
	if not _seen_full:
		return false
	_seen_full = false
	var by_esc := _full_screen
	_full_screen = false
	return by_esc


## Start the way the player left it: a handheld has no F11.
static func restore_screen() -> void:
	var cfg := ConfigFile.new()
	cfg.load(Sound.settings_path)
	GameState.moving_lines = 1.0 if cfg.get_value("screen", "lines", true) else 0.0
	if IN_BROWSER:
		return      # a page may only fill the screen when the player asks
	_set_full_screen(cfg.get_value("screen", "full", true))
