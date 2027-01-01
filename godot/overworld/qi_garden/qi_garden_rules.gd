class_name QiGardenRules
extends RefCounted
## The qi garden, a trial that mixes the qi vein (`QiVeinRules`, which leads the vein here too) with wishes like those
## of the buildings of the inner world: every home wants the vein of its Element and one thing more beside it, and does
## not want another. Homes, pieces and things are all moved freely. Every number and name is a draft.
##
## A board is one of `QiVeinRules` whose homes also have `wishes`, and besides {things: square → its id in
## `THINGS`, things_stock: id → how many}. A wish is {good, kind, id}; `id` names the thing of the kind "thing".
## A board may set its own limits `strong` and `gentle`. What is no home but has wishes (a building) is marked `building`.

## The word for the things that act on the vein and on wishes, in every text of the screen. A decoration is something
## only looked at; the trial has none.
const THING_WORD := "Qi Relic"
const THINGS := {"bamboo": "Bamboo Clump", "jar": "Flower Jar", "incense": "Incense Burner"}
## From this strength on a vein is strong, up to that one gentle.
const STRONG := 4
const GENTLE := 2
## What is drawn as a like and as a dislike: a "thing" is any of `THINGS`, "piece" a Bend, Fork or Lantern,
## "foreign" a vein of another Element. No thing is disliked: that would cost nothing where all can be moved.
const LIKES: Array[String] = ["thing", "thing", "strong", "gentle", "home", "foreign"]
const DISLIKES: Array[String] = ["strong", "gentle", "home", "piece", "foreign"]
## Wishes that say the same or the contrary of each other are never drawn for one home.
const TALK_OF := {"strong": "strength", "gentle": "strength"}
## [homes, strength]: the Heart may have the strength once so many homes were positive at the same time.
const GROWTH: Array[Array] = [[4, 7], [6, 8], [8, 10]]
## The strength of the Heart a free board begins with.
const START := 6

## The set puzzles, as boards; the free board is the main thing. Each was solved by a search that also moved the homes;
## it found no way with a piece fewer than given.
const PUZZLES: Array[Dictionary] = [
	{name = "One Burner for Two",
			hint = "Both like the Incense Burner, and there is only one.",
			heart = Vector2i(4, 5), turn = 0, strength = 8,
			rocks = [Vector2i(3, 7), Vector2i(0, 7), Vector2i(1, 1), Vector2i(9, 0), Vector2i(4, 0)],
			homes = [
				{at = Vector2i(5, 2), element = 6, wishes = [{good = true, kind = "element", id = ""}, {good = true, kind = "thing", id = "incense"},
						{good = false, kind = "foreign", id = ""}]},
				{at = Vector2i(9, 4), element = 0, wishes = [{good = true, kind = "element", id = ""}, {good = true, kind = "thing", id = "incense"},
						{good = false, kind = "piece", id = ""}]},
			],
			stock = {QiVeinRules.LANTERN + 0: 1, QiVeinRules.LANTERN + 6: 1}, things_stock = {"incense": 1}},
	{name = "Strong and Gentle",
			hint = "A vein grows weaker on its way: who lives early on it, who late?",
			heart = Vector2i(4, 3), turn = 0, strength = 8,
			rocks = [Vector2i(3, 0), Vector2i(10, 3), Vector2i(2, 1), Vector2i(5, 6), Vector2i(0, 3)],
			homes = [
				{at = Vector2i(8, 7), element = 2, wishes = [{good = true, kind = "element", id = ""}, {good = true, kind = "thing", id = "bamboo"},
						{good = false, kind = "strong", id = ""}]},
				{at = Vector2i(10, 2), element = 4, wishes = [{good = true, kind = "element", id = ""}, {good = true, kind = "strong", id = ""},
						{good = false, kind = "foreign", id = ""}]},
			],
			stock = {QiVeinRules.FORK: 1, QiVeinRules.LANTERN + 2: 1, QiVeinRules.LANTERN + 4: 1}, things_stock = {"bamboo": 1}},
	{name = "A Crowded Clump",
			hint = "Two like the Bamboo Clump, but not every home likes company.",
			heart = Vector2i(3, 5), turn = 0, strength = 8,
			rocks = [Vector2i(5, 3), Vector2i(2, 3), Vector2i(7, 7), Vector2i(0, 2), Vector2i(4, 1)],
			homes = [
				{at = Vector2i(3, 0), element = 4, wishes = [{good = true, kind = "element", id = ""}, {good = true, kind = "thing", id = "bamboo"},
						{good = false, kind = "strong", id = ""}]},
				{at = Vector2i(9, 1), element = 5, wishes = [{good = true, kind = "element", id = ""}, {good = true, kind = "thing", id = "bamboo"},
						{good = false, kind = "home", id = ""}]},
				{at = Vector2i(7, 0), element = 2, wishes = [{good = true, kind = "element", id = ""}, {good = true, kind = "thing", id = "incense"},
						{good = false, kind = "home", id = ""}]},
			],
			stock = {QiVeinRules.BEND: 1, QiVeinRules.LANTERN + 2: 1, QiVeinRules.LANTERN + 4: 1, QiVeinRules.LANTERN + 5: 1}, things_stock = {"bamboo": 1, "incense": 1}},
	{name = "Three of Metal",
			hint = "One turn has to be enough for four homes.",
			heart = Vector2i(4, 2), turn = 0, strength = 8,
			rocks = [Vector2i(9, 5), Vector2i(0, 0), Vector2i(9, 2), Vector2i(9, 1), Vector2i(6, 3)],
			homes = [
				{at = Vector2i(6, 5), element = 3, wishes = [{good = true, kind = "element", id = ""}, {good = true, kind = "thing", id = "jar"},
						{good = false, kind = "home", id = ""}]},
				{at = Vector2i(2, 0), element = 3, wishes = [{good = true, kind = "element", id = ""}, {good = true, kind = "thing", id = "jar"},
						{good = false, kind = "foreign", id = ""}]},
				{at = Vector2i(3, 1), element = 5, wishes = [{good = true, kind = "element", id = ""}, {good = true, kind = "home", id = ""},
						{good = false, kind = "gentle", id = ""}]},
				{at = Vector2i(2, 5), element = 3, wishes = [{good = true, kind = "element", id = ""}, {good = true, kind = "thing", id = "bamboo"},
						{good = false, kind = "home", id = ""}]},
			],
			stock = {QiVeinRules.BEND: 1, QiVeinRules.LANTERN + 3: 1, QiVeinRules.LANTERN + 5: 1}, things_stock = {"bamboo": 1, "jar": 1}},
	{name = "Straight On",
			hint = "No Bend, no Fork: everything has to find its place beside one line.",
			heart = Vector2i(4, 5), turn = 0, strength = 8,
			rocks = [Vector2i(0, 3), Vector2i(8, 2), Vector2i(7, 2), Vector2i(7, 6), Vector2i(7, 3)],
			homes = [
				{at = Vector2i(9, 7), element = 2, wishes = [{good = true, kind = "element", id = ""}, {good = true, kind = "thing", id = "jar"},
						{good = false, kind = "gentle", id = ""}]},
				{at = Vector2i(3, 6), element = 3, wishes = [{good = true, kind = "element", id = ""}, {good = true, kind = "thing", id = "jar"},
						{good = false, kind = "gentle", id = ""}]},
				{at = Vector2i(10, 0), element = 2, wishes = [{good = true, kind = "element", id = ""}, {good = true, kind = "thing", id = "bamboo"},
						{good = false, kind = "strong", id = ""}]},
				{at = Vector2i(9, 4), element = 5, wishes = [{good = true, kind = "element", id = ""}, {good = true, kind = "thing", id = "incense"},
						{good = false, kind = "gentle", id = ""}]},
				{at = Vector2i(6, 1), element = 3, wishes = [{good = true, kind = "element", id = ""}, {good = true, kind = "strong", id = ""},
						{good = false, kind = "home", id = ""}]},
			],
			stock = {QiVeinRules.LANTERN + 2: 1, QiVeinRules.LANTERN + 3: 1, QiVeinRules.LANTERN + 5: 1}, things_stock = {"bamboo": 1, "incense": 1, "jar": 1}},
]


## Whether a home, a piece or a thing may be put on a square.
static func is_free(board: Dictionary, pieces: Dictionary, at: Vector2i) -> bool:
	return QiVeinRules.is_free(board, pieces, at) and not board.things.has(at)


## Where the vein runs (as `QiVeinRules.flow`); a thing stops it like a rock.
static func flow(board: Dictionary, pieces: Dictionary) -> Dictionary:
	var seen := board.duplicate()
	seen.rocks = board.rocks + board.things.keys()
	return QiVeinRules.flow(seen, pieces)


## Whether a wish is met for a home.
static func is_met(board: Dictionary, pieces: Dictionary, vein: Dictionary, home: Dictionary, wish: Dictionary) -> bool:
	for at in QiVeinRules.ring(home):
		var cell: Dictionary = vein.cells.get(at, {})
		var runs: bool = not cell.is_empty() and not cell.quenched
		var met := false
		match wish.kind:
			"element": met = runs and cell.element == home.element
			"strong": met = runs and cell.strength >= board.get("strong", STRONG)
			"gentle": met = runs and cell.strength <= board.get("gentle", GENTLE)
			"home":
				var other := QiVeinRules.home_at(board, at)
				met = not other.is_empty() and not other.has("building")
			"thing": met = board.things.get(at, "") == wish.id
			"piece": met = pieces.has(at)
			"foreign": met = runs and cell.element >= 0 and cell.element != home.element
		if met:
			return true
	return false


## How a home stands: {met: for each wish whether it is met, harm: what is bad for every home, in words, harmony: the
## likes met less the dislikes and harms met, mood: 1 positive, 0 neutral, -1 negative}.
static func home_state(board: Dictionary, pieces: Dictionary, vein: Dictionary, home: Dictionary) -> Dictionary:
	var met: Array[bool] = []
	var harmony := 0
	for wish: Dictionary in home.wishes:
		met.append(is_met(board, pieces, vein, home, wish))
		if met[-1]:
			harmony += 1 if wish.good else -1
	var harm: Array = QiVeinRules.home_state(home, vein).bad
	harmony -= harm.size()
	return {met = met, harm = harm, harmony = harmony, mood = 1 if harmony >= 2 else 0 if harmony >= 0 else -1}


static func wish_words(board: Dictionary, home: Dictionary, wish: Dictionary) -> String:
	match wish.kind:
		"element":
			if home.element == QiVeinRules.NOBODY:
				return "a vein of its resident's Element beside it"
			return "a plain vein beside it" if home.element == QiVeinRules.NONE else "a vein of %s beside it" % QiVeinRules.ELEMENTS[home.element]
		"strong": return "a vein of strength %d or more beside it" % board.get("strong", STRONG)
		"gentle": return "a vein of strength %d or less beside it" % board.get("gentle", GENTLE)
		"home": return "a home beside it" if home.has("building") else "another home beside it"
		"piece": return "a Bend, Fork or Lantern beside it"
		"foreign": return "a vein of another Element beside it"
	return "the %s beside it" % THINGS[wish.id]


## The wishes and harms of a home in lines, as it stands by `state` (`home_state`); each begins with a line break.
static func report(board: Dictionary, home: Dictionary, state: Dictionary) -> String:
	var out := ""
	for w in home.wishes.size():
		var wish: Dictionary = home.wishes[w]
		out += "\n%s %s %s" % ["✓" if state.met[w] == wish.good else "○" if wish.good else "▲",
				"likes" if wish.good else "dislikes", wish_words(board, home, wish)]
	for harm: String in state.harm:
		out += "\n▲ " + harm
	return out


## {homes: [positive, neutral, negative], harmony: that of all homes together}.
static func count(board: Dictionary, pieces: Dictionary, vein: Dictionary) -> Dictionary:
	var homes: Array[int] = [0, 0, 0]
	var sum := 0
	for h: Dictionary in board.homes:
		var state := home_state(board, pieces, vein, h)
		homes[1 - int(state.mood)] += 1
		sum += int(state.harmony)
	return {homes = homes, harmony = sum}


## The strength the Heart may have after `positive` homes were positive at the same time, if not more before.
static func grown(strength: int, positive: int) -> int:
	for step in GROWTH:
		if positive >= step[0]:
			strength = maxi(strength, step[1])
	return strength


static func draw_wishes(rng: RandomNumberGenerator) -> Array[Dictionary]:
	var out: Array[Dictionary] = [{good = true, kind = "element", id = ""}]
	var like := _draw(LIKES, true, rng)
	var dislike := _draw(DISLIKES, false, rng)
	while TALK_OF.get(like.kind, like.kind + like.id) == TALK_OF.get(dislike.kind, dislike.kind + dislike.id):
		dislike = _draw(DISLIKES, false, rng)
	out.append(like)
	out.append(dislike)
	return out


static func _draw(pool: Array[String], good: bool, rng: RandomNumberGenerator) -> Dictionary:
	var kind := pool[rng.randi() % pool.size()]
	return {good = good, kind = kind, id = THINGS.keys()[rng.randi() % THINGS.size()] if kind == "thing" else ""}


static func free_board(rng: RandomNumberGenerator) -> Dictionary:
	var board := {heart = Vector2i(rng.randi_range(2, 4), rng.randi_range(2, 5)), turn = 0, strength = START, rocks = [],
			homes = [], stock = {QiVeinRules.BEND: 1, QiVeinRules.FORK: 0}, things = {}, things_stock = {}}
	for i in 5:
		var at := _random_square(board, {}, rng)
		if at != board.heart + QiVeinRules.DIRS[0]:
			board.rocks.append(at)
	add_home(board, {}, rng)
	return board


## Puts one more home on the board, with its wishes and a little stock: a Bend or a Fork by turns, and the
## Lantern of its Element and the thing it likes if the board has none yet. So homes have to share.
static func add_home(board: Dictionary, pieces: Dictionary, rng: RandomNumberGenerator) -> void:
	var at := _random_square(board, pieces, rng)
	if at == Vector2i(-1, -1):
		return
	var element := rng.randi_range(0, QiVeinRules.ELEMENTS.size() - 1)
	var wishes := draw_wishes(rng)
	while board.homes.is_empty() and wishes[1].kind in ["home", "foreign"]:   # the first is alone, with one Lantern
		wishes = draw_wishes(rng)
	board.homes.append({at = at, element = element, wishes = wishes})
	board.stock[QiVeinRules.FORK if board.homes.size() % 2 == 0 else QiVeinRules.BEND] += 1
	board.stock[QiVeinRules.LANTERN + element] = 1
	if wishes[1].kind == "thing":
		board.things_stock[wishes[1].id] = 1


static func _random_square(board: Dictionary, pieces: Dictionary, rng: RandomNumberGenerator) -> Vector2i:
	for i in 200:
		var at := Vector2i(rng.randi_range(0, QiVeinRules.SIZE.x - 1), rng.randi_range(0, QiVeinRules.SIZE.y - 1))
		if is_free(board, pieces, at):
			return at
	return Vector2i(-1, -1)
