class_name NxBuild
extends RefCounted
## From one who grows (`Growth`) to what a battle takes: the monster whose Statue and Copies fight (`NxUnit`), the tamer
## with its cards (`NxBattle.new_tamer`). It reads what was learned and changes nothing of it.


## The monster `g` as it fights; with `all`, with every skill it knows instead of those it carries.
static func monster(g: Dictionary, all := false) -> NxUnit:
	var carried: Variant = null if all else loadout(g)
	var u := unit(NxContent.species(g.species), g.nodes, g.nature, g.specials, carried, g.talent)
	u.rank = Growth.rank_name(g.rank)
	return u


## The skills a monster carries beside its own and the attack of its Element: what it chose, as far as it still knows them and has room; with
## nothing chosen, the first it knows.
static func loadout(g: Dictionary) -> Array:
	var known := Growth.known_skills(g)
	var out: Array = g.get("carried", []).filter(func(id: StringName) -> bool: return known.has(id))
	return (known if out.is_empty() else out).slice(0, Growth.slots(g))


## The monster of a species with the nodes `taken` (their ids, as an Array or as the keys of a Dictionary).
static func unit(sp: NxMonster, taken, nature: StringName = &"", specials: Array = [], carried: Variant = null, talent := 1) -> NxUnit:
	var u := NxUnit.new()
	u.species = sp.id
	u.look = NxContent.look(sp.id)
	u.name = sp.display_name
	u.max_hp = NxContent.stat_start(nature, &"hp", talent)
	u.max_ap = NxContent.stat_start(nature, &"ap", talent)
	u.movement = NxContent.stat_start(nature, &"movement", talent)
	u.speed = NxContent.stat_start(nature, &"speed", talent)
	var company: Dictionary = NxContent.COMPANIES[sp.company]
	u.copies_start = company.start
	u.copies = company.most
	u.copy_rounds = company.rounds
	u.copy_hp_cap = company.cap
	u.max_hp += int(company.hp)
	u.max_ap += int(company.ap)
	var own := NxContent.skill(sp.signature)
	if own.kind == &"passive":            # no card: what it is by itself
		_give(u, own.gives)
	else:
		u.skills.append(NxContent.card(sp.signature))
		u.skills[-1]["own"] = true
	if NxContent.attack(sp) != &"":
		u.skills.append(NxContent.card(NxContent.attack(sp)))
		u.skills[-1]["elem"] = true
	u.skills.append(NxContent.card(NxContent.first_skill(sp)))
	var nodes := NxContent.nodes(sp, nature, specials)
	for n in nodes:                       # new skills first, so that a node may change a learned skill
		if taken.has(n.id) and n.effect == "learn":
			u.skills.append(NxContent.card(StringName(n.target)))
	for n in nodes:
		if not taken.has(n.id):
			continue
		_apply_node(u, n)
		for more: Dictionary in n.get("more", []):      # a node may do a second thing: {effect, target, value}
			_apply_node(u, more)
	var taught := NxContent.tree(sp.kin).skills
	for c in u.skills:                     # what the passives and masteries of its Kin work on
		c.kin = taught.has(c.id)
		c.first = c.id == taught[0]
		c.special = taught.size() > 2 and c.id == taught[2]
	u.hp = u.max_hp
	u.pace = u.movement
	if carried != null:                   # it knows more than it carries
		u.skills = u.skills.filter(func(c: Dictionary) -> bool: return c.has("own") or c.has("elem") or (carried as Array).has(c.id))
	return u


## What one node, or one part of it, does to the monster.
static func _apply_node(u: NxUnit, n: Dictionary) -> void:
	match n.effect:
		"gift": _give(u, NxContent.gift(StringName(n.target)))
		"hp": u.max_hp += int(n.value)
		"ap": u.max_ap += int(n.value)
		"movement": u.movement += int(n.value)
		"speed": u.speed += int(n.value)
		"copies": u.copies += int(n.value)
		"copies_start": u.copies_start += int(n.value)
		"copy_rounds": u.copy_rounds = maxi(1, u.copy_rounds - int(n.value))
		"statue_hits": u.statue_hits += int(n.value)
		"statue_moves": u.statue_moves = true
		"statue_strides": u.statue_strides = true
		"copy_hp": u.copy_hp_more += int(n.value)
		"trait":
			if not u.traits.has(StringName(n.target)):
				u.traits.append(StringName(n.target))
				if n.target == "brood":
					u.copies += 1
		"damage", "push", "cost", "reach", "shape", "hits", "also", "twist", "uses", "larger":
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
	t.actions = Growth.TAMER_ACTIONS[Growth.stage(g.rank) - 1]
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
