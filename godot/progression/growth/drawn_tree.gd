class_name NxDrawnTree
extends RefCounted
## Draws the tree of a monster (docs/battle/monsters.md §6): twelve knots {stage, kind, entries, extra}, a choice for each
## rank. An entry: {id, name, kind: `active`, `passive`, `change` or `stat`, side: the pool it comes from, node, on: the
## skill an upgrade changes, cats}; a stat has its `amount`. `extra` holds what stands beside the two, with a `mark`: ● an upgrade of a
## Technique, open to who has chosen that (`node.needs`), ★ what the talent adds, ⌂ with `home` (`kin` or `elem`), what opens it. A tree is kept with its monster, so what is written here stays readable.

const ORDER := ["skill", "stat", "passive", "skill", "stat", "up",
		"up", "stat", "passive", "up", "up", "mastery"]
## The names of the kinds; `strong` stands only in trees drawn before damage was one upgrade among others.
const KNOTS := {skill = "Technique", stat = "Body", passive = "Passive", strong = "Damage", up = "Upgrade", mastery = "Mastery"}
## The first knot of Core: from here on every monster has the 3 AP a heavy Surge costs.
const CORE := 6
## The skill knots, and the upgrade knot that offers an upgrade for one of the Techniques of each.
const UPGRADED := {0: 6, 3: 9}
## How often a tree is drawn anew when what is left for a home does the same as what its knot offers.
const TRIES := 50


static func draw(sp: NxMonster, rng: RandomNumberGenerator, talent: int) -> Array:
	var knots := []
	for i in TRIES:
		var pool := _pools(sp)
		knots = _knots(sp, pool, rng)
		if sp.element == &"" or _home(knots, sp, pool, rng):      # the Void has no entry of a home
			break
	_talent(knots, sp, rng, talent)
	return knots


## The twelve knots without what talent and home add.
static func _knots(sp: NxMonster, pool: Dictionary, rng: RandomNumberGenerator) -> Array:
	var order := ORDER.duplicate()
	if NxContent.skill(sp.signature).kind == &"passive":
		order[2] = "up"
	# Draw the open skills before pairing. The remainders can only appear at home.
	for side in ["kin", "elem"]:
		for i in mini(2, pool[side].size()):
			pool.skill.append(_take(pool[side], rng))
	var stats := _stats(sp, rng)
	var knots := []
	for at in order.size():
		var kind: String = order[at]
		var entries := []
		if kind == "stat":
			entries = stats.pop_front()
		elif kind == "up":                    # an upgrade of the Strike against one of another skill
			for strike: bool in [true, false]:
				entries.append(_take(pool.up.filter(func(e: Dictionary) -> bool: return (e.on == NxContent.strike(sp)) == strike and opens(e, at)), rng))
				pool.up.erase(entries[-1])
		else:                                 # two; where the pool is too small (the Void) its entries are spread over the knots
			for i in mini(2, ceili(float(pool[kind].size()) / order.slice(at).count(kind))):
				entries.append_array(_take_other(pool[kind], entries, sp, rng))
		knots.append({stage = floori(at / float(NxContent.STEPS)), kind = kind, entries = entries, extra = []})
	pool.skill = pool.kin + pool.elem
	for at: int in UPGRADED:
		var ups := []
		for e: Dictionary in knots[at].entries:
			for n in NxContent.technique_upgrade(StringName(e.node.target)):
				ups.append(_entry(n, e.side, StringName(n.target)))
		if not ups.is_empty():
			knots[UPGRADED[at]].extra.append(_take(ups, rng).merged({mark = "●"}))
		pool.rest.append_array(ups)
	return knots


static func _take(items: Array, rng: RandomNumberGenerator) -> Variant:
	return items.pop_at(rng.randi_range(0, items.size() - 1))


## Whether an entry can stand at knot `at`: a heavy Surge from Core on, the upgrade of a Technique after both skill knots.
static func opens(e: Dictionary, at: int) -> bool:
	return at >= CORE if e.node.get("effect") == "heavy" else at > 3 or not e.node.has("needs")


## Takes an entry that does something else than each of `beside`, in an array; empty if there is none.
static func _take_other(items: Array, beside: Array, sp: NxMonster, rng: RandomNumberGenerator) -> Array:
	var done := beside.map(does.bind(sp))
	var open := items.duplicate()
	while not open.is_empty():
		var e: Dictionary = _take(open, rng)
		if not does(e, sp) in done:
			items.erase(e)
			return [e]
	return []


## What an entry makes of a monster of its species, whatever its name and the Speed that comes with it: two entries that do the
## same are no choice.
static func does(e: Dictionary, sp: NxMonster) -> Array:
	var u := NxBuild.unit(sp, NxContent.STAGES.size(), [e])
	for c in u.skills:
		for i in int(c.get("larger", 0)):     # one size larger, as `NxBattle.widened` has it
			if c.kind in [&"dash", &"leap"]:
				c.reach += 1
			elif NxContent.SHAPE_NEXT.has(c.shape):
				c.shape = NxContent.SHAPE_NEXT[c.shape]
			else:
				c.damage += 1
		for key: String in ["id", "name", "category", "speed", "kin", "larger"]:
			c.erase(key)
	return [u.max_hp, u.movement, u.max_ap, u.power, u.speed, u.copies, u.copy_rounds, u.statue_moves, u.traits, u.skills]


## The kind of knot that offers a node.
static func knot_of(n: Dictionary) -> String:
	if n.get("mastery", false):
		return "mastery"
	if n.effect == "learn":
		return "skill"
	if not _traits(n).is_empty() or n.effect == "gift":
		return "passive"
	return "up"


## The passives a node gives.
static func _traits(n: Dictionary) -> Array:
	return ([n] + n.get("more", [])).filter(func(part: Dictionary) -> bool: return part.effect == "trait").map(func(part: Dictionary) -> String: return part.target)


static func _entry(n: Dictionary, side: String, on: StringName = &"") -> Dictionary:
	var kind := "active" if n.effect == "learn" else "change" if _traits(n).is_empty() and n.effect != "gift" else "passive"
	var suffix := ""
	if n.has("pool"):
		suffix = " (%s)" % BattleTerms.WORDS[&"strike" if side == "kin" else &"surge"][0]
	return {id = String(n.id), name = n.name + suffix, kind = kind, side = side, node = n, on = on,
			cats = NxCategory.of(n).map(func(c: StringName) -> String: return String(NxCategory.group(c)))}


## What the knots of a species draw from, by kind of knot, the skills by `kin` and `elem`; `rest`: the upgrades of Techniques no ● took;
## `given`: the passives it has by itself or can get here, so that none is offered twice.
static func _pools(sp: NxMonster) -> Dictionary:
	var pool := {kin = [], elem = [], skill = [], up = [], passive = [], mastery = [], rest = [], given = []}
	var gives: Dictionary = NxContent.skill(sp.signature).gives
	if gives.has("trait"):
		pool.given.append(String(gives.trait))
	var own := NxContent.own_nodes(sp)
	for n in own:
		if n.get("mastery", false):
			pool.mastery.append(_entry(n, "own"))
			pool.given.append_array(_traits(n))
	for side in ["kin", "elem"]:
		var id := NxContent.strike(sp) if side == "kin" else NxContent.attack(sp)
		for n in NxContent.tree_nodes(sp.kin if side == "kin" else sp.element):
			if n.has("needs"):                # comes with its Technique
				continue
			if n.effect == "learn":
				pool[side].append(_entry(n, side))
			elif n.effect == "trait":
				pool.passive.append(_entry(n, side))
				pool.given.append(n.target)
			elif not n.has("pool"):           # Stasis of the Void
				pool.up.append(_entry(n, side, StringName(n.target)))
			elif NxContent.fits(n, NxContent.own_card(sp) if id == sp.signature else NxContent.card(id)):
				pool.up.append(_entry(n, side, id))
	for n in own:
		if n.get("mastery", false) or _traits(n).any(func(t: String) -> bool: return t in pool.given):
			continue
		pool[knot_of(n)].append(_entry(n, "own", sp.signature if n.target == String(sp.signature) else &""))
		pool.given.append_array(_traits(n))
	return pool


## Offer two different stats each time, by the weights of the species and none so often that natural growth, its body and the steps
## offered pass its most. Keep enough different choices for the last knots.
static func _stats(sp: NxMonster, rng: RandomNumberGenerator) -> Array:
	var odds := NxStats.weights(sp)
	var last := NxStats.natural(4)
	var gives := NxContent.skill(sp.signature).gives
	var room := []
	for i in 4:
		room.append((NxStats.MOST[i] - last[i] - int(gives.get(NxStats.FIELDS[i], 0))) / NxStats.STEP[i])
	var pairs := []
	for later in range(ORDER.count("stat") - 1, -1, -1):
		var options := []
		var weights := PackedFloat32Array()
		for a in 4:
			for b in range(a + 1, 4):
				if room[a] <= 0 or room[b] <= 0:
					continue
				var left := 0
				for i in 4:
					left += mini(room[i] - int(i == a or i == b), later)
				if left >= later * 2:
					options.append([a, b])
					weights.append(odds[a] * odds[b])
		var pair := []
		var selected: Array = options[rng.rand_weighted(weights)]
		if rng.randi_range(0, 1):
			selected.reverse()
		for i: int in selected:
			room[i] -= 1
			pair.append({id = NxStats.FIELDS[i], name = NxStats.step_text(i), amount = NxStats.STEP[i],
					kind = "stat", side = "stat", cats = [], node = {}, on = &""})
		pairs.append(pair)
	return pairs


## Serve the stages with the fewest options first; where all pools are empty an upgrade knot takes one of a Technique (`rest`). The key (Kin or Element) says
## which side the alternative counts for, not which pool supplied it; a positive home opens both.
## False when a stage goes without only because all that is left does what its knots offer already.
static func _home(knots: Array, sp: NxMonster, pool: Dictionary, rng: RandomNumberGenerator) -> bool:
	var keys := ["kin", "kin", "elem", "elem"]
	for stage: int in [3, 0, 1, 2] if knots[2].kind == "up" else [3, 1, 0, 2]:
		var found := []
		var alike := false
		for from: Dictionary in [pool, {up = pool.rest}]:
			var left := func(at: int) -> Array: return from.get(knots[at].kind, []).filter(opens.bind(at))
			var options := range(stage * 3, stage * 3 + 3).filter(func(at: int) -> bool: return not left.call(at).is_empty())
			while found.is_empty() and not options.is_empty():
				var at: int = _take(options, rng)
				found = _take_other(left.call(at), knots[at].entries, sp, rng)
				alike = found.is_empty()
				for e: Dictionary in found:
					from[knots[at].kind].erase(e)
					knots[at].extra.append(e.merged({mark = "⌂", home = _take(keys, rng)}))
		if alike:                             # nothing at all left is another thing: a passive signature can go without, at Foundation mostly
			return false
	return true


## Every skill knot has a foreign Technique more for each step of the talent above the first.
static func _talent(knots: Array, sp: NxMonster, rng: RandomNumberGenerator, talent: int) -> void:
	var foreign := [] if talent < 2 else NxContent.foreign_skills(sp).map(_entry.bind("foreign"))
	for at: int in UPGRADED:
		for i in talent - 1:
			for e: Dictionary in _take_other(foreign, knots[at].entries + knots[at].extra, sp, rng):
				knots[at].extra.append(e.merged({mark = "★"}))
