extends CanvasLayer
## Full-screen pencil post-process. Sits above every scene and reads GameState.

const CALM := 0.0011         # how far a line moves on the first morning
const WORST := 0.0088        # and how much farther at full guilt
const DRAWINGS := 8          # calm lines come round again, like a flick book

var mat: ShaderMaterial

var _boil_in := 0.0
var _drawing := 0


func _ready() -> void:
	layer = 10
	process_mode = Node.PROCESS_MODE_ALWAYS
	var rect := ColorRect.new()
	rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	rect.set_anchors_preset(Control.PRESET_FULL_RECT)
	mat = ShaderMaterial.new()
	mat.shader = load("res://shaders/pencil.gdshader")
	rect.material = mat
	add_child(rect)


func _process(delta: float) -> void:
	_boil(delta)
	mat.set_shader_parameter("guilt", GameState.shown_guilt())
	mat.set_shader_parameter("numb", GameState.shown_numb())
	mat.set_shader_parameter("cover", GameState.cover)
	mat.set_shader_parameter("blur", GameState.blur)


## Redraw the lines: 6 times a second when he is calm, 16 when he is not. A pill
## slows this almost to a stop. `wobble` at 0 holds the drawing still.
func _boil(delta: float) -> void:
	var g := GameState.shown_guilt()
	var alive := GameState.wobble * GameState.moving_lines * (1.0 - 0.88 * GameState.shown_numb())
	# Squared, so that the first days barely move and the empty seat does.
	mat.set_shader_parameter("amp", (CALM + WORST * g * g) * alive)
	mat.set_shader_parameter("fray", g * alive)
	if get_tree().paused:
		return
	_boil_in -= delta
	if _boil_in <= 0.0:
		_boil_in = 1.0 / (lerpf(6.0, 16.0, g) * lerpf(1.0, 0.25, GameState.shown_numb()))
		_drawing = (_drawing + 1) % DRAWINGS
		mat.set_shader_parameter("seed", 3.7 * _drawing + 1.0 if g < 0.5 else randf() * 100.0)
