class_name CellScene
extends StoryScene
## Shared by every scene inside C-12: the room, Brandon, his cover, lights on
## and lights out, the hall speaker, and the close picture of the gap.

const NIGHT := 0.5

var cell: CellSet
var brandon: Puppet
var walker: Walker
var overlay := Node2D.new()
var covered := true
var is_night := false
var moon_phase := 0.2

## Which way each spot lies, for walking.
const PIPE_X := 838.0
const GAP_X := 470.0
const TUBE_X := 560.0
const WALL_X := 700.0


## `cover_on`: how the scene starts. `night`: lights already out.
func setup(cover_on: bool, night := false, phase := 0.2, x := 640.0) -> void:
	covered = cover_on
	is_night = night
	moon_phase = phase
	cell = CellSet.new()
	world.add_child(cell)
	cell.pencil_marks.hide()
	brandon = cell.add_brandon(cover_on, x)
	brandon.rate = 1.7
	walker = Walker.new(brandon, 455, 850, 135)
	walker.step_db = -26.0
	add_child(walker)
	add_child(overlay)
	GameState.cover = 1.0 if cover_on else 0.0
	cell.night.color.a = NIGHT if night else 0.0
	if night and not cover_on:
		cell.show_moon(phase, 0.1)
	Sound.loop("crowd", -11.0)
	Sound.loop("hum", -26.0 if night else -20.0)


func _process(_delta: float) -> void:
	if walker:
		walker.delay = GameState.blur


# ---- the day turns ---------------------------------------------------------

func lights_out(speaker := true) -> void:
	if speaker:
		await main.hall_speaker()
	Sound.play("lamp", -8.0)
	is_night = true
	Sound.loop("hum", -26.0, 1.0)
	await tween_to(cell.night, "color:a", NIGHT, 0.7).finished
	await wait(0.4)


func lights_on(pull_cover := true) -> void:
	# He pulls the cover down before anybody can see his eyes.
	if pull_cover and not covered:
		cover_down()
		await wait(0.35)
	Sound.play("lamp", -5.0)
	is_night = false
	Sound.loop("hum", -20.0, 0.6)
	await tween_to(cell.night, "color:a", 0.0, 0.35).finished
	await wait(0.5)


func cover_up(phase := -1.0) -> void:
	if phase >= 0.0:
		moon_phase = phase
	covered = false
	Sound.play("paper", -14.0, 0.7)
	brandon.set_art("brandon_eyes")
	brandon.breath = Puppet.Breath.OWN
	brandon.hands_to_band()
	tween_to(GameState, "cover", 0.0, 1.1)
	if is_night:
		cell.show_moon(moon_phase)


func cover_down() -> void:
	covered = true
	Sound.play("paper", -16.0, 0.6)
	brandon.set_art("brandon")
	brandon.breath = Puppet.Breath.HERD
	brandon.hands_to_band()
	tween_to(GameState, "cover", 1.0, 0.45)
	cell.hide_moon(0.3)


## One night passes with nothing new in it.
func night_passes(phase := -1.0) -> void:
	await lights_on()
	await wait(1.2)
	await lights_out(true)
	cover_up(phase)
	await wait(1.4)


# ---- close pictures --------------------------------------------------------

func open(v: Node2D, sec := 0.5) -> void:
	overlay.add_child(v)
	appear(v, sec)
	await wait(sec)


func close(v: Node2D, sec := 0.5) -> void:
	vanish(v, sec)
	await wait(sec)
	v.queue_free()


## A page over the room. The player draws the rest: one press, one stroke, one tap.
func draw_on(page: Page, prompt := "draw") -> void:
	while page.remaining() > 0:
		await press(prompt)
		stroke_sound()
		page.draw_next()
		await wait(0.24)


func stroke_sound() -> void:
	Sound.play("tap_finger", -3.0, randf_range(0.95, 1.05))
	Sound.play("scribble", -13.0, randf_range(0.9, 1.1))


## The player taps: one press, one low tap. `hand` moves if there is one.
func tap_floor(times: int, hand: Hand = null, prompt := "tap") -> void:
	for i in times:
		await press(prompt)
		if hand:
			hand.tap(10)
		Sound.tap_here()
		await wait(0.12)


## "I am here", by the player. When it was rushed nobody answers, and he has to
## try again. Returns once it has been tapped slowly.
func call_out(hand: Hand = null, prompt := "tap") -> void:
	for i in PATIENCE:
		var on_tap := func():
			if hand:
				hand.tap(10)
			Sound.tap_here()
		if await two_slow_taps(prompt, on_tap):
			return
		await wait(2.6)


## Two slow taps by somebody else.
func two_taps(hand: Hand = null, db := 0.0) -> void:
	for i in 2:
		if hand:
			hand.tap(10)
		Sound.tap_here(db)
		if i == 0:
			await wait(0.35)


func his_hand_in(gap: CloseViews.GapView, sec := 0.8) -> void:
	await tween_to(gap.his, "position", CloseViews.GapView.HIS_REST, sec).finished


## A figure on the far side of the low wall.
func wall_view(figure: Node2D, x := 660.0) -> CloseViews.WallView:
	var v := CloseViews.WallView.new()
	v.stand(figure, x)
	v.build_wall()
	return v


## The scientist as Brandon first sees people: tall, and without a face.
func tall_shape(size := 1.35) -> Puppet:
	var p := Puppet.new("player", size)
	p.as_silhouette()
	return p
