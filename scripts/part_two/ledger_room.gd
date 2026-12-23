class_name LedgerRoom
extends StoryScene
## Shared by the four ledger scenes: a small room inside the landed ship, the
## console when it was new, a cup, a doorway. Nothing wobbles. There are no faces.

var console: ConsoleView
var sheet: Slip
var cup: Node2D
var steam: Steam
var doorway: Node2D
var shadow: Polygon2D
var _forecast: TypedText


func build() -> void:
	# Reset by the scene change; part two is still.
	GameState.wobble = 0.0
	var room := Sketch.new(801)
	world.add_child(room)
	# A round-shouldered ship's room: ribs and a riveted seam.
	room.line(Vector2(20, 60), Vector2(1260, 58), Pen.tone(0.4), {"w": 0.8})
	for x: float in [70.0, 160.0]:
		room.path(Pen.curve([Vector2(x, 700), Vector2(x - 4, 300), Vector2(x + 34, 60)]), Pen.tone(0.32), {"neat": true, "w": 0.8})
	room.line(Vector2(0, 640), Vector2(1280, 642), Pen.tone(0.5))
	doorway = Node2D.new()
	doorway.position = Vector2(1172, 640)
	world.add_child(doorway)
	var d := Sketch.new(802)
	doorway.add_child(d)
	d.fill_box(Rect2(-58, -400, 120, 400), Color("#222226"))
	d.sides([Vector2(-60, 0), Vector2(-58, -402), Vector2(62, -404), Vector2(64, 0)], Pen.INK, {}, false)
	shadow = Polygon2D.new()
	shadow.polygon = PackedVector2Array([
		Vector2(-18, 0), Vector2(-22, -120), Vector2(-26, -126), Vector2(-24, -186), Vector2(24, -188), Vector2(26, -126), Vector2(20, -120), Vector2(18, 0)])
	shadow.color = Color("#0b0b0d")
	shadow.hide()
	doorway.add_child(shadow)
	console = ConsoleView.new(["RATIONS", "LABOUR", "TIME"], true, false)
	console.position = Vector2(-60, 60)
	console.set_values([0.3, 0.2, 0.25] as Array[float])
	console.needle = 0.12
	world.add_child(console)
	cup = Props.hot_cup(0.95)
	cup.position = Vector2(985, 178)
	world.add_child(cup)
	steam = Steam.new()
	steam.position = cup.position - Vector2(0, 52)
	world.add_child(steam)


func _process(_delta: float) -> void:
	GameState.wobble = 0.0


## The sheet he reads: a wide slip over the console.
func open_sheet(size := Vector2(820, 420), top := 78.0) -> void:
	sheet = Slip.new(size, false)      # no crest: he has not drawn it yet
	sheet.position = Vector2(580, top)
	add_child(sheet)
	appear(sheet, 0.4)
	await wait(0.5)


func close_sheet() -> void:
	vanish(sheet, 0.4)
	await wait(0.5)
	sheet.queue_free()


func ledger(lines: Array, gap := 0.35) -> void:
	for l: String in lines:
		await main.typed(sheet.print_line(l), gap)


## The two working lines change with the knobs, without retyping the sheet.
func forecast(inputs: String, food: int, harvest: int, unit: String) -> void:
	var shortfall := harvest - food
	var text := inputs + "\n%s:  FOOD %2d    HARVEST %2d    SHORT %2d" % [unit, food, harvest, shortfall]
	if not is_instance_valid(_forecast):
		_forecast = sheet.print_line(text)
	elif _forecast.get_meta("text") != text:
		_forecast.type(text, "stamp")
	else:
		return
	_forecast.complete()
	# The red arc measures the gap, in months on the first sheet and weeks on the next.
	console.needle = maxf(0.02, 0.72 - 0.6 * shortfall / (12.0 if unit == "MONTHS" else 72.0))


## One dotted line of the ledger, as wide as the others.
static func row(left: String, right: String, width := 44) -> String:
	return "%s %s %s" % [left, ".".repeat(maxi(3, width - left.length() - right.length() - 2)), right]


func drink() -> void:
	var tw := create_tween().set_trans(Tween.TRANS_SINE)
	tw.tween_property(cup, "position:y", cup.position.y - 60, 0.7)
	tw.parallel().tween_property(cup, "rotation", -0.22, 0.7)
	tw.tween_interval(0.9)
	tw.tween_property(cup, "position:y", cup.position.y, 0.7)
	tw.parallel().tween_property(cup, "rotation", 0.0, 0.7)
	await tw.finished
	Sound.play("tap_stamp", -18.0)
