class_name Training
extends RefCounted
## Natural growth, the aptitude and training (docs/battle/monsters.md §6). A training is one step on a stat, or two steps on
## one and one step less on another. A step is 2 HP, 1 Movement, 1 AP or 1 Power.

const NAMES := ["Guardian", "Hunter", "Strategist", "Keeper"]
const FIELDS := ["hp", "movement", "ap", "power"]
const LABELS := ["HP", "Movement", "AP", "Power"]
## The name of a training that raises a stat, in FIELDS order.
const WORDS := ["Vitality", "Swiftness", "Focus", "Firm Stone"]

## Its own weights in the data go first. Else Speed distinguishes species within a Kin: the slow ones are rather
## Guardians, the fast ones Hunters.
static func weights(sp: NxMonster) -> Array:
	if not sp.aptitude_weights.is_empty():
		return sp.aptitude_weights.duplicate()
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


const EXTRA_MOST := 2
## All values are in FIELDS order. The start, which is the least a stat can be; the most it can be at the end, with
## everything together; the size of one step.
const LEAST := [2, 1, 2, 1]
const MOST := [10, 3, 5, 4]
const STEP := [2, 1, 1, 1]
## Natural growth at Foundation, Core and Immortal, the same for all.
const GAINS := [[1, 0, 0, 0], [1, 0, 1, 0], [1, 0, 0, 0]]
## The aptitude gives one step of its stat at Foundation: Guardian HP, Hunter Movement, Strategist AP, Keeper Power.
const APTITUDE_STAT := [0, 1, 2, 3]
## How often one training can be taken: every training a monster can have.
const USES := 4 + EXTRA_MOST
static var _entries: Array[Dictionary] = []
static var _by_id := {}


static func base(profile: int, stage: int) -> Array:
	var values := LEAST.duplicate()
	for step in range(stage - 1):
		for i in FIELDS.size():
			values[i] += GAINS[step][i]
	if stage >= 2 and profile >= 0:        # a drawn tree has no aptitude
		var i: int = APTITUDE_STAT[clampi(profile, 0, 3)]
		values[i] += STEP[i]
	return values


static func _entry(name: String, changes: Array, trade: bool, k: int, key: String) -> Dictionary:
	var words := PackedStringArray()
	for i in FIELDS.size():
		if changes[i] != 0:
			words.append("%+d %s" % [changes[i], LABELS[i]])
	return {id = "stat_%s_%d" % [key, k + 1], name = name, tier = 1, effect = "training", needs = "", target = "",
			value = changes, text = ", ".join(words), trade = trade}


## One step on a stat, then two steps on one for one step of another; each as often as there are trainings.
static func pool(_profile := 0) -> Array[Dictionary]:
	if _entries.is_empty():
		var rows := []
		for i in FIELDS.size():
			var changes := [0, 0, 0, 0]
			changes[i] = STEP[i]
			rows.append([WORDS[i], changes, false, FIELDS[i]])
		for i in FIELDS.size():
			for j in FIELDS.size():
				if i != j:
					var changes := [0, 0, 0, 0]
					changes[i] = 2 * STEP[i]
					changes[j] = -STEP[j]
					rows.append(["%s over %s" % [WORDS[i], WORDS[j]], changes, true, "%s_for_%s" % [FIELDS[i], FIELDS[j]]])
		for row: Array in rows:
			for k in USES:
				var n := _entry(row[0], row[1], row[2], k, row[3])
				_entries.append(n)
				_by_id[n.id] = n
	return _entries


## What training adds up to, in FIELDS order.
static func trained(taken: Dictionary) -> Array:
	pool()
	var out := [0, 0, 0, 0]
	for id: String in taken:
		if _by_id.has(id):
			for i in FIELDS.size():
				out[i] += _by_id[id].value[i]
	return out


## A trade is paid out of natural growth and training only, down to the start; nothing goes above the most a stat can be
## at Immortal. Where that no longer holds, the latest training that breaks it goes.
static func settle(g: Dictionary, taken: Dictionary) -> Array:
	pool()
	var has := base(g.get("profile", 0), Growth.stage_of(g))
	var last := base(g.get("profile", 0), 4)
	var plus := trained(taken)
	var order: Array[String] = []
	for id: String in taken:
		if _by_id.has(id):
			order.push_front(id)
	for i in FIELDS.size():
		var low: bool = has[i] + plus[i] < LEAST[i]
		var high: bool = last[i] + plus[i] > MOST[i]
		if low or high:
			for id in order:
				if low and _by_id[id].value[i] < 0 or high and _by_id[id].value[i] > 0:
					taken.erase(id)
					return settle(g, taken)
	for i in FIELDS.size():
		has[i] += plus[i]
	return has


static func valid(g: Dictionary, n: Dictionary) -> bool:
	var taken := Growth.active(g).duplicate()
	var has := settle(g, taken)
	var last := base(g.get("profile", 0), 4)
	var plus := trained(taken)
	for i in FIELDS.size():
		if has[i] + n.value[i] < LEAST[i] or n.value[i] > 0 and last[i] + plus[i] + n.value[i] > MOST[i]:
			return false
	return true


static func apply(u: NxUnit, taken: Dictionary) -> void:
	var plus := trained(taken)
	u.max_hp += plus[0]
	u.movement += plus[1]
	u.max_ap += plus[2]
	u.power += plus[3]
	u.hp = u.max_hp


## No stat goes above its most, whatever gives it.
static func cap(u: NxUnit) -> void:
	u.max_hp = mini(u.max_hp, MOST[0])
	u.movement = mini(u.movement, MOST[1])
	u.max_ap = mini(u.max_ap, MOST[2])
	u.power = mini(u.power, MOST[3])
	u.hp = mini(u.hp, u.max_hp)
