class_name TypedText
extends Control
## Text typed one letter at a time, with a key stroke for each letter.
##
## Voices: pencil (the scientist: a light typewriter, typed by an uneven hand),
## stamp (the Authority, the accountant: a heavy machine, perfectly even),
## finger (Brandon and Ginny: a fingertip), spoken (said aloud: one whole word at a time).
## The character U+2592 is one smudged letter: the tap sounds, a scribble appears.

signal typed

enum { IDLE, TYPING, HOLDING, FADING }

const SMUDGE := "▒"
const VOICES := {
	"pencil": {"cps": 17.0, "sounds": ["key_1", "key_2", "key_3", "key_4", "key_5"], "space": "key_space",
		"vol": -8.0, "vary": 0.05, "uneven": 0.38},
	"stamp": {"cps": 16.0, "sounds": ["key_heavy_1", "key_heavy_2", "key_heavy_3"], "vol": -9.0, "vary": 0.0},
	"finger": {"cps": 8.0, "sounds": ["tap_finger"], "vol": -5.0, "vary": 0.05},
	"spoken": {"cps": 3.6, "sounds": ["tap_finger"], "vol": -13.0, "vary": 0.04},
}
const FULL_STOP_PAUSE := 0.4

var font: Font = null
var font_size := 40
var align := HORIZONTAL_ALIGNMENT_CENTER
var color := Pen.INK
var stays := false          # do not fade when finished
var outline := true
var boil := true            # letters wobble with guilt
var serial := 0             # goes up by one for every new line

var _state := IDLE
var _glyphs: Array[Dictionary] = []
var _shown := 0
var _next_in := 0.0
var _hold := 2.5
var _held := 0.0
var _voice := "pencil"
var _cps := 28.0
var _silent := false
var _beats: Array = []
var _strike: Array[int] = []
var _strike_in := 0.0
var _boil_t := 0.0
var _boil_seed := 0
var _alpha := 1.0
var _last_key := -1


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE


## Options: hold (seconds on screen), cps, silent, numb (0..1), keep (never fade),
## beats (gaps in seconds before the first letters, each with a drip).
func type(text: String, voice := "pencil", opts := {}) -> int:
	serial += 1
	_voice = voice
	_cps = opts.get("cps", VOICES[voice]["cps"])
	_hold = opts.get("hold", 2.5)
	_silent = opts.get("silent", false)
	_beats = opts.get("beats", []).duplicate()
	stays = opts.get("keep", stays)
	_strike.clear()
	_shown = 0
	_next_in = _beats[0] if not _beats.is_empty() else 0.0
	_held = 0.0
	_alpha = 1.0
	set_meta("text", text)
	_build(_numbed(text, opts.get("numb", 0.0)))
	_state = TYPING if not _glyphs.is_empty() else IDLE
	queue_redraw()
	return serial


func clear() -> void:
	serial += 1
	_glyphs.clear()
	_state = IDLE
	queue_redraw()


func is_typing() -> bool:
	return _state == TYPING


## True until the line has been typed and has stayed its time.
func is_busy() -> bool:
	return _state == TYPING or _state == HOLDING


## Interact completes the line at once.
func complete() -> void:
	if _state == TYPING:
		_shown = _glyphs.size()
		_finish_typing()


## A finished line gives way to the next one.
func skip_hold() -> void:
	if _state == HOLDING:
		_end_hold()


## Letters `from`..`to` are struck out from right to left, one tap each.
func strike_out(word: String, speed := 9.0) -> void:
	var text := ""
	for g in _glyphs:
		text += g["ch"]
	var at := text.find(word)
	if at < 0:
		return
	_state = HOLDING
	_hold = INF
	_strike.clear()
	for i in range(at, at + word.length()):
		_strike.append(i)
	_cps = speed
	_strike_in = 1.0 / speed


func is_striking() -> bool:
	return not _strike.is_empty()


func text_height() -> float:
	var last := 0
	for g in _glyphs:
		last = maxi(last, g["line"])
	return (last + 1) * line_height()


func line_height() -> float:
	return font.get_height(font_size) * 1.02


## On pills, some words become smudges.
static func _numbed(text: String, numb: float) -> String:
	if numb <= 0.0:
		return text
	var words := text.split(" ")
	for i in words.size():
		if randf() < numb:
			var w := ""
			for ch in words[i]:
				w += ch if ch in ".,?!\"'" else SMUDGE
			words[i] = w
	return " ".join(words)


func _build(text: String) -> void:
	_glyphs.clear()
	if font == null:
		font = UiStyle.hand()
	var lines: Array[String] = []
	for raw in text.split("\n"):
		var line := ""
		for word in raw.split(" "):
			var trial := word if line == "" else line + " " + word
			if line != "" and _width(trial) > size.x:
				lines.append(line)
				line = word
			else:
				line = trial
		lines.append(line)
	for n in lines.size():
		var line := lines[n]
		var x := 0.0
		if align == HORIZONTAL_ALIGNMENT_CENTER:
			x = (size.x - _width(line)) / 2.0
		for ch in line:
			var w := _char_width(ch)
			_glyphs.append({"ch": ch, "x": x, "w": w, "line": n, "struck": 0.0, "id": _glyphs.size()})
			x += w
		if n < lines.size() - 1:
			_glyphs.append({"ch": " ", "x": x, "w": 0.0, "line": n, "struck": 0.0, "id": _glyphs.size()})


func _char_width(ch: String) -> float:
	if ch == SMUDGE:
		return font_size * 0.44
	return font.get_string_size(ch, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size).x


func _width(s: String) -> float:
	var w := 0.0
	for ch in s:
		w += _char_width(ch)
	return w


func _process(delta: float) -> void:
	if _state == IDLE:
		return
	match _state:
		TYPING:
			_next_in -= delta
			while _next_in <= 0.0 and _state == TYPING:
				_reveal()
		HOLDING:
			if not _strike.is_empty():
				_strike_step(delta)
			elif not stays:
				_held += delta
				if _held >= _hold:
					_end_hold()
		FADING:
			_alpha -= delta / 0.7
			if _alpha <= 0.0:
				_glyphs.clear()
				_state = IDLE
	if boil and GameState.wobble * GameState.moving_lines > 0.0:
		_boil_t += delta
		if _boil_t > lerpf(0.11, 0.055, GameState.shown_guilt()):
			_boil_t = 0.0
			_boil_seed = randi() % 9999
	queue_redraw()


func _reveal() -> void:
	var count := 1
	if _voice == "spoken":
		while _shown + count < _glyphs.size() and _glyphs[_shown + count - 1]["ch"] != " ":
			count += 1
	var ch: String = _glyphs[_shown]["ch"]
	_shown += count
	var last: String = _glyphs[_shown - 1]["ch"]
	if ch != " " or _voice == "spoken":
		_tap()
	elif VOICES[_voice].has("space"):
		_tap(true)
	var beat := _glyphs.size() - _shown
	# A hand on a typewriter is never even. A machine always is.
	var uneven: float = VOICES[_voice].get("uneven", 0.0)
	_next_in += (1.0 / _cps) * randf_range(1.0 - uneven, 1.0 + uneven * 1.3)
	if last == "," and uneven > 0.0:
		_next_in += 0.12
	if last == "." and _voice != "spoken" and beat > 0 and _glyphs[_shown]["ch"] == " ":
		_next_in += FULL_STOP_PAUSE
	if not _beats.is_empty():
		_beats.pop_front()
		Sound.play("drip", -8.0, randf_range(0.95, 1.05))
		if not _beats.is_empty():
			_next_in = _beats[0]
	# Guilty: uneven taps and sudden gaps.
	if _voice == "pencil" and GameState.shown_guilt() > 0.5 and randf() < 0.13:
		_next_in += randf_range(0.08, 0.45)
	if _shown >= _glyphs.size():
		_finish_typing()


func _tap(space := false) -> void:
	if _silent:
		return
	var v: Dictionary = VOICES[_voice]
	var pitch: float = 1.0 + randf_range(-v["vary"], v["vary"])
	var vol: float = v["vol"]
	# Never the same key twice running: that is what makes typing sound like typing.
	var keys: Array = v["sounds"]
	var k := randi() % keys.size()
	if keys.size() > 1 and k == _last_key:
		k = (k + 1) % keys.size()
	_last_key = k
	var sound: String = keys[k]
	if space:
		sound = v["space"]
		vol -= 5.0
	if _voice == "spoken" and GameState.part == 2:
		sound = "tap_stamp"
	if _voice == "pencil":
		vol -= 16.0 * GameState.shown_numb()
	Sound.play(sound, vol, pitch)


func _finish_typing() -> void:
	_state = HOLDING
	_held = 0.0
	typed.emit()


func _end_hold() -> void:
	_state = FADING if not stays else IDLE


func _strike_step(delta: float) -> void:
	_strike_in -= delta
	if _strike_in > 0.0:
		return
	_strike_in += 1.0 / _cps
	var i: int = _strike.pop_back()
	_glyphs[i]["struck"] = 1.0
	if _glyphs[i]["ch"] != " ":
		_tap()
	if _strike.is_empty():
		# What stays closes up: the full stop moves in beside the last word.
		var gone := 0.0
		if i > 0 and _glyphs[i - 1]["ch"] == " ":
			gone = _glyphs[i - 1]["w"]
		for k in range(i, _glyphs.size()):
			if _glyphs[k]["struck"] > 0.0:
				gone += _glyphs[k]["w"]
			else:
				_glyphs[k]["x"] -= gone
		_hold = 2.5
		_held = 0.0


func _draw() -> void:
	if font == null:
		return
	var lh := line_height()
	var asc := font.get_ascent(font_size)
	var g_amt := GameState.shown_guilt() if boil else 0.0
	var alive := GameState.wobble * GameState.moving_lines
	var col := Color(color, color.a * clampf(_alpha, 0.0, 1.0))
	if outline:
		_draw_rubbed(lh, col.a)
	for i in mini(_shown, _glyphs.size()):
		var g := _glyphs[i]
		if g["ch"] == " " or g["struck"] > 0.0:
			continue
		var p := Vector2(g["x"], g["line"] * lh + asc)
		if boil and alive > 0.0:
			p += Vector2(Pen.rnd(i, _boil_seed), Pen.rnd(i + 400, _boil_seed)) * (0.15 + 1.1 * g_amt * g_amt) * alive
		if g["ch"] == SMUDGE:
			_draw_smudge(p, i, col)
			continue
		if outline:
			font.draw_string_outline(get_canvas_item(), p, g["ch"], HORIZONTAL_ALIGNMENT_LEFT, -1, font_size, 10, Color(0.07, 0.07, 0.08, 0.85 * col.a))
		font.draw_string(get_canvas_item(), p, g["ch"], HORIZONTAL_ALIGNMENT_LEFT, -1, font_size, col)
	if is_striking():
		# The pencil line that crosses out the next letter.
		var g := _glyphs[_strike.back()]
		var y: float = g["line"] * lh + asc - font_size * 0.22
		draw_line(Vector2(g["x"] - 2, y + 2), Vector2(g["x"] + g["w"] + 2, y - 2), col, 4.0)


## The drawing is rubbed out a little behind the words, so they can always be read.
func _draw_rubbed(lh: float, alpha: float) -> void:
	var spans := {}
	for i in mini(_shown, _glyphs.size()):
		var g := _glyphs[i]
		if g["ch"] == " " or g["struck"] > 0.0:
			continue
		var x: float = g["x"]
		var w: float = g["w"]
		var span: Vector2 = spans.get(g["line"], Vector2(x, x + w))
		spans[g["line"]] = Vector2(minf(span.x, x), maxf(span.y, x + w))
	var box := UiStyle.rubbed(alpha)
	for n: int in spans:
		var span: Vector2 = spans[n]
		draw_style_box(box, Rect2(span.x - 8, n * lh + lh * 0.14, span.y - span.x + 16, lh * 0.76))


## A small scribble the size of one letter.
func _draw_smudge(p: Vector2, i: int, col: Color) -> void:
	var w := font_size * 0.42
	var h := font_size * 0.36
	var pts := PackedVector2Array()
	for k in 8:
		var x := w * k / 7.0 + 1.6 * Pen.rnd(k, i * 17 + serial)
		var y := -h * (0.95 if k % 2 == 0 else 0.05) + 3.0 * Pen.rnd(k + 9, i * 17 + serial)
		pts.append(p + Vector2(x, y))
	draw_polyline(pts, Color(col, col.a * 0.85), 3.0)
