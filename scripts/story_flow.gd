class_name StoryFlow
## The order of the scenes. Part one is a list per day; parts two and three are one list each.

const DAY := ["bathroom", "kitchen", "walk", "console", "cell_block"]
const DAYS := {
	9: ["short_day"], 10: ["short_day"], 11: ["short_day"],
	12: ["bathroom", "kitchen", "walk", "console", "walk_home"],
	13: ["bathroom", "alone"],
}
const LAST_DAY := 13
## Mornings that begin at the kitchen table. By then the wash says nothing new.
## The bathroom is skipped, not taken out of the day, so that older saves still fit.
const FROM_THE_KITCHEN := [4, 5]
const LEDGER := ["manifest", "first_signature", "second_signature", "rule", "the_years"]
const SLIVER := ["fog", "sliver", "pages", "house_and_hand", "mine_knock", "rhythm", "page_in_gap",
	"that", "changing_shape", "halves", "panel", "way_up", "roof", "fence", "door"]

const CARDS := {1: "PART ONE: ROUTINE", 2: "PART TWO: NECESSITY", 3: "PART THREE: COMPANION"}

## Where a game can be started: part, day, step, and the two halves of the name.
## In the order of the story. Parts two and three come after the last day.
const CHAPTERS := [
	[1, 1, 0, "Day 1", "The lever"],
	[1, 2, 0, "Day 2", "The pencil"],
	[1, 3, 0, "Day 3", "Blank pages"],
	[1, 4, 1, "Day 4", "A name"],
	[1, 5, 1, "Day 5", "A house"],
	[1, 6, 0, "Day 6", "The empty seat"],
	[1, 7, 0, "Day 7", "One plate"],
	[1, 8, 0, "Day 8", "A gap in the fence"],
	[1, 9, 0, "Day 9", "Shorter days"],
	[1, 12, 0, "Day 12", "The inspector"],
	[1, 13, 0, "After", "The light"],
	[2, 13, 0, "", "The manifest"],
	[2, 13, 2, "", "The second signature"],
	[3, 13, 0, "", "Fog"],
	[3, 13, 4, "", "Mine. Knock."],
	[3, 13, 7, "", "That."],
	[3, 13, 9, "", "The halves"],
	[3, 13, 11, "", "The way up"],
]

const SCENES := {
	"bathroom": "res://scripts/bathroom.gd",
	"cell_block": "res://scripts/cell_block.gd",
	"kitchen": "res://scripts/part_one/kitchen.gd",
	"walk": "res://scripts/part_one/walk.gd",
	"walk_home": "res://scripts/part_one/walk_home.gd",
	"console": "res://scripts/part_one/console.gd",
	"short_day": "res://scripts/part_one/short_day.gd",
	"alone": "res://scripts/part_one/alone.gd",
	"manifest": "res://scripts/part_two/manifest.gd",
	"first_signature": "res://scripts/part_two/first_signature.gd",
	"second_signature": "res://scripts/part_two/second_signature.gd",
	"rule": "res://scripts/part_two/rule.gd",
	"the_years": "res://scripts/part_two/the_years.gd",
	"fog": "res://scripts/part_three/fog.gd",
	"sliver": "res://scripts/part_three/sliver.gd",
	"pages": "res://scripts/part_three/pages.gd",
	"house_and_hand": "res://scripts/part_three/house_and_hand.gd",
	"mine_knock": "res://scripts/part_three/mine_knock.gd",
	"rhythm": "res://scripts/part_three/rhythm.gd",
	"page_in_gap": "res://scripts/part_three/page_in_gap.gd",
	"that": "res://scripts/part_three/that.gd",
	"changing_shape": "res://scripts/part_three/changing_shape.gd",
	"halves": "res://scripts/part_three/halves.gd",
	"panel": "res://scripts/part_three/panel.gd",
	"way_up": "res://scripts/part_three/way_up.gd",
	"roof": "res://scripts/part_three/roof.gd",
	"fence": "res://scripts/part_three/fence.gd",
	"door": "res://scripts/part_three/door.gd",
	"end_open_door": "res://scripts/endings/open_door.gd",
	"end_routine": "res://scripts/endings/routine.gd",
	"end_empty_cell": "res://scripts/endings/empty_cell.gd",
	"end_still_lines": "res://scripts/endings/still_lines.gd",
	"end_ledger": "res://scripts/endings/ledger.gd",
	"end_asleep": "res://scripts/endings/asleep.gd",
}


static func steps(part: int, beat: int) -> Array:
	match part:
		1: return DAYS.get(beat, DAY)
		2: return LEDGER
		3: return SLIVER
	return []


## Where a day begins.
static func first_step(part: int, beat: int) -> int:
	return 1 if part == 1 and beat in FROM_THE_KITCHEN else 0


static func is_valid(part: int, beat: int, step: int) -> bool:
	return part in [1, 2, 3] and beat >= 1 and beat <= LAST_DAY and step >= 0 and step < steps(part, beat).size()


## The chapter that this place in the story belongs to.
static func chapter_at(part: int, beat: int, step: int) -> int:
	var found := 0
	for i in CHAPTERS.size():
		var c: Array = CHAPTERS[i]
		var day_reached: bool = part > 1 or beat > c[1] or (beat == c[1] and step >= c[2])
		if part > c[0] or (part == c[0] and (day_reached if part == 1 else step >= c[2])):
			found = i
	return found


static func current() -> String:
	return steps(GameState.part, GameState.beat())[GameState.step]


## Move on by one scene. Returns "" while the part goes on, "part" when a new
## part begins, and "end" after the last scene of all.
static func advance() -> String:
	GameState.step += 1
	if GameState.step < steps(GameState.part, GameState.beat()).size():
		return ""
	GameState.step = 0
	if GameState.part == 1 and GameState.beat() < LAST_DAY:
		GameState.day += 1
		GameState.step = first_step(1, GameState.beat())
		return ""
	if GameState.part < 3:
		GameState.part += 1
		return "part"
	return "end"


## The day begins again from the bathroom (he kept the standard dose).
static func repeat_day() -> void:
	GameState.refusals += 1
	GameState.day += 1
	GameState.step = 0
