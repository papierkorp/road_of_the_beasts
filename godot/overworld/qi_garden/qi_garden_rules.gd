class_name QiGardenRules
extends RefCounted
## The feng shui of the inner world: it mixes the qi vein (`QiVeinRules`, which leads the vein here too) with wishes. Every
## home wants the vein of its Element and the thing of its Kin beside it, and does not want another; a building wants the
## vein of its Element, one thing drawn, and does not want another. All is moved freely. Every number and name is a draft.
##
## A board is one of `QiVeinRules` whose homes also have `wishes`, and besides {things: square → its id in `THINGS`}. A
## wish is {good, kind, id}; `id` names the thing of the kind "thing", "" that of a Kin not known yet. A home may have
## `under`: the Element of the array it stands in, which counts as a vein of it beside the home.
## A board may set its own limits `strong` and `gentle`. What is no home but has wishes (a building) is marked `building`.

## The word for the things that act on the vein and on wishes, in every text of the screen. A decoration is something
## only looked at.
const THING_WORD := "Qi Relic"
## One for each Kin, by its id.
const THINGS := {"kin_flora": "Ancient Spirit Tree", "kin_winged": "Cliff Aerie", "kin_stone": "Rock Arch", "kin_aquatic": "Spring Basin",
		"kin_swarm": "Hive Mound", "kin_beast": "Den under Roots", "kin_spirit": "Stone Gate Shrine", "kin_scaled": "Sunning Stones"}
## From this strength on a vein is strong, up to that one gentle.
const STRONG := 4
const GENTLE := 2
## What a building is drawn to like, and what anyone is drawn to dislike: a "thing" is any of `THINGS`, "piece" a Bend,
## Fork or Lantern, "foreign" a vein of another Element.
const LIKES: Array[String] = ["thing", "thing", "strong", "gentle", "home", "foreign"]
const DISLIKES: Array[String] = ["strong", "gentle", "home", "piece", "foreign", "thing"]
## Wishes that say the same or the contrary of each other are never drawn for one home.
const TALK_OF := {"strong": "strength", "gentle": "strength"}

## Where the vein runs (as `QiVeinRules.flow`); a thing stops it like a rock.
static func flow(board: Dictionary, pieces: Dictionary) -> Dictionary:
	var seen := board.duplicate()
	seen.rocks = board.rocks + board.things.keys()
	return QiVeinRules.flow(seen, pieces)


## Whether a wish is met for a home.
static func is_met(board: Dictionary, pieces: Dictionary, vein: Dictionary, home: Dictionary, wish: Dictionary) -> bool:
	var under: int = home.get("under", QiVeinRules.NONE)
	if under >= 0 and (wish.kind == "element" and under == home.element or wish.kind == "foreign" and under != home.element):
		return true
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
			"thing": met = wish.id != "" and board.things.get(at, "") == wish.id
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
	return "the %s beside it" % THINGS[wish.id] if wish.id != "" else "the %s of its resident's Kin beside it" % THING_WORD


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


## The wishes of a new home. What it likes follows who lives in it (`InnerFengShui.wishes_of`); the thing drawn is for one
## of the Void, which has no Kin's thing of its own.
static func draw_home(rng: RandomNumberGenerator) -> Array[Dictionary]:
	return [{good = true, kind = "element", id = ""}, _wish("thing", true, rng), _draw(DISLIKES, false, rng)]


## The wishes of a new building: its Element, a like and a dislike that do not speak of the same.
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
	return _wish(pool[rng.randi() % pool.size()], good, rng)


static func _wish(kind: String, good: bool, rng: RandomNumberGenerator) -> Dictionary:
	return {good = good, kind = kind, id = THINGS.keys()[rng.randi() % THINGS.size()] if kind == "thing" else ""}
