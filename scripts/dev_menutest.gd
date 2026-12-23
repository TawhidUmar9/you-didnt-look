extends Node
## Development only. Tests everything around the story with real key, mouse and
## controller events: title, saving, Continue, damaged saves, pause, mouse, restart, quitting.
##
##   godot --headless --path . -- --menutest [--only=controller|pages|holding] [--shots=DIR]
##
## Uses its own save, progress and settings files. Exits with code 0 when every check passes.

const SPEED := 16.0

var main: Node
var _failed := 0
var _checks := 0
var _shots := ""


func _init() -> void:
	# Before the title looks for a save.
	GameState.save_path = "user://save_menutest_%d.json" % OS.get_process_id()
	Sound.settings_path = "user://settings_menutest_%d.cfg" % OS.get_process_id()
	Progress.path = "user://progress_menutest_%d.json" % OS.get_process_id()
	_clean()


func _clean() -> void:
	for f: String in [GameState.save_path, Sound.settings_path, Progress.path]:
		DirAccess.remove_absolute(f)


func _ready() -> void:
	main = get_parent()
	process_mode = Node.PROCESS_MODE_ALWAYS
	Engine.time_scale = SPEED
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--shots="):
			_shots = a.trim_prefix("--shots=")
	_run.call_deferred()


func _run() -> void:
	await _pause(1.0)
	if OS.get_cmdline_user_args().has("--only=controller"):
		await _controller()
	elif OS.get_cmdline_user_args().has("--only=pages"):
		await _pages()
	elif OS.get_cmdline_user_args().has("--only=holding"):
		await _holding()
		await _breaking()
		await _at_the_last_moment()
		await _going_under()
	else:
		await _everything()
	_clean()
	print("MENUTEST %s: %d checks, %d failed" % ["OK" if _failed == 0 else "FAILED", _checks, _failed])
	if _failed == 0:
		# Leave the way a player might: by closing the window.
		get_tree().root.propagate_notification(NOTIFICATION_WM_CLOSE_REQUEST)
	else:
		main.quit_game(1)


func _everything() -> void:
	await _title_and_begin()
	await _pause_menu()
	await _mouse()
	await _leave_and_continue()
	await _damaged_saves()
	await _every_checkpoint()
	await _late_input()
	await _slow_taps()
	await _holding()
	await _breaking()
	await _at_the_last_moment()
	await _going_under()
	await _roof_is_deaf()
	await _after_an_ending()
	await _controller()
	await _pages()


func _title_and_begin() -> void:
	_check("title is shown", main._title != null)
	_check("no Continue without a save", main._title._actions == (["Begin", "Chapters", "Endings", "Quit"] as Array[String]))
	_check("the title shows the F11 hint", main._title._hint.visible and main._title._hint.text.contains("F11"))
	await _check_screen("first launch is full screen", true)
	await _shot("title")
	await _key(KEY_F11)
	await _check_screen("F11 on the title goes windowed", false)
	PauseMenu._set_full_screen(true)
	PauseMenu.restore_screen()
	await _check_screen("an explicit windowed choice survives restart", false)
	await _key(KEY_F11)
	await _check_screen("F11 returns to full screen", true)
	await _key(KEY_ENTER)
	await _until(func(): return _scene() == "bathroom", 20)
	_check("Begin opens the first scene", _scene() == "bathroom" and GameState.day == 1)
	_check("the first scene is saved", GameState.has_save())


func _pause_menu() -> void:
	await _until(func(): return main.current.want.get("type") == "bathroom", 20)
	await _key(KEY_ESCAPE)
	_check("Esc pauses", get_tree().paused and main._pause.visible)
	await _shot("pause")
	var typed: int = main.caption._shown
	await _pause(1.0)
	_check("the text stops while paused", main.caption._shown == typed)
	await _key(KEY_F11)
	await _check_screen("F11 works while paused", false)
	_check("the pause label follows F11", get_tree().paused and main._pause._choice._labels[2].text == "Full screen: off")
	var before := Sound.volume
	await _key(KEY_DOWN)
	await _key(KEY_ENTER)
	_check("sound can be turned down", Sound.volume < before)
	var cfg := ConfigFile.new()
	cfg.load(Sound.settings_path)
	_check("the volume is remembered", is_equal_approx(cfg.get_value("sound", "volume", -1.0), Sound.volume))
	_check("saving volume keeps windowed mode", cfg.get_value("screen", "full", true) == false)
	await _key(KEY_DOWN)
	await _key(KEY_DOWN)
	await _key(KEY_ENTER)
	_check("the lines can be held still", GameState.moving_lines == 0.0 and main._pause._choice._labels[3].text == "Moving lines: off")
	GameState.moving_lines = 1.0
	PauseMenu.restore_screen()
	_check("and stay still at the next start", GameState.moving_lines == 0.0)
	await _key(KEY_ENTER)
	_check("and move again", GameState.moving_lines == 1.0)
	await _key(KEY_ESCAPE)
	_check("Esc goes back", not get_tree().paused and not main._pause.visible)
	await _key(KEY_F11)
	await _check_screen("F11 works during play", true)
	Sound.volume = before


func _mouse() -> void:
	var scene: Node = main.current
	_check("the tap starts dry and silent", scene._drawing.texture == scene.DRY and not scene._water.playing)
	await _shot("tap_off")
	var mirror: Vector2 = (scene._spots[0]["r"] as Rect2).get_center()
	await _click(mirror)
	if not scene._looking:
		await _click(mirror)      # the first click may only finish a line that is still typing
	await _until(func(): return main.caption.get_meta("text", "") == "God, your eyes. Don't look at them.", 4)
	_check("a click on the mirror looks in it", scene._looking and main.caption.get_meta("text", "") == "God, your eyes. Don't look at them.")
	await _shot("mirror")
	await _click(mirror)
	if scene.want.get("type") == "press":
		await _click(mirror)
	await _until(func(): return not scene._looking, 4)
	_check("a click looks away again", not scene._looking and scene.want.get("type") == "bathroom")
	await _pause(1.0)
	await _click(Vector2(20, 700))
	_check("a click on nothing does nothing", not scene._looking and not scene.washed)
	await _pause(4.0)
	await _click((scene._spots[3]["r"] as Rect2).get_center())
	_check("the door needs a wash first", main.caption.get_meta("text", "") == "Wash your face first. Same as every day." and _scene() == "bathroom")
	await _click((scene._spots[1]["r"] as Rect2).get_center())
	_check("the sink washes", scene.washed and main.caption.get_meta("text") == "That's cold.")
	_check("the stream and sound start together", scene._drawing.texture == scene.RUNNING and scene._water.playing)
	await _shot("tap_on")
	await _click((scene._spots[3]["r"] as Rect2).get_center())
	await _until(func(): return _scene() == "kitchen", 10)
	_check("one click on the door leaves even with water running", _scene() == "kitchen")


func _leave_and_continue() -> void:
	await _pause(1.0)
	await _key(KEY_ESCAPE)
	for i in 4:
		await _key(KEY_DOWN)
	await _key(KEY_ENTER)
	await _pause(1.0)
	_check("Leave goes to the title", main._title != null and main.current == null and not get_tree().paused)
	_check("Continue is offered", main._title._actions[0] == "Continue")
	# Begin over a saved game asks once.
	await _key(KEY_DOWN)
	await _key(KEY_ENTER)
	await _pause(1.5)
	await _shot("begin_again")
	_check("Begin asks before it replaces a save", main._title != null and main.current == null)
	await _key(KEY_UP)
	await _key(KEY_ENTER)
	await _until(func(): return _scene() == "kitchen", 10)
	_check("Continue returns to the same scene", _scene() == "kitchen" and GameState.step == 1)


func _damaged_saves() -> void:
	var good := FileAccess.get_file_as_string(GameState.save_path)
	var cases := {
		"empty": "", "not JSON": "{{{", "a list": "[1, 2]", "no fields": "{}",
		"old version": good.replace('"version":1', '"version":0'),
		"a day that is not there": good.replace('"day":1', '"day":99'),
		"a step that is not there": good.replace('"step":1', '"step":-3'),
		"words for numbers": good.replace('"day":1', '"day":"one"'),
	}
	for title: String in cases:
		var f := FileAccess.open(GameState.save_path, FileAccess.WRITE)
		f.store_string(cases[title])
		f.close()
		_check("a damaged save is refused: %s" % title, cases[title] != good and not GameState.has_save() and not GameState.load_save())
	var older: Dictionary = JSON.parse_string(good)
	for key: String in GameState.ADDED:
		older.erase(key)
	var old := FileAccess.open(GameState.save_path, FileAccess.WRITE)
	old.store_string(JSON.stringify(older))
	old.close()
	_check("a save from before the excuses still loads", GameState.has_save() and GameState.load_save())
	# Saved in the bathroom of day 4, which the story now skips.
	GameState.start_at(1, 4, 0)
	GameState.save()
	_check("a save in a skipped bathroom goes on in the kitchen", GameState.saved_chapter() == 3 and GameState.load_save() and StoryFlow.current() == "kitchen")
	DirAccess.remove_absolute(GameState.save_path)
	main.show_title()
	await _pause(0.5)
	_check("a damaged save is not offered", main._title._actions[0] == "Begin")


## Save, forget, load and open every scene that can be a checkpoint.
func _every_checkpoint() -> void:
	var opened := 0
	var bad: Array[String] = []
	var places: Array = []
	for beat in range(1, StoryFlow.LAST_DAY + 1):
		for s in range(StoryFlow.first_step(1, beat), StoryFlow.steps(1, beat).size()):
			places.append([1, beat, s])
	for part: int in [2, 3]:
		for s in StoryFlow.steps(part, 1).size():
			places.append([part, 1, s])
	for p: Array in places:
		GameState.reset()
		GameState.part = p[0]
		GameState.day = p[1] + 1        # as if one day had been repeated
		GameState.refusals = 1
		GameState.step = p[2]
		GameState.guilt = 0.55
		GameState.dosage_low = true
		GameState.save()
		GameState.reset()
		var ok := GameState.load_save()
		ok = ok and GameState.part == p[0] and GameState.beat() == p[1] and GameState.step == p[2]
		ok = ok and is_equal_approx(GameState.guilt, 0.55) and GameState.dosage_low and typeof(GameState.day) == TYPE_INT
		var id := StoryFlow.current()
		main.goto_scene(id)
		await _until(func(): return _scene() == id, 6)
		await _pause(0.4)
		if ok and _scene() == id:
			opened += 1
		else:
			bad.append("%s %s" % [id, p])
	_check("all %d checkpoints save, load and open %s" % [places.size(), bad], opened == places.size())


func _late_input() -> void:
	main.goto_scene("bathroom")
	await _until(func(): return _scene() == "bathroom", 6)
	# Interact finishes a line first: let the morning's caption come and go.
	await _until(func(): return main.caption.is_busy(), 8)
	await _until(func(): return not main.caption.is_busy(), 12)
	GameState.blur = 1.0
	Engine.time_scale = 2.0         # slow enough to measure a second
	var done := [false]
	var ask := func():
		await main.current.press("test")
		done[0] = true
	ask.call()
	await _key(KEY_E)
	await _pause(0.6)
	_check("under the drug an action has not happened yet", not done[0])
	await _until(func(): return done[0], 2)
	_check("and then it happens, late", done[0])
	GameState.blur = 0.0
	Engine.time_scale = SPEED


## A rushed pair of taps is not "I am here".
func _slow_taps() -> void:
	Engine.time_scale = 1.0
	for gap: float in [0.05, 0.45]:
		var said: Array = []
		var ask := func(): said.append(await main.current.two_slow_taps("test", func(): said.append("tap")))
		ask.call()
		await _key(KEY_E)
		await _pause(gap)
		await _key(KEY_E)
		await _until(func(): return said.size() == 3, 2)
		_check("two taps %.2f s apart are %s" % [gap, "slow" if gap > 0.2 else "rushed"], said == ["tap", "tap", gap > 0.2])
	Engine.time_scale = SPEED


## A hold slips back when the button comes up, and can be walked away from.
func _holding() -> void:
	if main.current == null:
		main.new_game()
		await _until(func(): return main.current != null and main.current.want.get("type") == "bathroom", 60)
	Engine.time_scale = 2.0
	var at := [0.0, 0]
	var give_up := [false]
	var ask := func(): at[1] = 1 if await main.current.hold("test", 2.0, func(d: float): at[0] = d, 0.0, func(): return give_up[0]) else 2
	ask.call()
	await _pause(0.3)
	_check("a key to hold has an outline, still empty", main._ring.is_visible_in_tree() and main._ring.done == 0.0 and main._ring._keys.size() == 1)
	_press(KEY_E, true)
	await _pause(1.0)
	var high: float = at[0]
	_check("it fills with the hold", absf(main._ring.done - high) < 0.05 and main._ring._down == [true])
	_press(KEY_E, false)
	await _pause(0.3)
	_check("a hold rises, and slips when let go", high > 0.3 and at[0] < high and at[1] == 0)
	_press(KEY_E, true)
	await _until(func(): return at[1] != 0, 4)
	_press(KEY_E, false)
	_check("held to the end it is done", at[1] == 1)
	_check("and the outline is gone", not main._ring.is_visible_in_tree())
	at[1] = 0
	ask.call()
	await _pause(0.2)
	give_up[0] = true
	await _until(func(): return at[1] != 0, 2)
	_check("and it can be left", at[1] == 2)
	Engine.time_scale = SPEED


## The pencil breaks for two hands on the keys, and for each pair of hands a
## controller has: shoulder buttons, triggers, sticks pulled apart. Never for one.
func _breaking() -> void:
	GameState.start_at(3, 13, StoryFlow.SLIVER.find("halves"))
	main.goto_scene("halves")
	await _until(func(): return _scene() == "halves", 6)
	Engine.time_scale = 4.0
	var ways := {
		"the arrow keys": [func(d): _press(KEY_LEFT, d), func(d): _press(KEY_RIGHT, d), "←     →     break it, both hands"],
		"LB and RB": [func(d): _joy(JOY_BUTTON_LEFT_SHOULDER, d), func(d): _joy(JOY_BUTTON_RIGHT_SHOULDER, d), "LB     RB     break it, both hands"],
		"LT and RT": [func(d): _axis(JOY_AXIS_TRIGGER_LEFT, float(d)), func(d): _axis(JOY_AXIS_TRIGGER_RIGHT, float(d)), ""],
		"the two sticks": [func(d): _axis(JOY_AXIS_LEFT_X, -float(d)), func(d): _axis(JOY_AXIS_RIGHT_X, float(d)), ""],
	}
	for way: String in ways:
		var hands: Array = ways[way]
		var broke := [false]
		var parts: Array[Node2D] = [Node2D.new(), Hand.new(), Hand.new()]
		for p in parts:
			main.current.add_child(p)
		var ask := func():
			await main.current._pull(parts[0], parts[1], parts[2])
			broke[0] = true
		ask.call()
		for i in 2:
			hands[i].call(true)
			await _pause(3.0)
			_check("%s: one hand is not enough" % way, not broke[0] and main._ring.done == 0.0 and main._ring._down == [i == 0, i == 1])
			hands[i].call(false)
			await _pause(0.2)
		hands[0].call(true)
		hands[1].call(true)
		await _pause(0.9)
		_check("%s: it bends, and the outline fills" % way, not broke[0] and main._ring.done > 0.2 and main._ring._keys.size() == 2)
		if hands[2] != "":
			_check("%s: named on the prompt" % way, main._prompt.text == hands[2])
		await _until(func(): return broke[0], 4)
		_check("%s: both together break the pencil" % way, broke[0])
		hands[0].call(false)
		hands[1].call(false)
		await _pause(0.2)
		for p in parts:
			p.queue_free()
	Engine.time_scale = SPEED


## The tube is pricked just before the next word goes. His answer is late, but it
## still counts, and nothing more is lost while it is on its way.
func _at_the_last_moment() -> void:
	GameState.start_at(3, 13, StoryFlow.SLIVER.find("halves"))
	main.goto_scene("halves")
	await _until(func(): return _scene() == "halves", 6)
	for i in 2:
		await _until(func(): return main.current.want.get("type") == "press", 60)
		await _key(KEY_E)
		await _pause(0.5)
	await _until(func(): return main.current.want.get("can_stop", false), 60)
	var scene: Node = main.current
	var left: bool = scene.want.get("at", 0.0) > scene.want.get("x", 0.0)
	_press(KEY_LEFT if left else KEY_RIGHT, true)
	await _until(func(): return scene.want.get("type") == "press", 10)
	_press(KEY_LEFT if left else KEY_RIGHT, false)
	await _until(func(): return scene.walker.speed < 100.0, 40)
	await _pause(7.6)
	var line: int = main.caption.serial
	_check("the third word has gone, and there is still time", scene.want.get("type") == "press" and not scene._under)
	await _key(KEY_E)
	await _pause(2.6)
	_check("no more words go once the tube is pricked", main.caption.serial == line and not main.caption.is_busy())
	await _shot("pricked_late")
	await _pause(9.0)
	_check("a late prick is still in time", _scene() == "halves" and not scene._under and GameState.blur < 0.1)


## The drug wins if nobody stops it. R then leads back to the same scene.
func _going_under() -> void:
	GameState.start_at(3, 13, StoryFlow.SLIVER.find("halves"))
	main.goto_scene("halves")
	await _until(func(): return _scene() == "halves", 6)
	for i in 2:
		await _until(func(): return main.current.want.get("type") == "press", 60)
		await _key(KEY_E)
		await _pause(0.5)
	await _until(func(): return main.current.want.get("can_stop", false), 60)
	await _pause(30.0)
	_check("there is time to stop the drug", _scene() == "halves" and main.current.want.get("can_stop", false))
	await _until(func(): return _scene() == "end_asleep", 30)
	_check("and then there is not", _scene() == "end_asleep" and Progress.has("asleep"))
	await _until(func(): return main._can_restart, 200)
	_check("this ending offers the way back", main._prompt.text == Pad.words("R   go back          Esc   leave"))
	await _key(KEY_R)
	await _until(func(): return _scene() == "halves", 20)
	_check("R goes back to the scene, not to day 1", _scene() == "halves" and GameState.part == 3)


func _roof_is_deaf() -> void:
	GameState.reset()
	GameState.part = 3
	GameState.step = StoryFlow.SLIVER.find("roof")
	main.goto_scene("roof")
	await _until(func(): return _scene() == "roof", 6)
	for i in 8:
		await _pause(2.0)
		await _key(KEY_E)
	_check("the roof ignores the first 20 seconds", _scene() == "roof")
	await _until(func(): return main.current.want.get("type") == "any", 120)
	await _pause(40.0)
	_check("the roof goes on while nothing is pressed", _scene() == "roof")
	_check("lamps hint at the end, and no words do", main.current.lamps_lit > 0 and not main._prompt.visible)
	_check("staying for every lamp is remembered", main.current.lamps_lit == 4 and Progress.has("roof"))
	await _key(KEY_SPACE)
	_check("the siren never stopped", Sound._loops.has("siren_far") and Sound._loops["siren_far"].volume_db > -32.0)
	var siren: AudioStreamPlayer = Sound._loops["siren_far"]
	await _until(func(): return _scene() == "fence", 10)
	_check("one press ends it", _scene() == "fence")
	_check("the same siren goes on into the run", Sound._loops.get("siren_far") == siren and siren.playing)


func _after_an_ending() -> void:
	main.ending("ledger")
	await _until(func(): return main._can_restart, 120)
	_check("an ending ends", main._can_restart)
	await _key(KEY_ESCAPE)
	await _pause(1.0)
	_check("Esc after an ending goes to the title", main._title != null)
	main.ending("ledger")
	await _until(func(): return main._can_restart, 120)
	await _key(KEY_R)
	await _until(func(): return _scene() == "bathroom", 20)
	_check("R starts again", _scene() == "bathroom" and GameState.day == 1 and GameState.part == 1)


## The whole way round with a controller: title, choosing, the pill, pause, an ending.
func _controller() -> void:
	GameState.clear_save()
	main.show_title()
	await _pause(1.0)
	# A real stick sends many movements for one push. It must move one step.
	for v: float in [0.2, 0.55, 0.8, 1.0, 0.7, 0.45, 0.6]:
		await _stick(JOY_AXIS_LEFT_Y, v)
	_check("one push of the stick is one step", main._title._choice._sel == 1)
	await _stick(JOY_AXIS_LEFT_Y, 0.0)
	await _stick(JOY_AXIS_LEFT_Y, -1.0)
	await _stick(JOY_AXIS_LEFT_Y, 0.0)
	_check("and the next push is another", main._title._choice._sel == 0)
	await _button(JOY_BUTTON_A)
	await _until(func(): return _scene() == "bathroom", 20)
	_check("A begins", _scene() == "bathroom")
	await _until(func(): return main.current.want.get("type") == "bathroom", 20)
	_check("the prompt names the buttons", main._prompt.text.contains("choose          A   ") and not main._prompt.text.contains("E   "))
	await _shot("pad_prompt")
	await _button(JOY_BUTTON_START)
	_check("Menu pauses", get_tree().paused and main._pause.visible)
	await _shot("pad_pause")
	await _button(JOY_BUTTON_B)
	_check("B goes back", not get_tree().paused and not main._pause.visible)
	await _button(JOY_BUTTON_A)
	_check("A turns the tap on", main.current._water.playing and main._prompt.text.contains("A   Turn tap off"))
	await _button(JOY_BUTTON_A)
	_check("A stops the stream and sound", not main.current._water.playing and main.current._drawing.texture == main.current.DRY)
	_check("the wash still counts", main.current.washed and main._prompt.text.contains("A   Turn tap on"))
	await _full_screen_is_remembered()
	var sel: int = main.current._sel
	await _button(JOY_BUTTON_DPAD_RIGHT)
	_check("the D-pad chooses", main.current._sel == posmod(sel + 1, main.current._spots.size()))
	await _key(KEY_LEFT)
	_check("a key brings the names of the keys back", main._prompt.text.contains("choose          E   "))
	# The cabinet's question. A must not answer it: A is also what finishes a line.
	GameState.seat_seen = true
	main.current._sel = 2
	main.current._act()
	await _button(JOY_BUTTON_A)
	await _button(JOY_BUTTON_A)
	_check("A does not take a pill", main.current._asking_pill and GameState.pills == 0)
	_check("the question names the buttons", main._prompt.text == "Y   take one          B   leave it")
	_check("a key at the end of a prompt is named too", Pad.words("let go   E") == "let go   A")
	await _button(JOY_BUTTON_B)
	_check("B leaves it", not main.current._asking_pill and GameState.pills == 0)
	main.current._pill_asked = false
	main.current._act()
	await _button(JOY_BUTTON_Y)
	_check("Y takes one", GameState.pills == 1)
	await _stick(JOY_AXIS_LEFT_X, 1.0)
	_check("a held stick walks", Input.get_axis("move_left", "move_right") == 1.0)
	await _stick(JOY_AXIS_LEFT_Y, 0.9)
	_check("a slanted push is one direction", Input.get_axis("move_left", "move_right") == 1.0 and Input.get_axis("move_up", "move_down") == 0.0)
	Input.joy_connection_changed.emit(0, false)
	await _pause(0.5)
	_check("a lost controller lets go", Input.get_axis("move_left", "move_right") == 0.0)
	main.ending("ledger")
	await _until(func(): return main._can_restart, 120)
	_check("the ending names the buttons", main._prompt.text == "Y   start again          Menu   leave")
	await _button(JOY_BUTTON_Y)
	await _until(func(): return _scene() == "bathroom", 20)
	_check("Y starts again", _scene() == "bathroom" and GameState.day == 1)


## The chapters and the endings: opening, choosing, going back, and what is kept.
func _pages() -> void:
	GameState.clear_save()
	DirAccess.remove_absolute(Progress.path)
	Progress.reload()
	main.show_title()
	await _pause(1.0)
	await _shot("title_new")
	await _empty_pages()
	_places()
	await _all_chapters()
	await _choosing_a_chapter()
	await _earning()
	_part_one_marks()
	await _progress_file()


func _open_page(action: String) -> void:
	main._title._choice.select(main._title._actions.find(action))
	await _key(KEY_ENTER)


func _empty_pages() -> void:
	await _open_page("Chapters")
	var page: Node2D = main._title._page
	_check("Chapters opens its page", page is ChapterPage and not main._title._front.visible)
	_check("a new player has one chapter", page._labels.size() == 2 and page._sel == 0)
	await _shot("chapters_new")
	await _key(KEY_RIGHT)
	_check("what is locked cannot be chosen", page._sel == 0)
	await _key(KEY_DOWN)
	_check("Down reaches Back", page._sel == ChapterPage.BACK)
	await _key(KEY_ENTER)
	_check("Back closes the page", main._title._page == null and main._title._front.visible)
	await _open_page("Chapters")
	await _key(KEY_ESCAPE)
	_check("so does Esc", main._title._page == null and main._title._front.visible and not get_tree().paused)
	await _open_page("Endings")
	_check("Endings opens its page", main._title._page is EndingsPage)
	await _shot("endings_new")
	await _button(JOY_BUTTON_B)
	_check("B closes it", main._title._page == null)
	await _open_page("Endings")
	await _button(JOY_BUTTON_A)
	_check("and so does A on Back", main._title._page == null)
	_check("looking earns nothing", Progress.count(Progress.TEXT.keys()) == 0 and main._title != null and main.current == null)


## Every place in the story belongs to one chapter, in order.
func _places() -> void:
	var last := 0
	var ok := true
	for beat in range(1, StoryFlow.LAST_DAY + 1):
		for s in range(StoryFlow.first_step(1, beat), StoryFlow.steps(1, beat).size()):
			var c := StoryFlow.chapter_at(1, beat, s)
			ok = ok and c >= last
			last = c
	for part: int in [2, 3]:
		for s in StoryFlow.steps(part, 1).size():
			var c := StoryFlow.chapter_at(part, 1, s)
			ok = ok and c >= last
			last = c
	ok = ok and last == StoryFlow.CHAPTERS.size() - 1
	for i in StoryFlow.CHAPTERS.size():
		var c: Array = StoryFlow.CHAPTERS[i]
		ok = ok and StoryFlow.is_valid(c[0], c[1], c[2]) and StoryFlow.chapter_at(c[0], c[1], c[2]) == i
	_check("the chapters follow the story", ok)
	var starts: Array[String] = []
	for beat in range(2, 9):
		GameState.start_at(1, beat - 1, StoryFlow.DAY.size() - 1)
		StoryFlow.advance()
		starts.append(StoryFlow.current())
	_check("only days 4 and 5 begin in the kitchen %s" % [starts],
		starts == (["bathroom", "bathroom", "kitchen", "kitchen", "bathroom", "bathroom", "bathroom"] as Array[String]))


func _all_chapters() -> void:
	var bad: Array[String] = []
	for i in StoryFlow.CHAPTERS.size():
		var c: Array = StoryFlow.CHAPTERS[i]
		var before: int = main.current.get_instance_id() if main.current else 0
		main.start_chapter(i)
		var id: String = StoryFlow.steps(c[0], c[1])[c[2]]
		await _until(func(): return _scene() == id and main.current.get_instance_id() != before, 20)
		await _pause(0.4)
		var ok: bool = _scene() == id and GameState.part == c[0] and GameState.beat() == c[1] and GameState.step == c[2]
		ok = ok and GameState.saved_chapter() == i and Progress.reached() == i
		ok = ok and GameState.started == (c[1] if c[0] == 1 else StoryFlow.LAST_DAY + 1)
		ok = ok and GameState.dosage_low == (i > 0) and GameState.seat_seen == (i > 5) and GameState.pills == 0
		if not ok:
			bad.append("%s %s" % [_scene(), c])
	_check("all %d chapters open, save, and unlock in order %s" % [StoryFlow.CHAPTERS.size(), bad], bad.is_empty())
	_check("skipping ahead earns nothing", Progress.count(Progress.TEXT.keys()) == 0)


func _choosing_a_chapter() -> void:
	GameState.start_at(1, 13, 0)
	GameState.save()
	main.show_title()
	await _pause(1.0)
	await _shot("title_save")
	_check("a save makes five entries", main._title._actions.size() == 5)
	await _open_page("Chapters")
	var page: ChapterPage = main._title._page
	_check("the page opens on the furthest chapter", page._sel == 17 and page._labels.size() == 19)
	await _shot("chapters_all")
	await _key(KEY_LEFT)
	_check("Left goes to part two", page._sel == 12)
	await _key(KEY_LEFT)
	_check("and to part one", page._sel == 1)
	await _key(KEY_LEFT)
	_check("and round to part three", page._sel == 14)
	await _key(KEY_UP)
	await _key(KEY_UP)
	_check("Up goes through Back", page._sel == ChapterPage.BACK)
	await _key(KEY_UP)
	_check("to the bottom of the column", page._sel == 17)
	await _stick(JOY_AXIS_LEFT_Y, 1.0)
	await _stick(JOY_AXIS_LEFT_Y, 0.0)
	_check("the stick moves one step", page._sel == ChapterPage.BACK)
	var spot: Vector2 = page._labels[6].position + page._labels[6].size / 2
	await _click(spot)
	await _pause(1.0)
	_check("a chapter asks before it replaces a save", main._title != null and GameState.saved_chapter() == 10 and page._note.text != "")
	await _shot("chapters_ask")
	await _key(KEY_DOWN)
	_check("moving away takes the question back", page._note.text == "" and page._sel == 7)
	await _click(spot)
	await _click(spot)
	await _until(func(): return _scene() == "bathroom", 10)
	_check("asked twice, it starts", _scene() == "bathroom" and GameState.beat() == 7 and GameState.saved_chapter() == 6)
	_check("on day 7 the pencil is gone and the seat was seen", GameState.seat_seen and not GameState.has_pencil)


func _earning() -> void:
	main.ending("ledger")
	await _until(func(): return main._can_restart, 120)
	_check("an ending is kept, and named when it is over", Progress.has("ledger") and main._notice.visible and main._notice.text == "Found:   \"Ledger\"")
	await _pause(4.0)
	await _shot("found")
	await _key(KEY_ESCAPE)
	await _pause(1.0)
	var i: int = main._title._actions.find("Endings")
	_check("the title counts what is new", main._title._choice._labels[i].text == "Endings   (1 new)" and not main._notice.visible)
	await _open_page("Endings")
	await _shot("endings_one")
	await _key(KEY_ESCAPE)
	_check("until the player has looked", main._title._choice._labels[i].text == "Endings")
	# The first two parts, honestly: named on the card of part two.
	GameState.reset()
	GameState.part = 2
	GameState.day = 13
	main.start_part()
	await _until(func(): return main._notice.visible, 10)
	_check("part one is judged at the card of part two", main._notice.text == "Found:   \"Not one\"   \"Nobody saw\"" and Progress.count(Progress.TEXT.keys()) == 3)
	await _pause(1.5)
	await _shot("found_card")
	await _until(func(): return _scene() == "manifest", 20)
	_check("the notice goes with the card", not main._notice.visible)
	for id: String in ["open_door", "routine", "empty_cell"]:
		Progress.earn(id)
	Progress.earn("still_lines")
	_check("five endings are not six", not Progress.has("all_endings"))
	Progress.earn("asleep")
	Progress.earn("asleep")
	_check("six are", Progress.has("all_endings") and Progress.count(Progress.ENDINGS) == 6)


func _part_one_marks() -> void:
	# started, pills, strikes, plates left: what is earned
	var cases := [
		[1, 0, 0, 3, ["unseen", "no_pill", "plates"]], [1, 1, 0, 0, ["unseen"]], [1, 0, 1, 2, ["no_pill"]],
		[2, 0, 0, 0, ["unseen", "no_pill"]], [3, 0, 0, 0, ["no_pill"]], [7, 0, 0, 3, ["no_pill", "plates"]],
		[8, 0, 0, 2, []], [13, 0, 0, 0, []], [14, 0, 0, 0, []],
	]
	var bad := []
	for c: Array in cases:
		for part: int in [1, 2, 3]:
			DirAccess.remove_absolute(Progress.path)
			Progress.reload()
			GameState.reset()
			GameState.part = part
			GameState.started = c[0]
			GameState.pills = c[1]
			GameState.lens_strikes = c[2]
			GameState.plates_left = c[3]
			Progress.judge_part_one()
			var want: Array = c[4] if part > 1 else []
			for id: String in Progress.ALONG_THE_WAY:
				if Progress.has(id) != (id in want):
					bad.append([part, c, id])
	_check("only what was played counts %s" % [bad], bad.is_empty())


func _progress_file() -> void:
	Progress.earn("roof")
	Progress.reach(5)
	Progress.mark_seen()
	Progress.earn("routine")
	Progress.reload()
	_check("progress is read back", Progress.has("roof") and Progress.has("routine") and Progress.fresh() == 1 and Progress.reached() == 5)
	main.new_game()
	await _until(func(): return _scene() == "bathroom", 20)
	GameState.clear_save()
	Progress.reload()
	_check("beginning again keeps it", Progress.has("roof") and Progress.reached() == 5)
	var good := FileAccess.get_file_as_string(Progress.path)
	for text: String in ["", "{{{", "[1]", "{}", '{"reached":"x","found":3,"seen":null}', '{"reached":999,"found":["nobody",7],"seen":["roof"]}']:
		var f := FileAccess.open(Progress.path, FileAccess.WRITE)
		f.store_string(text)
		f.close()
		Progress.reload()
		_check("a damaged progress file does no harm: %s" % text, Progress.count(Progress.TEXT.keys()) == 0 and Progress.fresh() == 0
				and Progress.reached() == (17 if text.contains("999") else 0))
	_check("the good file had both", good.contains("roof") and good.contains("routine"))
	# All the endings, from when there were five.
	var five := FileAccess.open(Progress.path, FileAccess.WRITE)
	five.store_string('{"reached":17,"found":["open_door","routine","empty_cell","still_lines","ledger","all_endings"],"seen":["all_endings"]}')
	five.close()
	Progress.reload()
	_check("five endings were all of them once", Progress.count(Progress.ENDINGS) == 5 and not Progress.has("all_endings") and Progress.fresh() == 5)
	Progress.earn("asleep")
	_check("the sixth brings it back", Progress.has("all_endings"))
	# A save from before there were chapters.
	DirAccess.remove_absolute(Progress.path)
	Progress.reload()
	GameState.start_at(3, 13, 0)
	GameState.save()
	var older: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(GameState.save_path))
	for key: String in GameState.ADDED:
		older.erase(key)
	var old := FileAccess.open(GameState.save_path, FileAccess.WRITE)
	old.store_string(JSON.stringify(older))
	old.close()
	main.show_title()
	_check("an older save opens the chapters it has passed", Progress.reached() == 13)
	await _pause(0.5)
	await _key(KEY_ENTER)
	await _until(func(): return _scene() == "fog", 20)
	_check("and still counts as a game from day 1", _scene() == "fog" and GameState.started == 1 and Progress.has("no_pill") and not Progress.has("plates"))
	GameState.clear_save()
	for id: String in Progress.TEXT:
		Progress.earn(id)
	main.show_title()
	await _pause(0.5)
	await _open_page("Endings")
	await _shot("endings_all")


func _full_screen_is_remembered() -> void:
	await _button(JOY_BUTTON_START)
	await _button(JOY_BUTTON_DPAD_DOWN)
	await _button(JOY_BUTTON_DPAD_DOWN)
	await _button(JOY_BUTTON_A)
	await _check_screen("a controller can go windowed", false)
	await _button(JOY_BUTTON_A)
	await _button(JOY_BUTTON_B)
	var cfg := ConfigFile.new()
	cfg.load(Sound.settings_path)
	_check("full screen is remembered", cfg.get_value("screen", "full", false) == true)
	await _check_screen("the window is full", true)
	PauseMenu._set_full_screen(false)
	await _check_screen("the test starts the next launch windowed", false)
	PauseMenu.restore_screen()
	await _check_screen("and full again at the next start", true)
	await _shot("full")


# ---- helpers ---------------------------------------------------------------

func _check_screen(what: String, full: bool) -> void:
	var matches := PauseMenu._full_screen == full
	if DisplayServer.get_name() != "headless":
		var mode := DisplayServer.WINDOW_MODE_FULLSCREEN if full else DisplayServer.WINDOW_MODE_WINDOWED
		await _until(func(): return DisplayServer.window_get_mode() == mode, 8.0)
		matches = matches and DisplayServer.window_get_mode() == mode
	_check(what, matches)


func _shot(title: String) -> void:
	if _shots == "":
		return
	await get_tree().process_frame
	RenderingServer.force_draw()      # a hidden window may never be asked to draw
	get_viewport().get_texture().get_image().save_png("%s/%s.png" % [_shots, title])


func _scene() -> String:
	return String(main.current.name) if is_instance_valid(main.current) else ""


func _check(what: String, ok: bool) -> void:
	_checks += 1
	if not ok:
		_failed += 1
	print("  %s  %s" % ["ok  " if ok else "FAIL", what])


func _pause(sec: float) -> void:
	await get_tree().create_timer(sec, true).timeout


func _until(done: Callable, sec: float) -> void:
	var t := 0.0
	while t < sec and not done.call():
		await get_tree().process_frame
		t += get_process_delta_time()


func _press(k: Key, down: bool) -> void:
	var e := InputEventKey.new()
	e.keycode = k
	e.physical_keycode = k
	e.pressed = down
	Input.parse_input_event(e)


func _key(k: Key) -> void:
	for down: bool in [true, false]:
		_press(k, down)
	await get_tree().process_frame
	await get_tree().process_frame


func _button(b: JoyButton) -> void:
	for down: bool in [true, false]:
		var e := InputEventJoypadButton.new()
		e.button_index = b
		e.pressed = down
		Input.parse_input_event(e)
	await get_tree().process_frame
	await get_tree().process_frame


func _joy(b: JoyButton, down: bool) -> void:
	var e := InputEventJoypadButton.new()
	e.button_index = b
	e.pressed = down
	Input.parse_input_event(e)


func _axis(axis: JoyAxis, value: float) -> void:
	var e := InputEventJoypadMotion.new()
	e.axis = axis
	e.axis_value = value
	Input.parse_input_event(e)


func _stick(axis: JoyAxis, value: float) -> void:
	_axis(axis, value)
	for i in 3:                  # the direction it makes arrives a frame later
		await get_tree().process_frame


func _click(at: Vector2) -> void:
	var screen := get_viewport().get_screen_transform() * at
	var move := InputEventMouseMotion.new()
	move.position = screen
	move.global_position = screen
	Input.parse_input_event(move)
	await get_tree().process_frame
	for down: bool in [true, false]:
		var e := InputEventMouseButton.new()
		e.button_index = MOUSE_BUTTON_LEFT
		e.position = screen
		e.global_position = screen
		e.pressed = down
		Input.parse_input_event(e)
	await get_tree().process_frame
	await get_tree().process_frame
