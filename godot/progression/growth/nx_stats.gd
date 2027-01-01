class_name NxStats
extends RefCounted
## The four stats that grow (docs/battle/monsters.md §6). Every list here is in FIELDS order.

const FIELDS := ["hp", "movement", "ap", "power"]
const LABELS := ["HP", "Movement", "AP", "Power"]
## The start of a species whose data says nothing else (`NxMonster.start`): 2 HP and 1 Power; the whole start is changed here (`tools/sim.gd` tries others), 1 HP and 1 Power at least. Then the most a stat can be, whatever gives it, and the least a
## body knot leaves of it.
static var LEAST: Array = [2, 1, 2, 1]
const MOST := [10, 3, 5, 4]
const FLOOR := [1, 0, 2, 1]
## What a body knot offers. kind: how it gives (`KINDS`) · favours: the stat it is for, two entries of a knot never the same · gives: what each
## stat changes · most: a limit that holds from then on, whatever else raises it. Drafts: 1 AP counts most, 1 Movement, 1 Power
## and 2 HP about two thirds of it.
const BODY: Array[Dictionary] = [
	{id = "body_hp3", kind = "single", favours = "hp", gives = {hp = 3}},
	{id = "body_ap1", kind = "single", favours = "ap", gives = {ap = 1}},
	{id = "body_move1_hp1", kind = "double", favours = "movement", gives = {movement = 1, hp = 1}},
	{id = "body_power1_hp1", kind = "double", favours = "power", gives = {power = 1, hp = 1}},
	{id = "body_ap2", kind = "trade", favours = "ap", gives = {ap = 2, movement = -1, hp = -1}},
	{id = "body_hp5", kind = "trade", favours = "hp", gives = {hp = 5, movement = -1}},
	{id = "body_move2", kind = "trade", favours = "movement", gives = {movement = 2, hp = -1}},
	{id = "body_power2", kind = "trade", favours = "power", gives = {power = 2, hp = -1}},
	{id = "body_ap1_move1", kind = "trade", favours = "ap", gives = {ap = 1, movement = 1, hp = -2}},
	{id = "body_ap2_limit", kind = "limit", favours = "ap", gives = {ap = 2}, most = {hp = 5}},
]
## How often each kind stands at a body knot, before the weights of the species. A limit stands apart: in so many of 100 trees as a third
## entry of the last body knot, where it can take something from somebody.
const KINDS := {single = 1.0, double = 1.0, trade = 2.0, limit = 1.0}
const LIMIT_TREES := 25
const KIND_TEXT := {single = "One stat", double = "Two stats at once", trade = "A trade: more of one, less of another", limit = "More of one and a limit for another"}
## The price of a second Copy by a mastery, a draft: the most HP of each Copy and what their AP change.
const COPY_HP := 3
const COPY_AP := -1
## Natural growth at Foundation, Core and Immortal, the same for all.
const GAINS := [[1, 0, 0, 0], [1, 0, 1, 0], [1, 0, 0, 0]]


## The stats of a monster of the species `sp` at `stage` (1 to 4) (without one: of most of them) before its choices and its own passive.
static func natural(stage: int, sp: NxMonster = null) -> Array:
	var out := FIELDS.map(func(key: String) -> int: return (sp.start if sp != null else {}).get(key, LEAST[FIELDS.find(key)]))
	for gain: Array in GAINS.slice(0, stage - 1):
		for i in FIELDS.size():
			out[i] += gain[i]
	return out


## How often the body knots of a species offer each stat: as its data says, else by its Kin and its Speed.
static func weights(sp: NxMonster) -> Array:
	if not sp.stat_weights.is_empty():
		return sp.stat_weights.duplicate()
	var favoured := [&"kin_stone", &"kin_beast", &"kin_spirit", &"kin_flora"].find(sp.kin)
	if favoured < 0:
		favoured = 1 if sp.speed >= 50 else 3
	var out := [10 + (100 - sp.speed) / 5, 10 + sp.speed / 5, 15, 15]
	out[favoured] += 25
	return out


## The two sides of an entry of a body knot in words: what it gives, what it takes.
static func body_texts(e: Dictionary) -> Array[String]:
	var good: Array[String] = []
	var bad: Array[String] = []
	for key: String in e.gives:
		(good if e.gives[key] > 0 else bad).append("%s %s" % [("%+d" % e.gives[key]).replace("-", "−"), LABELS[FIELDS.find(key)]])
	for key: String in e.get("most", {}):
		bad.append("%s at most %d" % [LABELS[FIELDS.find(key)], e.most[key]])
	return [" · ".join(good), " · ".join(bad)]


static func body_text(e: Dictionary) -> String:
	return " · ".join(body_texts(e).filter(func(t: String) -> bool: return t != ""))


static func cap(u: NxUnit) -> void:
	u.max_hp = mini(u.max_hp, mini(MOST[0], u.hp_most))
	u.movement = mini(u.movement, MOST[1])
	u.max_ap = mini(u.max_ap, MOST[2])
	u.power = mini(u.power, MOST[3])
	u.hp = u.max_hp
