extends Node
## Scene switching, captions, speech, prompts, choices, fades, cards and endings.
## Scenes are scripts that build their own nodes; this node owns everything around them.

const CAPTION_RECT := Rect2(140, 602, 1000, 60)
const CAPTION_LOW := 652.0           # for pictures that fill the screen, when there is no prompt
const FADE_COLOR := Color(0.06, 0.06, 0.07)

var current: StoryScene = null
var caption: TypedText
var speech: TypedText
var caption_y := CAPTION_RECT.position.y
var transcript: Array[String] = []   # every line shown, for the test run

var _ui: CanvasLayer
var _card: TypedText
var _prompt: Label
var _ring := KeyRing.new()
var _notice: Label                   # what was just found for the endings page
var _prompt_text := ""            # as written, with the names of the keys
var _debug: Label
var _fade: ColorRect
var _fade_tween: Tween
var _pause: PauseMenu
var _title: TitleMenu
var _credits: Credits
var _choice: Choice
var _waiting: TypedText              # the line the scene is waiting for, if any
var _can_restart := false
var _goes_back := false              # after this ending R goes back to the saved scene
var _switching := 0                  # goes up with every scene change, so old ones give way


func _ready() -> void:
	get_tree().auto_accept_quit = false
	var stage := CanvasLayer.new()    # the fade sits above the scene, under the pencil look
	stage.layer = 5
	add_child(stage)
	var fog_layer := CanvasLayer.new()
	fog_layer.layer = 4
	add_child(fog_layer)
	fog_layer.add_child(Fog.new())
	_fade = ColorRect.new()
	_fade.color = FADE_COLOR
	_fade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_fade.set_anchors_preset(Control.PRESET_FULL_RECT)
	stage.add_child(_fade)
	add_child(preload("res://scripts/pencil_fx.gd").new())
	_build_ui()
	_pause = PauseMenu.new()
	add_child(_pause)
	_pause.to_title.connect(show_title)
	_pause.quit.connect(quit_game)
	Pad.changed.connect(func(): set_prompt(_prompt_text))
	var args := OS.get_cmdline_user_args()
	for a in args:
		if a.begins_with("--autotest"):
			GameState.autotest = true
			add_child(load("res://scripts/dev_autotest.gd").new())
			return
		if a == "--menutest":
			add_child(load("res://scripts/dev_menutest.gd").new())
	PauseMenu.restore_screen()
	show_title()


## The window's own close button.
func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_CLOSE_REQUEST:
		quit_game()


func _build_ui() -> void:
	_ui = CanvasLayer.new()
	_ui.layer = 11
	add_child(_ui)
	caption = TypedText.new()
	caption.font_size = UiStyle.CAPTION
	caption.position = CAPTION_RECT.position
	caption.size = CAPTION_RECT.size
	_ui.add_child(caption)
	speech = TypedText.new()
	speech.font_size = UiStyle.SPEECH
	speech.size = Vector2(560, 60)
	_ui.add_child(speech)
	_card = TypedText.new()
	_card.font = UiStyle.mono()
	_card.font_size = 34
	_card.position = Vector2(140, 336)
	_card.size = Vector2(1000, 60)
	_ui.add_child(_card)
	_prompt = UiStyle.label("", UiStyle.hand(), UiStyle.PROMPT)
	_prompt.position = Vector2(0, 674)
	_prompt.add_theme_stylebox_override("normal", UiStyle.rubbed())
	_prompt.modulate.a = 0.75
	_prompt.add_theme_color_override("font_outline_color", Color(0.07, 0.07, 0.08))
	_prompt.add_theme_constant_override("outline_size", 8)
	_ui.add_child(_prompt)
	_prompt.add_child(_ring)
	_notice = UiStyle.label("", UiStyle.hand(), 28, Pen.tone(0.85))
	_notice.add_theme_stylebox_override("normal", UiStyle.rubbed())
	_ui.add_child(_notice)
	_debug = UiStyle.label("", UiStyle.mono(), 14)
	_debug.position = Vector2(16, 12)
	_debug.visible = false
	_ui.add_child(_debug)


# ---- where the story goes --------------------------------------------------

func show_title() -> void:
	Sound.carried.clear()
	_leave_scene()
	GameState.reset()
	GameState.guilt_override = 0.1
	Progress.reach(GameState.saved_chapter())      # a save can be older than the chapters
	_title = TitleMenu.new()
	add_child(_title)
	_title.begin.connect(new_game)
	_title.resume.connect(continue_game)
	_title.chapter.connect(start_chapter)
	_title.quit.connect(quit_game)
	Sound.loop("wind", -24.0, 2.0)
	_fade_in(0.8)


## Put everything away first, so that nothing is left waiting when the engine stops.
func quit_game(code := 0) -> void:
	_switching += 1
	_leave_scene()
	Sound.cut()
	# The sound thread needs a moment to let go of what it was playing.
	await get_tree().create_timer(0.2, true, false, true).timeout
	get_tree().quit(code)


func new_game() -> void:
	GameState.reset()
	start_part()


func continue_game() -> void:
	if not GameState.load_save():
		new_game()
		return
	_go_on()


## Start from a chapter, with the state filled in to match.
func start_chapter(index: int) -> void:
	var c: Array = StoryFlow.CHAPTERS[index]
	GameState.start_at(c[0], c[1], c[2])
	_go_on()


func _go_on() -> void:
	if GameState.step == 0 and (GameState.part > 1 or GameState.day == 1):
		start_part()
	else:
		goto_scene(StoryFlow.current())


## The opening card of a part, then its first scene.
func start_part() -> void:
	var ticket := await _blackout()
	if ticket != _switching:
		return
	GameState.reset_screen()
	GameState.save()
	Progress.judge_part_one()
	_show_news(430.0)
	await card(StoryFlow.CARDS[GameState.part])
	if ticket == _switching:
		goto_scene(StoryFlow.current())


## Called by a scene when it is over.
func next() -> void:
	match StoryFlow.advance():
		"part":
			start_part()
		"end":
			ending("open_door")
		_:
			goto_scene(StoryFlow.current())


## He kept the standard dose: the same day again.
func repeat_day() -> void:
	StoryFlow.repeat_day()
	if GameState.refusals >= 3:
		ending("routine")
	else:
		goto_scene("bathroom")


func goto_scene(id: String) -> void:
	var ticket := await _blackout()
	if ticket != _switching:
		return
	GameState.reset_screen()
	if not id.begins_with("end_"):
		GameState.save()
		Progress.reach(StoryFlow.chapter_at(GameState.part, GameState.beat(), GameState.step))
	var s: StoryScene = load(StoryFlow.SCENES[id]).new()
	s.main = self
	s.name = id
	if GameState.autotest:
		transcript.append("## %s  part %d day %d" % [id, GameState.part, GameState.day])
	add_child(s)
	move_child(s, 0)
	current = s
	if s.fades_in:
		_fade_in()


func ending(id: String) -> void:
	Progress.judge_part_one()
	Progress.earn(id)
	if id == "open_door":
		GameState.clear_save()
	goto_scene("end_" + id)


## Endings call this when there is nothing left to show. With `go_back` the
## player returns to the scene where it went another way, not to day 1.
func allow_restart(go_back := false) -> void:
	_can_restart = true
	_goes_back = go_back
	set_prompt("R   %s          Esc   leave" % ("go back" if go_back else "start again"))
	_show_news(622.0)


## Name what was just found, quietly, once the scene that earned it is over.
func _show_news(y: float) -> void:
	var names := Progress.take_news()
	if names.is_empty():
		return
	_log("## found: " + ", ".join(names))
	_notice.text = "Found:   \"%s\"" % "\"   \"".join(names)
	_notice.reset_size()
	_notice.position = Vector2((1280.0 - _notice.size.x) / 2.0, y)
	_notice.modulate.a = 0.0
	_notice.show()
	create_tween().tween_property(_notice, "modulate:a", 1.0, 0.8)


func roll_credits() -> Credits:
	_credits = Credits.new()
	_ui.add_child(_credits)
	_ui.move_child(_credits, 0)
	return _credits


func _blackout() -> int:
	_switching += 1
	var ticket := _switching
	set_prompt("")
	if _fade.color.a < 1.0:
		await fade_out(0.7)
	if ticket == _switching:
		_leave_scene()
	return ticket


func _leave_scene() -> void:
	_can_restart = false
	_waiting = null
	_notice.hide()
	set_prompt("")
	speech.clear()
	_card.clear()
	caption.stays = false
	caption_y = CAPTION_RECT.position.y
	caption.clear()
	if _fade_tween:
		_fade_tween.kill()
	_fade.color = FADE_COLOR
	for n in [current, _title, _credits, _choice]:
		if is_instance_valid(n):
			(n as Node).name = "Leaving"      # the next scene may have the same name
			(n as Node).queue_free()
	current = null
	_title = null
	_credits = null
	_choice = null
	Sound.stop_all(0.8)


# ---- fades -----------------------------------------------------------------

func _fade_in(sec := 0.7) -> void:
	fade_to(0.0, sec)


func fade_in(sec := 0.7) -> void:
	await fade_to(0.0, sec).finished


func fade_out(sec := 0.7) -> void:
	_fade.color = Color(FADE_COLOR, _fade.color.a)
	await fade_to(1.0, sec).finished


func fade_to(alpha: float, sec: float) -> Tween:
	if _fade_tween:
		_fade_tween.kill()
	_fade_tween = create_tween()
	_fade_tween.tween_property(_fade, "color:a", alpha, sec)
	return _fade_tween


## Cut to a flat colour at once: black on a door, white in a beam.
func cut_to(col := FADE_COLOR) -> void:
	if _fade_tween:
		_fade_tween.kill()
	_fade.color = col


func cut_in() -> void:
	if _fade_tween:
		_fade_tween.kill()
	_fade.color = Color(FADE_COLOR, 0.0)


# ---- words -----------------------------------------------------------------

## A thought. Returns when it has been typed and has stayed its time.
func say(text: String, voice := "", opts := {}) -> void:
	await _finish(caption, mutter(text, voice, opts))


## A thought the scene does not wait for. Returns its serial number.
func mutter(text: String, voice := "", opts := {}) -> int:
	var v := voice
	if v == "":
		v = ["pencil", "stamp", "finger"][GameState.part - 1]
	var o := opts.duplicate()
	if v == "pencil" and not o.has("numb"):
		o["numb"] = GameState.shown_numb()
	_log(text)
	var serial := caption.type(text, v, o)
	# A line too long for one row grows upward, away from the prompt.
	caption.position.y = caption_y - (caption.text_height() - caption.line_height())
	return serial


## One line of print over a picture, on the Authority's typewriter.
func stamp_line(text: String) -> void:
	_log(text)
	speech.font = UiStyle.mono()
	speech.font_size = 28
	speech.position = Vector2(640 - speech.size.x / 2, 650)
	speech.type(text, "stamp", {"hold": 1.5})


## A line somebody says, in quotation marks, near the one who says it.
func speak(text: String, at := Vector2(640, 540), opts := {}) -> void:
	speech.font = UiStyle.hand()
	speech.font_size = UiStyle.SPEECH
	speech.position = at - Vector2(speech.size.x / 2, 0)
	_log("\"%s\"" % text)
	await _finish(speech, speech.type("\"%s\"" % text, opts.get("voice", "spoken"), opts))


## Text made by the Authority, alone on a black screen.
func card(text: String, hold := 2.2) -> void:
	_log(text)
	await _finish(_card, _card.type(text.to_upper(), "stamp", {"hold": hold}))
	await get_tree().create_timer(0.8, false).timeout


## The hall speaker: typed in capitals with the stamp sound, over a crackle.
func hall_speaker(text := "All rows. Lights out.") -> void:
	Sound.play("crackle", -8.0)
	_log("\"%s\"" % text)
	speech.position = Vector2(640 - speech.size.x / 2, 330)
	speech.font = UiStyle.mono()
	speech.font_size = 28
	await get_tree().create_timer(0.35, false).timeout
	await _finish(speech, speech.type("\"%s\"" % text.to_upper(), "stamp", {"hold": 1.6}))


## Wait for a printed line on a slip.
func typed(t: TypedText, after := 0.5) -> void:
	_log(t.get_meta("text", ""))
	_waiting = t
	while is_instance_valid(t) and t.is_typing():
		await get_tree().process_frame
	if _waiting == t:
		_waiting = null
	await get_tree().create_timer(after, false).timeout


func _finish(t: TypedText, serial: int) -> void:
	_waiting = t
	while t.serial == serial and t.is_busy():
		await get_tree().process_frame
	if _waiting == t and t.serial == serial:
		_waiting = null


func _log(text: String) -> void:
	if GameState.autotest:
		transcript.append(text)


## Interact first completes the line on screen. Returns true if it did.
func interact_used_by_text() -> bool:
	for t: TypedText in [_waiting, speech, caption, _card]:
		if is_instance_valid(t) and t.is_typing() and not t.is_striking():
			t.complete()
			return true
	if is_instance_valid(_waiting) and _waiting.is_busy() and not _waiting.is_striking():
		_waiting.skip_hold()
		return true
	return false


func set_prompt(text: String) -> void:
	_prompt_text = text
	_prompt.text = Pad.words(text)
	_prompt.visible = text != ""
	_prompt.reset_size()
	_prompt.position.x = (1280.0 - _prompt.size.x) / 2.0
	_ring.hide()


## Mark keys of the prompt as keys to hold, and show how far the hold has come.
## `down`: which of them are held now. Call it again every frame: a new prompt
## takes the marks away.
func show_hold(done: float, down: Array, keys := ["E"]) -> void:
	var rects: Array[Rect2] = []
	for key: String in keys:
		var m := RegEx.create_from_string("(?<=^|\\s{3})%s(?=\\s{3}|$)" % Pad.words(key)).search(_prompt.text)
		if m == null:
			continue
		var r := _prompt.get_character_bounds(m.get_start())
		for i in range(m.get_start() + 1, m.get_end()):
			r = r.merge(_prompt.get_character_bounds(i))
		rects.append(r)
	_ring.show_on(rects, done, down)


## Ask for one of a few options. Returns its index.
func choose(options: Array, at := Vector2(640, 610)) -> int:
	_choice = Choice.new(options)
	_choice.position = at
	_ui.add_child(_choice)
	var asked := _choice
	var i: int = await asked.chosen
	Sound.play("tap_stamp" if GameState.part == 2 else "click", -10.0)
	asked.queue_free()
	return i


# ---- input that belongs to no scene ----------------------------------------

func _process(_delta: float) -> void:
	if PauseMenu.browser_took_esc():
		if _title == null and not _can_restart and not _pause.visible:
			_pause.open()
		else:
			_pause._labels()
	if _debug.visible:
		_debug.text = "part %d  step %d  day %d (beat %d)  guilt %.2f  numb %.2f  strikes %d  low %s  blur %.2f  cover %.2f" % [
			GameState.part, GameState.step, GameState.day, GameState.beat(), GameState.guilt, GameState.numb,
			GameState.lens_strikes, GameState.dosage_low, GameState.blur, GameState.cover]


func _unhandled_input(e: InputEvent) -> void:
	if e.is_action_pressed("pause_game"):
		if _can_restart:
			show_title()
		elif _title == null:
			_pause.open()
		get_viewport().set_input_as_handled()
	elif e.is_action_pressed("full_screen"):
		PauseMenu.toggle_full_screen()
	elif _can_restart and e.is_action_pressed("restart"):
		if _goes_back:
			continue_game()
		else:
			new_game()
	elif OS.is_debug_build() and e is InputEventKey and e.pressed and not e.echo:
		# Development keys: show the numbers, and tune the look live.
		match e.keycode:
			KEY_F1:
				_debug.visible = not _debug.visible
			KEY_BRACKETRIGHT:
				GameState.add_guilt(0.1)
			KEY_BRACKETLEFT:
				GameState.add_guilt(-0.1)
