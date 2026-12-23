extends StoryScene
## Days 9, 10 and 11. Three things each: the day, one view of the row with the
## inspector nearer, and one answer to the log. Each is shorter than the last.

const ANSWERS := {9: "Valve fault.", 10: "Recalibration.", 11: "Valve fault."}
const PACE := {9: 1.0, 10: 0.72, 11: 0.5}

var _beat := 9


func build() -> void:
	_beat = GameState.beat()
	fades_in = false
	var hall := RowSet.new()
	hall.set_day(_beat)
	world.add_child(hall)


func run() -> void:
	var pace: float = PACE[_beat]
	await main.say("Day %d. Morning." % GameState.day, "", {"hold": 1.6 * pace})
	Sound.loop("hum", -15.0, 0.4)
	Sound.loop("crowd", -17.0, 0.4)
	await main.fade_in(0.7 * pace)
	await wait(2.2 * pace)
	Sound.here(-3.0)
	await wait(0.35 + 1.5 * pace)
	await main.say(ANSWERS[_beat], "", {"hold": 1.8 * pace})
	GameState.add_guilt(GameState.LOG_RISK)
	main.next()
