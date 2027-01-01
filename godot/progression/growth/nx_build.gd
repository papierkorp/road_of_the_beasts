class_name NxBuild
extends RefCounted
## From one who grows (`Growth`) to what a battle takes: the monster whose Statue and Copies fight (`NxUnit`), the tamer
## with its cards (`NxBattle.new_tamer`). It reads what was learned and changes nothing of it.


## The monster `g` as it fights: everything it has chosen counts.
static func monster(g: Dictionary) -> NxUnit:
	var u := unit(NxContent.species(g.species), Growth.stage_of(g), g.choices, g.start)
	for c in u.skills:                    # the Speed that comes with an upgrade
		u.speed += int(c.get("speed", 0))
	u.speed = clampi(u.speed, 1, 100)
	u.rank = Growth.rank_of(g) + (" · %s" % g.preset if g.has("preset") else "")      # which way to play it goes
	return u


## A monster of a species at `stage` that began with the cards `start` (`NxBasics.start`; empty: the first there are), with the entries
## `choices` of a tree (`NxDrawnTree`).
static func unit(sp: NxMonster, stage := 1, choices: Array = [], start: Array = []) -> NxUnit:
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
	var own := NxContent.own_skill(sp)
	if own == null:
		pass
	elif own.kind == &"passive":          # no card: what it is by itself
		_give(u, own.gives, stage < 2)
		u.announces = own.announces.duplicate()
	else:
		u.skills.append(NxContent.own_card(sp))
	for card: Dictionary in start if not start.is_empty() else NxBasics.start(sp):
		u.skills.append(NxBasics.card(card.basic, card.pool))
	for e: Dictionary in choices:
		if e.kind == "stat":
			var by := NxDrawnTree.with_body({}, e)
			for key: String in by:
				_apply_node(u, {effect = key, value = by[key]})
			u.hp_most = mini(u.hp_most, int(e.get("most", {}).get("hp", 99)))
			continue
		if e.node.get("mastery", false):
			u.masteries.append({name = e.node.name, text = NxContent.mastery_text(e.node), traits = NxContent.mastery_traits(e.node)})
		if e.node.has("pool"):
			_apply_pool(u, e.node)
			continue
		if e.node.effect == "learn" and e.kind == "active":
			u.skills.append(NxContent.card(StringName(e.node.target)))
			continue
		for part: Dictionary in [e.node] + e.node.get("more", []):      # a node may do a second thing
			_apply_node(u, part)
	NxStats.cap(u)
	return u


## What a card, an upgrade or a mastery of a Kin or an Element does to the monster.
static func _apply_pool(u: NxUnit, n: Dictionary) -> void:
	var pool := StringName(n.pool)
	match n.effect:
		"card": u.skills.append(NxBasics.card(StringName(n.basic), pool))
		"fx":
			for c in u.skills:
				if String(c.id) == String(n.target):
					NxBasics.take(c, pool, NxBasics.named(NxBasics.upgrades_of(pool), n.name))
		"mastery":
			var m := NxBasics.named(NxContent.tree(pool).masteries, n.name)
			for c in u.skills:
				var fx: Dictionary = m.get("on", {}).get(String(c.get("basic", "")), {})
				if c.has("way") or not fx.is_empty() and fx.keys().all(func(key: String) -> bool: return key in NxMarks.FOR_OWN + ["bigger", "further", "least_cover", "coverfree"] or key.begins_with("more_")):
					NxMarks.put(c, fx)
					if not fx.is_empty():
						c.sources.append("%s (%s): %s" % [m.name, NxContent.tree_name(pool), m.text])
			if m.has("effect"):
				_apply_node(u, {effect = m.effect, target = str(m.value), value = m.value})


## What one node, or one part of it, does to the monster.
static func _apply_node(u: NxUnit, n: Dictionary) -> void:
	if n.has("speed"):
		for c in u.skills:
			if String(c.id) == String(n.target):
				c.speed = int(c.get("speed", 0)) + int(n.speed)
	match n.effect:
		"learn": u.skills.append(NxContent.card(StringName(n.target)))
		"hp": u.max_hp += int(n.value)
		"ap": u.max_ap += int(n.value)
		"movement": u.movement += int(n.value)
		"speed": u.speed += int(n.value)
		"copies":
			u.copies += int(n.value)
			u.hp_most = mini(u.hp_most, NxStats.COPY_HP)
			u.max_ap += NxStats.COPY_AP
		"copy_rounds": u.copy_rounds = maxi(1, u.copy_rounds - int(n.value))
		"power": u.power += int(n.value)
		"felled": u.felled = added(u.felled, n.value)
		"announce":
			var its := u.skills.filter(func(c: Dictionary) -> bool: return String(c.id) == String(n.target))
			if its.is_empty():                # of an own thing that is no card: it goes with every attack
				u.announces = added(u.announces, n.value)
			for c: Dictionary in its:
				c.announces = added(c.announces, n.value)
		"trait":
			if not u.traits.has(StringName(n.target)):
				u.traits.append(StringName(n.target))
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


## Two sets of words with a number each, added up.
static func added(had: Dictionary, more: Dictionary) -> Dictionary:
	var out := had.duplicate()
	for key: String in more:
		out[key] = int(out.get(key, 0)) + int(more[key])
	return out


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
