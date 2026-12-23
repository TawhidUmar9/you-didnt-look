class_name TitleMenu
extends Node2D
## The first screen: the crest, the name, and where to start. The chapters and
## the endings are pages that take its place until the player goes back.

signal begin
signal resume
signal chapter(index: int)
signal quit

var _choice: Choice
var _actions: Array[String] = []
var _sure := false
var _hint: Label
var _front := Node2D.new()       # everything but the pages
var _page: Node2D = null


func _ready() -> void:
	add_child(_front)
	var crest := Props.crest(1.05)
	crest.position = Vector2(640, 152)
	_front.add_child(crest)
	var title := UiStyle.label("You Didn't Look", UiStyle.hand(), 76)
	title.position = Vector2(340, 254)
	title.size = Vector2(600, 90)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_front.add_child(title)
	if GameState.has_save():
		_actions.append("Continue")
	_actions.append_array(["Begin", "Chapters", "Endings"])
	if not PauseMenu.IN_BROWSER:
		_actions.append("Quit")          # a browser tab is closed by its own button
	_choice = Choice.new(_actions, true, UiStyle.hand(), 36, 8.0)
	_choice.position = Vector2(640, 378)
	_front.add_child(_choice)
	_choice.chosen.connect(_on_chosen)
	_count_new()
	_hint = UiStyle.label(PauseMenu.SCREEN_HINT, UiStyle.hand(), UiStyle.PROMPT, Pen.tone(0.7))
	_hint.position = Vector2(340, 668)
	_hint.size = Vector2(600, 40)
	_hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_front.add_child(_hint)
	Pad.changed.connect(_refresh_hint)
	_refresh_hint()


func _refresh_hint() -> void:
	_hint.visible = not Pad.active


func _count_new() -> void:
	var n := Progress.fresh()
	_choice.set_text(_actions.find("Endings"), "Endings" if n == 0 else "Endings   (%d new)" % n)


func _open(page: Node2D) -> void:
	_page = page
	_front.hide()
	add_child(page)
	page.connect("closed", _close_page)


func _close_page() -> void:
	Sound.play("tap_pencil", -4.0)
	_page.queue_free()
	_page = null
	_count_new()
	_front.show()


func _on_chosen(i: int) -> void:
	Sound.play("tap_pencil", -4.0)
	match _actions[i]:
		"Begin" when _actions.has("Continue") and not _sure:
			# There is a saved game. Ask once.
			_sure = true
			_choice.set_text(i, "Begin again from day 1?")
		"Begin":
			_choice.hide()
			begin.emit()
		"Continue":
			_choice.hide()
			resume.emit()
		"Chapters":
			var page := ChapterPage.new()
			page.picked.connect(_on_picked)
			_open(page)
		"Endings":
			_open(EndingsPage.new())
		"Quit":
			quit.emit()


func _on_picked(i: int) -> void:
	Sound.play("tap_pencil", -4.0)
	_page.set_process_input(false)      # one start is enough
	chapter.emit(i)
