extends Node
## Autoload. What the player has found over all their games: endings, marks and chapters.
## Kept apart from the saved game, so beginning again or finishing never clears it.

const VERSION := 1
const ENDINGS := ["open_door", "routine", "empty_cell", "still_lines", "ledger", "asleep"]
const ALONG_THE_WAY := ["first_time", "unseen", "no_pill", "plates", "ten_seconds", "roof", "all_endings"]
## Name, the hint while it is missing, and what the player did.
const TEXT := {
	"open_door": ["The open door", "Get to the very end.", "You looked."],
	"routine": ["Standard dose", "Never change anything.", "Three days, and you changed nothing."],
	"empty_cell": ["Empty cell", "Get caught.", "They found out. Row C lost one."],
	"still_lines": ["Still lines", "Make everything go quiet.", "Three pills."],
	"ledger": ["Ledger", "Don't sign.", "You refused to sign."],
	"asleep": ["Asleep", "Let the fog back in.", "The fog came back, and you let it."],
	"first_time": ["Only a little", "Turn it down the first time you're asked.", "You turned his dose down on the first day."],
	"unseen": ["Nobody saw", "Finish part one without the lens catching you.", "The lens never caught you."],
	"no_pill": ["Not one", "Finish part one without taking a pill.", "You got through part one without a pill."],
	"plates": ["Not hungry", "Leave your plate every time you can.", "You left your plate on days 7, 8 and 12."],
	"ten_seconds": ["Ten seconds", "Keep still the first time you need to.", "You kept still for her the first time."],
	"roof": ["All", "Stay longer than you have to.", "You stayed on the roof until every lamp was on."],
	"all_endings": ["Six ways out", "Find all six endings.", "You found all six endings."],
}
const PLATES := 3              # mornings with a plate he can leave: days 7, 8 and 12
const FIRST_LENS_DAY := 2
const FIRST_PILL_DAY := 7

var path := "user://progress.json"

var _loaded := false
var _reached := 0             # the furthest chapter, as an index into StoryFlow.CHAPTERS
var _found: Array[String] = []
var _seen: Array[String] = [] # found, and already looked at on the page
var _news: Array[String] = [] # found, and not yet announced


func reached() -> int:
	_load()
	return _reached


func reach(chapter: int) -> void:
	_load()
	if chapter > _reached and chapter < StoryFlow.CHAPTERS.size():
		_reached = chapter
		_write()


func has(id: String) -> bool:
	_load()
	return id in _found


func count(ids: Array) -> int:
	return ids.filter(has).size()


func earn(id: String) -> void:
	if has(id):
		return
	_found.append(id)
	_news.append(id)
	if id != "all_endings" and count(ENDINGS) == ENDINGS.size():
		earn("all_endings")
	_write()


## Called whenever the story is past part one. Only days that were played count:
## a game started from a later chapter cannot claim what it skipped.
func judge_part_one() -> void:
	if GameState.part < 2:
		return
	if GameState.started <= FIRST_PILL_DAY and GameState.pills == 0:
		earn("no_pill")
	if GameState.started <= FIRST_LENS_DAY and GameState.lens_strikes == 0:
		earn("unseen")
	if GameState.plates_left >= PLATES:
		earn("plates")


## How many things the page has that the player has not looked at yet.
func fresh() -> int:
	_load()
	return _found.size() - _seen.size()


func mark_seen() -> void:
	_load()
	_news.clear()
	if _seen.size() != _found.size():
		_seen = _found.duplicate()
		_write()


## The names found since the last time somebody asked.
func take_news() -> Array[String]:
	var names: Array[String] = []
	for id in _news:
		names.append(TEXT[id][0])
	_news.clear()
	return names


## Read the file again: for the tests, which use a file of their own.
func reload() -> void:
	_loaded = false


func _load() -> void:
	if _loaded:
		return
	_loaded = true
	_reached = 0
	_found.clear()
	_seen.clear()
	_news.clear()
	if GameState.autotest or not FileAccess.file_exists(path):
		return
	var json := JSON.new()
	if json.parse(FileAccess.get_file_as_string(path)) != OK or not json.data is Dictionary:
		push_warning("The progress file is damaged. Starting a new one.")
		return
	var data: Dictionary = json.data
	if data.get("reached") is float:
		_reached = clampi(int(data["reached"]), 0, StoryFlow.CHAPTERS.size() - 1)
	for id: String in TEXT:
		if data.get("found") is Array and id in data["found"]:
			_found.append(id)
			if data.get("seen") is Array and id in data["seen"]:
				_seen.append(id)
	# Found when there were fewer endings than there are now: not any more.
	if "all_endings" in _found and count(ENDINGS) < ENDINGS.size():
		_found.erase("all_endings")
		_seen.erase("all_endings")


## Written to a second file first, so that a crash cannot leave half of it.
func _write() -> void:
	if GameState.autotest:
		return
	var f := FileAccess.open(path + ".new", FileAccess.WRITE)
	if f == null:
		push_warning("Could not keep progress: %s" % error_string(FileAccess.get_open_error()))
		return
	f.store_string(JSON.stringify({"version": VERSION, "reached": _reached, "found": _found, "seen": _seen}))
	f.close()
	var err := DirAccess.rename_absolute(path + ".new", path)
	if err != OK:
		push_warning("Could not keep progress: %s" % error_string(err))
