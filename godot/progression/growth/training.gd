class_name Training
extends RefCounted

const NAMES := ["Guardian", "Hunter", "Strategist", "Keeper"]
const FIELDS := ["hp", "movement", "speed", "ap", "power"]
const LABELS := ["HP", "Movement", "Speed", "AP", "Power"]

## Individual weights override the Kin profile. Speed and HP distinguish species within a Kin.
static func weights(sp: NxMonster) -> Array:
	if sp.id == &"cragboar":
		return [50, 20, 10, 20]
	if sp.id == &"dustvulture":
		return [15, 50, 20, 15]
	var fav := [&"kin_stone", &"kin_beast", &"kin_spirit", &"kin_flora"].find(sp.kin)
	if fav < 0:
		fav = 1 if sp.speed >= 50 else 3
	var out := [10 + 3 * sp.hp, 10 + sp.speed / 5, 15, 15]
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


## Each row: name, minimum stage, repetitions, HP, Movement, Speed, AP, Power.
static var _pools := {}

static func pool(profile: int) -> Array[Dictionary]:
	if _pools.has(profile):
		return _pools[profile]
	var body := 2 if profile == 0 else 1
	var run := 2 if profile == 1 else 1
	var rows := [
		["Conditioning", 1, 3, body, 0, 0, 0, 0],
		["Endurance", 1, 2, 0, run, 0, 0, 0],
		["Reflexes", 1, 3, 0, 0, 3, 0, 0],
		["Footwork", 1, 2, -1, 1, 2, 0, 0],
		["Fortitude", 1, 2, body + 1, 0, -3, 0, 0],
		["Pursuit", 2, 2, -1, 0, 5, 0, 0],
		["Armour", 2, 2, body + 1, -1, 0, 0, 0],
		["Balance", 2, 2, 1, 1, -2, 0, 0],
		["Discipline", 3, 1, -1 if profile == 2 else -3, 0, 0, 1, 0],
		["Bond", 3, 1, -1 if profile == 3 else -2, 0, 0, 0, 1],
		["Poise", 4, 1, body, 0, 2, 0, 0]]
	var out: Array[Dictionary] = []
	for row in rows:
		var words := PackedStringArray()
		for i in FIELDS.size():
			if row[i + 3] != 0:
				words.append("%+d %s" % [row[i + 3], LABELS[i]])
		for k in row[2]:
			var key := "stat_%s_" % row[0].to_lower()
			out.append({id = key + str(k + 1), name = row[0], tier = row[1], effect = "training",
				needs = "" if k == 0 else key + str(k), target = "", value = row.slice(3), text = ", ".join(words)})
	_pools[profile] = out
	return out


static func valid(u: NxUnit, n: Dictionary) -> bool:
	return u.max_hp + n.value[0] >= 2 and u.movement + n.value[1] in range(1, 4) and u.speed + n.value[2] in range(1, 101) and u.max_ap + n.value[3] <= NxContent.AP_MOST


static func apply(u: NxUnit, g: Dictionary) -> void:
	var sp := NxContent.species(g.species)
	var gains := (int(g.rank) + 1) / 4
	# All four milestones grant growth. Heavy species gain HP earlier.
	u.max_hp += (gains + int(sp.hp == 5)) / 2
	u.speed += gains / 2 if sp.hp == 5 else (gains + 1) / 2
	for n in pool(g.get("profile", 0)):
		if g.nodes.has(n.id):
			u.max_hp += n.value[0]
			u.movement += n.value[1]
			u.speed += n.value[2]
			u.max_ap += n.value[3]
			u.power += n.value[4]
	u.hp = maxi(2, u.max_hp)
	u.max_hp = u.hp
	u.movement = clampi(u.movement, 1, 3)
	u.speed = clampi(u.speed, 1, 100)
	u.max_ap = mini(u.max_ap, NxContent.AP_MOST)
