extends Node
## Everything the story remembers between scenes. Autoloaded as GameState.

const SAVE_VERSION := 1
const LOG_RISK := 0.05      # each risk he takes after the first adds this much guilt

## Where the story is.
var part := 1              # 1 the scientist, 2 the accountant, 3 Brandon
var step := 0              # which scene of the current day (part one) or part
var day := 1               # the number he counts: "Day 3. Morning."

## The scientist.
var guilt := 0.1           # 0..1: line shake, ghosting, tearing, creeping edges
var numb := 0.0            # 0..1, pills: stills the lines, greys the world
var dosage_low := false
var refusals := 0          # days the player kept B759 on the standard dose
var pills := 0
var seat_seen := false     # true after the empty seat: "you" becomes "I"
var lens_strikes := 0
var has_pencil := false
var excuse_7 := 0          # what he told the log on days 7 and 8: an index into
var excuse_8 := 0          # the console's REASONS. Day 12 reads them back to him.
var plates_left := 0       # mornings after the empty seat that he did not eat
var started := 1           # the day this game began from: later than 1 from a chapter

## Brandon.
var cover := 0.0           # eye-cover blinkers on screen
var blur := 0.0            # the drug: blur, and actions that arrive late

## The screen, not the story. Never saved.
var wobble := 1.0          # 0 stops the lines completely
var guilt_override := -1.0 # shown instead of guilt when 0 or more
var moving_lines := 1.0    # the player's own setting: 0 for still lines throughout
var autotest := false      # the test run plays by itself and must not touch the save
var save_path := "user://save.json"


## Which day of the story this is. Every day on the standard dose pushes it back.
func beat() -> int:
	return day - refusals


func add_guilt(v: float) -> void:
	guilt = clampf(guilt + v, 0.0, 1.0)


func take_pill() -> void:
	pills += 1
	numb = clampf(numb + 0.34, 0.0, 1.0)
	guilt = clampf(guilt - 0.4, 0.0, 1.0)


## Guilt as the screen shows it. It belongs to the scientist, so only part one has it.
func shown_guilt() -> float:
	if guilt_override >= 0.0:
		return guilt_override
	return guilt if part == 1 else 0.1 if part == 3 else 0.0


func shown_numb() -> float:
	return numb if part == 1 else 0.0


func reset() -> void:
	part = 1
	step = 0
	day = 1
	guilt = 0.1
	numb = 0.0
	dosage_low = false
	refusals = 0
	pills = 0
	seat_seen = false
	lens_strikes = 0
	has_pencil = false
	excuse_7 = 0
	excuse_8 = 0
	plates_left = 0
	started = 1
	reset_screen()


## Begin somewhere in the middle, with everything as it usually is by then.
func start_at(new_part: int, beat_: int, new_step: int) -> void:
	reset()
	part = new_part
	day = beat_
	step = new_step
	started = beat_ if part == 1 else StoryFlow.LAST_DAY + 1
	if part == 1 and beat_ == 1:
		return
	dosage_low = true
	seat_seen = part > 1 or beat_ > 6
	has_pencil = part == 1 and beat_ == 2      # in his pocket for one night
	guilt = 0.85 if seat_seen else 0.2 + 0.05 * (beat_ - 1)


func reset_screen() -> void:
	cover = 0.0
	blur = 0.0
	wobble = 1.0
	guilt_override = -1.0


# ---- saving ----------------------------------------------------------------

const SAVED := ["part", "step", "day", "guilt", "numb", "dosage_low", "refusals", "pills", "seat_seen", "lens_strikes", "has_pencil", "excuse_7", "excuse_8", "plates_left", "started"]
## Added after the first saves were made. A save without them is still good.
const ADDED := ["excuse_7", "excuse_8", "plates_left", "started"]


func save() -> void:
	if autotest:
		return
	var data := {"version": SAVE_VERSION}
	for key: String in SAVED:
		data[key] = get(key)
	var f := FileAccess.open(save_path, FileAccess.WRITE)
	if f == null:
		push_warning("Could not save: %s" % error_string(FileAccess.get_open_error()))
		return
	f.store_string(JSON.stringify(data))


func has_save() -> bool:
	return not _read_save().is_empty()


## The chapter the saved game is in, or -1.
func saved_chapter() -> int:
	var data := _read_save()
	if data.is_empty():
		return -1
	return StoryFlow.chapter_at(int(data["part"]), int(data["day"]) - int(data["refusals"]), int(data["step"]))


## Restore the last checkpoint. Returns false if there is none, or it is damaged.
func load_save() -> bool:
	var data := _read_save()
	if data.is_empty():
		return false
	reset()
	for key: String in SAVED:
		if not data.has(key):
			continue
		# JSON has only one kind of number: give each value its own type back.
		set(key, type_convert(data[key], typeof(get(key))))
	return true


func clear_save() -> void:
	if not autotest and FileAccess.file_exists(save_path):
		DirAccess.remove_absolute(save_path)


func _read_save() -> Dictionary:
	if not FileAccess.file_exists(save_path):
		return {}
	var json := JSON.new()
	if json.parse(FileAccess.get_file_as_string(save_path)) != OK or not json.data is Dictionary:
		return {}
	var data: Dictionary = json.data
	if data.get("version") != float(SAVE_VERSION):
		return {}
	for key: String in SAVED:
		if key in ADDED and not data.has(key):
			continue
		if not (data.get(key) is float or data.get(key) is bool):
			return {}
	var beat_ := int(data["day"]) - int(data["refusals"])
	if not StoryFlow.is_valid(int(data["part"]), beat_, int(data["step"])):
		return {}
	# Saved in a bathroom that the story now skips: go on in the kitchen.
	data["step"] = float(maxi(int(data["step"]), StoryFlow.first_step(int(data["part"]), beat_)))
	return data
