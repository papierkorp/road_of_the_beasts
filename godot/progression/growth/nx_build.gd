class_name NxBuild
extends RefCounted
## From one who grows (`Growth`) to what a battle takes: the monster whose Statue and Copies fight (`NxUnit`), the tamer
## with its cards (`NxBattle.new_tamer`). It reads what was learned and changes nothing of it.


## The monster `g` as it fights; with `all`, with every skill it knows instead of those it carries.
static func monster(g: Dictionary, all := false) -> NxUnit:
	var carried: Variant = null if all else loadout(g)
	var u := unit(NxContent.species(g.species), g.nodes, g.nature, g.specials, carried)
	u.rank = Growth.rank_name(g.rank)
	return u


## The skills a monster carries beside its own: what it chose, as far as it still knows them and has room; with
## nothing chosen, the first it knows.
static func loadout(g: Dictionary) -> Array:
	var known := Growth.known_skills(g)
	var out: Array = g.get("carried", []).filter(func(id: StringName) -> bool: return known.has(id))
	return (known if out.is_empty() else out).slice(0, Growth.slots(g))


## The monster of a species with the nodes `taken` (their ids, as an Array or as the keys of a Dictionary).
static func unit(sp: NxMonster, taken, nature: StringName = &"", specials: Array = [], carried: Variant = null) -> NxUnit:
	var u := NxUnit.new()
	u.species = sp.id
	u.look = NxContent.look(sp.id)
	u.name = sp.display_name
	u.max_hp = NxContent.stat_start(nature, &"hp")
	u.max_ap = NxContent.stat_start(nature, &"ap")
	u.movement = NxContent.stat_start(nature, &"movement")
	u.speed = NxContent.stat_start(nature, &"speed")
	for s in sp.skills:
		u.skills.append(NxContent.card(s))
		u.skills[-1]["own"] = true
	u.skills.append(NxContent.card(NxContent.first_skill(sp)))
	var nodes := NxContent.nodes(sp, nature, specials)
	if NxContent.stat_start(nature, &"all_instant") > 0:      # a strength like any other: its first step is given
		nodes.append({id = "", effect = "all_instant", target = "", value = NxContent.stat_start(nature, &"all_instant")})
	for n in nodes:                       # new skills first, so that a node may change a learned skill
		if taken.has(n.id) and n.effect == "learn":
			u.skills.append(NxContent.card(StringName(n.target)))
	for n in nodes:
		if n.id != "" and not taken.has(n.id):
			continue
		_apply_node(u, n)
		for more: Dictionary in n.get("more", []):      # a node may do a second thing: {effect, target, value}
			_apply_node(u, more)
	for c in u.skills:                     # what the imprint of its Element works on
		c.kin = NxContent.tree(sp.kin).skills.has(c.id)
	u.hp = u.max_hp
	u.pace = u.movement
	if carried != null:                   # it knows more than it carries
		u.skills = u.skills.filter(func(c: Dictionary) -> bool: return sp.skills.has(c.id) or (carried as Array).has(c.id))
	return u


## What one node, or one part of it, does to the monster.
static func _apply_node(u: NxUnit, n: Dictionary) -> void:
	match n.effect:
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
		"all_instant", "all_announced":
			for c in u.skills:
				var instant: bool = c.kind == &"strike" or c.kind == &"dash"
				var announced: bool = c.kind == &"surge" or c.kind == &"leap"
				if c.damage > 0 and ((n.effect == "all_instant" and instant) or (n.effect == "all_announced" and announced)):
					c.damage += int(n.value)
		"damage", "push", "cost", "reach", "shape", "hits", "also":
			for c in u.skills:
				if String(c.id) != String(n.get("target", "")):
					continue
				match n.effect:
					"damage": c.damage += int(n.value)
					"push": c.push += int(n.value) * (-1 if c.push < 0 else 1)
					"cost": c.cost = maxi(1, c.cost - int(n.value))
					"reach": c.reach += int(n.value)
					"hits": c.hits = int(c.get("hits", 1)) + int(n.value)
					"also": c.also = StringName(n.value)
					"shape":
						if not NxContent.shape_reaches(StringName(n.value), c.shape):      # the wider step stays, whichever was taken first
							c.shape = StringName(n.value)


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
