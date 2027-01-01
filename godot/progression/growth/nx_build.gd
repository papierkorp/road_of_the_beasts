class_name NxBuild
extends RefCounted
## From one who grows (`Growth`) to what a battle takes: the monster whose Statue and Copies fight (`NxUnit`), the tamer
## with its cards (`NxBattle.new_tamer`). It reads what was learned and changes nothing of it.


## The monster `g` as it fights: everything it has chosen counts.
static func monster(g: Dictionary) -> NxUnit:
	var u := unit(NxContent.species(g.species), Growth.stage_of(g), g.choices, g.start)
	for c in u.skills:                    # the Speed that comes with its marks
		u.speed += int(c.speed)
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
	var base := NxStats.natural(stage, sp)
	u.max_hp = base[0]
	u.movement = base[1]
	u.max_ap = base[2]
	u.power = base[3]
	u.speed = sp.speed
	for key: String in NxContent.gives_of(sp):      # what it is by itself; what it adds to its stats from Foundation on
		if stage >= 2 or not key in NxContent.BODY_STATS:
			_give(u, key, NxContent.gives_of(sp)[key])
	for s: Dictionary in start if not start.is_empty() else NxBasics.start(sp):
		u.skills.append(NxBasics.card(s.base, s.pool, s.mark))
		_beside(u, NxBasics.mark(s.pool, s.mark))
	for e: Dictionary in choices:
		if e.kind == "stat":
			var by := NxDrawnTree.with_body({}, e)
			for key: String in by:
				_give(u, key, by[key])
			u.hp_most = mini(u.hp_most, int(e.get("most", {}).get("hp", 99)))
			continue
		match e.node.effect:
			"card":
				u.skills.append(NxBasics.card(StringName(e.node.base), StringName(e.node.pool), e.node.mark))
				_beside(u, NxBasics.mark_of(e.node))
			"mark":
				for c in u.skills:
					if String(c.id) == String(e.node.target):
						NxBasics.take(c, StringName(e.node.pool), NxBasics.mark_of(e.node))
				_beside(u, NxBasics.mark_of(e.node))
			"mastery": _master(u, e.node)
			_: _give(u, e.node.effect, e.node.target if e.node.effect == "trait" else e.node.value)
	NxStats.cap(u)
	return u


## What a mark on a card gives the whole monster beside (Searing: something for who fells it).
static func _beside(u: NxUnit, m: Dictionary) -> void:
	if m.has("on"):
		for part: Dictionary in NxBasics.parts(m):
			_give(u, part.effect, part.value)


## A mastery: what it changes on every card it goes on, and what it gives the monster.
static func _master(u: NxUnit, n: Dictionary) -> void:
	var m := NxBasics.mastery_of(n)
	u.masteries.append({name = m.name, text = m.text, traits = NxContent.mastery_traits(n)})
	for c in u.skills:
		if c.basic != &"" and m.has("on"):
			NxMarks.master(c, NxBasics.words(m, c.base))
	for part: Dictionary in NxBasics.parts(m):
		_give(u, part.effect, part.value)


## Gives the monster something beside its cards: a stat, a passive, a card that is no basic skill, something for its Statue.
static func _give(u: NxUnit, effect: String, value: Variant) -> void:
	match effect:
		"learn": u.skills.append(NxContent.card(StringName(value)))
		"trait":
			if not u.traits.has(StringName(value)):
				u.traits.append(StringName(value))
				u.max_hp += int(StringName(value) == &"hardy")      # Hardy: 1 HP more for good
		"hp": u.max_hp += int(value)
		"ap": u.max_ap += int(value)
		"movement": u.movement += int(value)
		"speed": u.speed += int(value)
		"power": u.power += int(value)
		"copies":
			u.copies += int(value)
			u.hp_most = mini(u.hp_most, NxStats.COPY_HP)
			u.max_ap += NxStats.COPY_AP
		"copy_rounds": u.copy_rounds = maxi(1, u.copy_rounds - int(value))
		"felled": u.felled = NxMarks.added(u.felled, value)
		"announce": u.announces = NxMarks.added(u.announces, value)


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
