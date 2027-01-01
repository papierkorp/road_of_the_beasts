class_name NxStats
extends RefCounted
## The four stats that grow (docs/battle/monsters.md §6). Every list here is in FIELDS order.

const FIELDS := ["hp", "movement", "ap", "power"]
const LABELS := ["HP", "Movement", "AP", "Power"]
## The start, a trial: 2 HP and 2 Power; the whole start is changed here. Then the most a stat can be, whatever gives it, and one step of a
## body knot.
const LEAST := [2, 1, 2, 2]
const MOST := [10, 3, 5, 4]
const STEP := [2, 1, 1, 1]
## Natural growth at Foundation, Core and Immortal, the same for all.
const GAINS := [[1, 0, 0, 0], [1, 0, 1, 0], [1, 0, 0, 0]]


## The stats of a monster at `stage` (1 to 4) before its choices and its body.
static func natural(stage: int) -> Array:
	var out := LEAST.duplicate()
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


static func step_text(i: int) -> String:
	return "+%d %s" % [STEP[i], LABELS[i]]


static func cap(u: NxUnit) -> void:
	u.max_hp = mini(u.max_hp, MOST[0])
	u.movement = mini(u.movement, MOST[1])
	u.max_ap = mini(u.max_ap, MOST[2])
	u.power = mini(u.power, MOST[3])
	u.hp = u.max_hp
