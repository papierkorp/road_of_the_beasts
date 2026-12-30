class_name Training
extends RefCounted
## Aptitude sets the natural increases. All monsters can choose from the same training plan.

const NAMES := ["Guardian", "Hunter", "Strategist", "Keeper"]
const FIELDS := ["hp", "movement", "ap", "power"]
const LABELS := ["HP", "Movement", "AP", "Power"]

## Individual weights override the Kin profile. Speed distinguishes species within a Kin: the slow ones are rather Guardians,
## the fast ones Hunters.
static func weights(sp: NxMonster) -> Array:
	if sp.id == &"cragboar":
		return [50, 20, 10, 20]
	if sp.id == &"dustvulture":
		return [15, 50, 20, 15]
	var fav := [&"kin_stone", &"kin_beast", &"kin_spirit", &"kin_flora"].find(sp.kin)
	if fav < 0:
		fav = 1 if sp.speed >= 50 else 3
	var out := [10 + (100 - sp.speed) / 5, 10 + sp.speed / 5, 15, 15]
	out[fav] += 25
	return out


static func draw(sp: NxMonster, rng: RandomNumberGenerator, focus := -1, chance := 0) -> int:
	if focus in range(4) and rng.randi_range(1, 100) <= chance:
		return focus
	var odds := weights(sp).duplicate()
	if focus in range(4) and chance > 0:
		odds[focus] = 0
	var roll := rng.randi_range(1, odds[0] + odds[1] + odds[2] + odds[3])
	for k in 4:
		roll -= int(odds[k])
		if roll <= 0:
			return k
	return 3


const TRADE_STAGE := 3
const EXTRA_MOST := 2
## All values are in FIELDS order. Increases at Foundation, Core and Immortal.
const LEAST := [2, 1, 2, 1]
const GAINS := [
	[[2, 0, 0, 1], [1, 0, 1, 0], [2, 0, 0, 0]],
	[[1, 0, 0, 1], [0, 1, 1, 0], [1, 0, 0, 0]],
	[[1, 0, 0, 1], [1, 0, 1, 0], [0, 0, 1, 0]],
	[[1, 0, 0, 1], [1, 0, 1, 0], [0, 0, 0, 1]],
]
## Each row gives the name, number of uses and four changes. A negative change opens the entry at Core.
const PLAN := [
	["Conditioning", 2, 1, 0, 0, 0], ["Endurance", 2, 0, 1, 0, 0],
	["Discipline", 1, -2, 0, 1, 0], ["Bond", 1, -2, 0, 0, 1],
	["Bulwark", 1, 3, -1, 0, 0], ["Hardening", 1, 3, 0, 0, -1],
	["Footwork", 1, -1, 1, 0, 0], ["Stillness", 1, 3, 0, -1, 0],
]
static var _entries: Array[Dictionary] = []
static var _by_id := {}


static func base(profile: int, stage: int) -> Array:
	var values := LEAST.duplicate()
	for step in range(stage - 1):
		for i in FIELDS.size():
			values[i] += GAINS[profile][step][i]
	return values


static func pool(_profile := 0) -> Array[Dictionary]:
	if _entries.is_empty():
		for row: Array in PLAN:
			var changes := row.slice(2)
			var trade: bool = changes.min() < 0
			var words := PackedStringArray()
			for i in FIELDS.size():
				if changes[i] != 0:
					words.append("%+d %s" % [changes[i], LABELS[i]])
			for k in row[1]:
				var id := "stat_%s_%d" % [row[0].to_snake_case(), k + 1]
				var n := {id = id, name = row[0], tier = TRADE_STAGE if trade else 1, effect = "training",
						needs = "", target = "", value = changes, text = ", ".join(words), trade = trade}
				_entries.append(n)
				_by_id[id] = n
	return _entries


## A trade is paid out of natural growth and training only. Equipment can change without cancelling it.
## When its price can no longer be paid, return the latest trade spending the missing stat.
static func settle(g: Dictionary, taken: Dictionary) -> Array:
	pool()
	var has := base(g.get("profile", 0), Growth.stage_of(g))
	var trades: Array[String] = []
	for id: String in taken:
		if not _by_id.has(id):
			continue
		var n: Dictionary = _by_id[id]
		if n.trade:
			trades.push_front(id)
		for i in FIELDS.size():
			has[i] += n.value[i]
	for i in FIELDS.size():
		if has[i] < LEAST[i]:
			for id in trades:
				if taken.has(id) and _by_id[id].value[i] < 0:
					taken.erase(id)
					return settle(g, taken)
	return has


static func valid(g: Dictionary, n: Dictionary) -> bool:
	if not n.trade:
		return true
	var values := settle(g, Growth.active(g))
	for i in FIELDS.size():
		if values[i] + n.value[i] < LEAST[i]:
			return false
	return true


static func apply(u: NxUnit, taken: Dictionary) -> void:
	for n in pool():
		if taken.has(n.id):
			u.max_hp += n.value[0]
			u.movement += n.value[1]
			u.max_ap += n.value[2]
			u.power += n.value[3]
	u.hp = u.max_hp
