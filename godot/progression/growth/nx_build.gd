class_name NxBuild
extends RefCounted
## From one who grows (`Growth`) to what a battle takes: the monster whose Statue and Copies fight (`NxUnit`), the tamer
## with its cards (`NxBattle.new_tamer`). It reads what was learned and changes nothing of it.


## The monster `g` as it fights; with `all`, with every skill it knows instead of those it carries.
static func monster(g: Dictionary, all := false) -> NxUnit:
	var taken := Growth.active(g)
	var sp := NxContent.species(g.species)
	if not all:
		var equipped := Growth.passives(g)
		for n in Growth.all_nodes(g):
			if Growth.is_passive(n) and not equipped.has(n.id):
				taken.erase(n.id)
	var u := unit(sp, taken, g.specials, StringName(g.get("lotus", "")), Growth.stage_of(g))
	Training.apply(u, g)
	if not all:
		var carried := loadout(g)
		u.skills = u.skills.filter(func(c: Dictionary) -> bool: return c.has("own") or carried.has(c.id))
	for c in u.skills:                    # the Speed that comes with an upgrade: as long as its skill is with it
		u.speed += int(c.get("speed", 0))
	u.speed = clampi(u.speed, 1, 100)
	u.rank = Growth.rank_of(g)
	return u


## The skills a monster carries beside its own one: what it chose, as far as it still knows them and has room; with nothing
## chosen, the first it knows. An attack is always among them: where none was chosen (a save from before that was a choice)
## the first it knows comes in, for the last skill if there is no room.
static func loadout(g: Dictionary) -> Array:
	var known := Growth.known_skills(g)
	var out: Array = g.get("carried", []).filter(func(id: StringName) -> bool: return known.has(id))
	if out.is_empty():
		out = known
	out = out.slice(0, Growth.slots(g))
	var attacks := NxContent.attacks(NxContent.species(g.species))
	if not out.any(func(id: StringName) -> bool: return attacks.has(id)):
		out.push_front(attacks.filter(func(id: StringName) -> bool: return known.has(id))[0])
	return out.slice(0, Growth.slots(g))


## A monster of a species with the nodes `taken` (id → the skill an upgrade goes on).
static func unit(sp: NxMonster, taken: Dictionary, specials: Array = [], lotus: StringName = &"", stage := 1) -> NxUnit:
	var u := NxUnit.new()
	u.species = sp.id
	u.look = NxContent.look(sp.id)
	u.name = sp.display_name
	u.copies = 1
	u.max_hp = NxContent.STATS[&"hp"].start
	u.power = NxContent.STATS[&"power"].start + int(stage >= NxContent.POWER_STAGE)
	u.max_ap = NxContent.AP_START + int(stage >= NxContent.AP_STAGE)
	u.movement = NxContent.STATS[&"movement"].start
	u.speed = sp.speed
	var own := NxContent.skill(sp.signature)
	if own.kind == &"passive":            # no card: what it is by itself
		_give(u, own.gives)
	else:
		u.skills.append(NxContent.card(sp.signature))
		u.skills[-1]["own"] = true
	for id in NxContent.innate(sp):
		u.skills.append(NxContent.card(id))
	var nodes := NxContent.nodes(sp, specials) + NxContent.lotus_nodes(sp, lotus)
	for n in nodes:                       # new skills first, so that an upgrade may go on them
		if taken.has(n.id) and n.effect == "learn" and not u.skills.any(func(c: Dictionary) -> bool: return c.id == StringName(n.target)):
			u.skills.append(NxContent.foreign_card(StringName(n.target)) if String(n.id).begins_with("sp_") else NxContent.card(StringName(n.target)))
	for c in u.skills:
		if c.id == NxContent.attack(sp):
			c.elem = true
		if c.id == NxContent.strike(sp):
			c.strike = true
	for n in nodes:
		if not taken.has(n.id):
			continue
		_apply_node(u, n.merged({target = String(taken[n.id])}, true) if n.has("pool") else n)
		for more: Dictionary in n.get("more", []):      # a node may do a second thing: {effect, target, value}
			_apply_node(u, more)
	var taught := NxContent.tree(sp.kin).skills
	for c in u.skills:                     # what the passives of its Kin work on
		c.kin = taught.has(c.id) or c.has("strike")
		c.first = c.id == taught[0]
		c.special = taught.size() > 2 and c.id == taught[2]
	u.max_ap = mini(u.max_ap, NxContent.AP_MOST)
	u.movement = mini(u.movement, NxContent.STATS[&"movement"].most)
	u.hp = u.max_hp
	return u


## What one node, or one part of it, does to the monster.
static func _apply_node(u: NxUnit, n: Dictionary) -> void:
	if n.has("speed"):
		for c in u.skills:
			if String(c.id) == String(n.target):
				c.speed = int(c.get("speed", 0)) + int(n.speed)
	match n.effect:
		"gift": _give(u, NxContent.gift(StringName(n.target)))
		"hp": u.max_hp += int(n.value)
		"ap": u.max_ap += int(n.value)
		"movement": u.movement += int(n.value)
		"speed": u.speed += int(n.value)
		"copies": u.copies += int(n.value)
		"copy_rounds": u.copy_rounds = maxi(1, u.copy_rounds - int(n.value))
		"power": u.power += int(n.value)
		"statue_moves": u.statue_moves = true
		"trait":
			if not u.traits.has(StringName(n.target)):
				u.traits.append(StringName(n.target))
		"damage", "push", "cost", "reach", "shape", "hits", "also", "twist", "uses", "larger", "wider":
			for c in u.skills:
				if String(c.id) != String(n.get("target", "")):
					continue
				match n.effect:
					"damage": c.damage += int(n.value)
					"push": c.push += int(n.value) * (-1 if c.push < 0 else 1)
					"cost": c.cost = maxi(1, c.cost - int(n.value))
					"reach": c.reach += int(n.value)
					"hits": c.hits = int(c.get("hits", 1)) + int(n.value)
					"uses": c.uses += int(n.value)
					"larger": c.larger = int(c.get("larger", 0)) + int(n.value)
					"wider":              # of a pool: a step larger, or further where the skill has a reach
						if c.kind in NxContent.REACH_KINDS:
							c.reach += int(n.value)
						else:
							c.shape = NxContent.SHAPE_NEXT.get(c.shape, BattleTerms.SPECIAL_NEXT.get(c.shape, c.shape))
					"also": c.also = StringName(n.value)
					"twist": c.twists.append(StringName(n.value))
					"shape":
						if not NxContent.shape_reaches(StringName(n.value), c.shape):      # the wider step stays, whichever was taken first
							c.shape = StringName(n.value)


## Stats and passives a monster has by a skill that is no card.
static func _give(u: NxUnit, gives: Dictionary) -> void:
	for key: String in gives:
		_apply_node(u, {effect = key, value = 0, target = String(gives[key])} if key == "trait" else {effect = key, value = gives[key]})


# ---------------------------------------------------------------- the tamer

## The tamer `g` as a battle takes it: the skills it carries, each changed by the upgrades learned.
static func tamer(g: Dictionary) -> Dictionary:
	var t := NxBattle.new_tamer(g.carried.map(func(id: StringName) -> Dictionary: return tamer_card(g, id)))
	for n in NxContent.tamer_nodes():
		if n.effect == "passive" and g.nodes.has(n.id):
			t.passives.append(StringName(n.value))
	t.actions = Growth.TAMER_ACTIONS[Growth.stage_of(g) - 1]
	return t


## A tamer skill with the upgrades `g` has learned for it.
static func tamer_card(g: Dictionary, id: StringName) -> Dictionary:
	var c := NxContent.tamer_card(id)
	for n in NxContent.tamer_branch(id):
		if not g.nodes.has(n.id):
			continue
		match n.effect:
			"shape": c.shape = StringName(n.value)
			"push": c.push += int(n.value)
			"damage": c.damage += int(n.value)
			"uses": c.uses += int(n.value)
			"flag": c.flags.append(StringName(n.value))
	return c
