class_name UiStyle
## The two typefaces and the few sizes the game uses.

const CAPTION := 40
const SPEECH := 42
const PRINT := 24
const PROMPT := 24

static var _hand: FontVariation
static var _mono: Font


## The handwriting face, for thoughts, speech and the menu.
static func hand() -> Font:
	if _hand == null:
		_hand = FontVariation.new()
		_hand.base_font = load("res://fonts/Caveat.ttf")
		_hand.variation_opentype = {"wght": 600}
		_hand.fallbacks = [load("res://fonts/Arrows.ttf")]      # Caveat has none
	return _hand


## The plain monospace face, for everything the Authority prints.
static func mono() -> Font:
	if _mono == null:
		_mono = load("res://fonts/CourierPrime-Regular.ttf")
	return _mono


## A soft dark patch, as if the pencil had been rubbed out there.
static func rubbed(alpha := 1.0) -> StyleBoxFlat:
	var b := StyleBoxFlat.new()
	b.bg_color = Color(0.075, 0.075, 0.085, 0.34 * alpha)
	b.set_corner_radius_all(16)
	b.shadow_color = Color(0.075, 0.075, 0.085, 0.66 * alpha)
	b.shadow_size = 20
	return b


static func label(text: String, font: Font, size: int, col := Pen.INK) -> Label:
	var l := Label.new()
	l.text = text
	l.add_theme_font_override("font", font)
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", col)
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return l
