class_name NxBuild
extends RefCounted
## From one who grows (`Growth`) to what a battle takes: the monster whose Statue and Copies fight (`NxUnit`), the tamer
## with its cards (`NxBattle.new_tamer`). It reads what was learned and changes nothing of it.


## The monster `g` as it fights: everything it has chosen counts.
static func monster(g: Dictionary) -> NxUnit:
	var u := unit(NxContent.species(g.species), Growth.stage_of(g), g.choices)
	for c in u.skills:                    # the Speed that comes with an upgrade
		u.speed += int(c.get("speed", 0))
	u.speed = clampi(u.speed, 1, 100)
	u.rank = Growth.rank_of(g) + (" · %s" % g.preset if g.has("preset") else "")      # which way to play it goes
	return u


## A monster of a species at `stage` with the entries `choices` of a tree (`NxDrawnTree`).
static func unit(sp: NxMonster, stage := 1, choices: Array = []) -> NxUnit:
	var u := NxUnit.new()
	u.species = sp.id
	u.look = NxContent.look(sp.id)
	u.name = sp.display_name
	u.copies = 1
	var base := NxStats.natural(stage)
	u.max_hp = base[0]
	u.movement = base[1]
	u.max_ap = base[2]
	u.power = base[3]
	u.speed = sp.speed
	var own := NxContent.skill(sp.signature)
	if own.kind == &"passive":            # no card: what it is by itself
		_give(u, own.gives, stage < 2)
	else:
		u.skills.append(NxContent.own_card(sp))
	for id in NxContent.innate(sp):
		if id == sp.signature:            # its own skill is its Surge
			continue
		u.skills.append(NxContent.card(id))
		if id == NxContent.attack(sp):
			u.skills[-1]["elem"] = true
		if id == NxContent.strike(sp):
			u.skills[-1]["strike"] = true
	for e: Dictionary in choices:
		if e.kind == "stat":
			_apply_node(u, {effect = e.id, value = e.amount})
			continue
		if not NxContent.known(e.node):       # from an older save: what is gone since gives nothing
			continue
		if e.kind == "active":
			u.skills.append((NxContent.foreign_card if e.side == "foreign" else NxContent.card).call(StringName(e.node.target)))
		for part: Dictionary in [e.node.merged({target = String(NxContent.attack(sp) if e.node.pool == "elem" else NxContent.strike(sp))}, true) if e.node.has("pool") else e.node] + e.node.get("more", []):      # a node may do a second thing
			_apply_node(u, part)
	var taught := NxContent.tree(sp.kin).skills
	for c in u.skills:                     # what the passives of its Kin work on
		c.kin = taught.has(c.id) or c.has("strike")
	NxStats.cap(u)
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
		"damage", "push", "cost", "reach", "shape", "hits", "also", "twist", "uses", "larger", "wider", "heavy":
			for c in u.skills:
				if String(c.id) != String(n.get("target", "")):
					continue
				match n.effect:
					"damage": c.damage += int(n.value)
					"heavy":
						c.cost += int(n.value)
						c.damage += int(n.value)
						c.hits += int(n.value)
					"push": c.push += int(n.value) * (-1 if c.push < 0 else 1)
					"cost": c.cost = maxi(1, c.cost - int(n.value))
					"reach": c.reach += int(n.value)
					"hits": c.hits = int(c.get("hits", 1)) + int(n.value)
					"uses": c.uses += int(n.value)
					"larger": c.larger = int(c.get("larger", 0)) + int(n.value)
					"wider":              # of a pool: one size larger, or further where the skill has a reach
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
static func _give(u: NxUnit, gives: Dictionary, before_foundation := false) -> void:
	for key: String in gives:
		if before_foundation and key in NxContent.BODY_STATS:
			continue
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
