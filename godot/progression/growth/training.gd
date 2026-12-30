class_name Training
extends RefCounted
## What a monster trains (docs/battle/monsters.md): each aptitude (`NAMES`) has two pools of its own, one that only gives for
## the first four trainings, one of trades for the last four. An entry is taken once; how far a stat goes is what the pool holds.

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


## The stage from which its trainings are trades, and the trainings before it.
const TRADE_STAGE := 3
const SIMPLE_MOST := 4
## The trainings the world gives at most; each comes out of the pool of the stage it is at.
const EXTRA_MOST := 2
## No price takes a stat below this: HP, Movement, AP, Power.
const LEAST := [2, 1, 2, 1]
## The pools by aptitude, first the simple one, then the trades. Each row: name, HP, Movement, AP, Power. The numbers are drafts.
const POOLS := [
	[[["Conditioning", 1, 0, 0, 0], ["Conditioning", 1, 0, 0, 0], ["Conditioning", 1, 0, 0, 0], ["Conditioning", 1, 0, 0, 0],
		["Toughness", 2, 0, 0, 0], ["Endurance", 0, 1, 0, 0]],
	[["Bulwark", 3, -1, 0, 0], ["Armour", 2, -1, 0, 0], ["Hardening", 3, 0, 0, -1],
		["Bond", -1, 0, 0, 1], ["Discipline", -3, 0, 1, 0], ["Footwork", -2, 1, 0, 0]]],
	[[["Conditioning", 1, 0, 0, 0], ["Conditioning", 1, 0, 0, 0], ["Conditioning", 1, 0, 0, 0], ["Conditioning", 1, 0, 0, 0],
		["Endurance", 0, 1, 0, 0], ["Endurance", 0, 1, 0, 0]],
	[["Footwork", -1, 1, 0, 0], ["Armour", 2, -1, 0, 0], ["Bulwark", 3, -1, 0, 0],
		["Hardening", 2, 0, 0, -1], ["Discipline", -2, 0, 1, 0], ["Bond", -2, 0, 0, 1]]],
	[[["Conditioning", 1, 0, 0, 0], ["Conditioning", 1, 0, 0, 0], ["Conditioning", 1, 0, 0, 0], ["Conditioning", 1, 0, 0, 0],
		["Endurance", 0, 1, 0, 0], ["Focus", 0, 0, 1, 0]],
	[["Footwork", -1, 1, 0, 0], ["Armour", 2, -1, 0, 0], ["Hardening", 2, 0, 0, -1],
		["Bond", -1, 0, 0, 1], ["Stillness", 4, 0, -1, 0], ["Devotion", 1, 0, -1, 1]]],
	[[["Conditioning", 1, 0, 0, 0], ["Conditioning", 1, 0, 0, 0], ["Conditioning", 1, 0, 0, 0], ["Conditioning", 1, 0, 0, 0],
		["Endurance", 0, 1, 0, 0], ["Communion", 0, 0, 0, 1]],
	[["Bond", -1, 0, 0, 1], ["Rooted Bond", 0, -1, 0, 1], ["Armour", 2, -1, 0, 0],
		["Hardening", 3, 0, 0, -1], ["Footwork", -2, 1, 0, 0], ["Discipline", -2, 0, 1, 0]]]]

static var _pools := {}
static var _trade_ids := {}


static func pool(profile: int) -> Array[Dictionary]:
	if _pools.has(profile):
		return _pools[profile]
	var out: Array[Dictionary] = []
	for kind in 2:
		var count := {}
		for row: Array in POOLS[profile][kind]:
			count[row[0]] = count.get(row[0], 0) + 1
			var words := PackedStringArray()
			for i in FIELDS.size():
				if row[i + 1] != 0:
					words.append("%+d %s" % [row[i + 1], LABELS[i]])
			out.append({id = "stat_%s_%d" % [row[0].to_snake_case(), count[row[0]]], name = row[0], tier = TRADE_STAGE if kind == 1 else 1,
				effect = "training", needs = "", target = "", value = row.slice(1), text = ", ".join(words), trade = kind == 1})
	_pools[profile] = out
	return out


## Whether the training `id` is a trade.
static func is_trade(id: String) -> bool:
	if _trade_ids.is_empty():
		for profile in POOLS.size():
			for n in pool(profile):
				_trade_ids[n.id] = n.trade
	return _trade_ids.get(id, false)


## Whether nothing it costs goes below `LEAST`.
static func valid(u: NxUnit, n: Dictionary) -> bool:
	var has := [u.max_hp, u.movement, u.max_ap, u.power]
	return range(4).all(func(i: int) -> bool: return n.value[i] >= 0 or has[i] + n.value[i] >= LEAST[i])


## Gives back the trades learned last until no stat lies below `LEAST`: for a save from other values, or when something that
## made room for them is forgotten.
static func settle(g: Dictionary) -> void:
	var u := NxBuild.unit(NxContent.species(g.species), Growth.active(g), g.specials, StringName(g.get("lotus", "")), Growth.stage_of(g))
	while true:
		var has := [u.max_hp, u.movement, u.max_ap, u.power]
		var last := ""
		for id: String in g.nodes:
			for n in pool(g.get("profile", 0)):
				if n.id == id:
					last = id if n.trade else last
					for i in 4:
						has[i] += n.value[i]
		if last == "" or range(4).all(func(i: int) -> bool: return has[i] >= LEAST[i]):
			return
		g.nodes.erase(last)


static func apply(u: NxUnit, g: Dictionary) -> void:
	for n in pool(g.get("profile", 0)):
		if g.nodes.has(n.id):
			u.max_hp += n.value[0]
			u.movement += n.value[1]
			u.max_ap += n.value[2]
			u.power += n.value[3]
	u.max_hp = maxi(LEAST[0], u.max_hp)      # a passive that gave some and rests now
	u.hp = u.max_hp
	u.movement = maxi(LEAST[1], u.movement)
	u.max_ap = maxi(LEAST[2], u.max_ap)
	u.power = maxi(LEAST[3], u.power)
