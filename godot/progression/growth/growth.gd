class_name Growth
extends RefCounted
## How a monster (docs/battle/monsters.md §6) and the tamer (tamer.md §2) grow. `NxBuild` makes the fighter.
##
## One who grows is a Dictionary. A monster: {species, talent: 1 to 3, start: the two cards it began with (`NxBasics.start`), tree: drawn once (`NxDrawnTree`), rank: 0 to `MAX_RANK`,
## a choice for each, choices: the entries taken, one a knot from the first on, preset: the way it follows, if it does, build: 0 or 1,
## which of its two builds it has now, other: the other one {choices, preset}, heart: it is bound to the Heart of the World}.
## The tamer: {tamer = true, rank: its steps from 0, skills: learned, nodes: id → "", rises: both in the order learned, carried: the
## skills it takes into a battle, harmony: the rises its Pavilion gives}.
## `fits` is what helps now. A monster: `home`, whether it lives in a positive one or at the Heart; the tamer: `harmony`.
## {} where nobody asks for a home (the battle setup, wild ones).

const MAX_RANK := 12
const TAMER_MAX_RANK := 15
## What opens the ⌂ entries of a monster and its second build, in words.
const HOME := "a positive home"
## What the Heart gives the monster bound to it.
const HEART_FITS := {"home": true}
## The rises of the tamer for each step.
const TAMER_RISES := 1
## Skills a tamer carries into a battle and skills it may use in one, by stage.
const TAMER_SLOTS: Array[int] = [1, 2, 2, 3]
const TAMER_ACTIONS: Array[int] = [1, 1, 2, 2]
## Passives a monster can choose.
const PASSIVES := 3
## The two ways to play a monster written down: what one wants most, by the basic skill an entry is or changes, by `own` (its own pool) or
## `passive`; `stats` likewise for its body.
const WAYS: Array[Dictionary] = [
	{name = "Hunter", text = "Goes after Copies: Strikes, and what brings it to them.", stats = ["ap", "movement", "hp", "power"], wants = ["own", "strike", "pull", "push", "move", "swap", "passive", "strengthen", "place", "surge"]},
	{name = "Besieger", text = "Announces at Statues and lasts while it waits.", stats = ["hp", "power", "ap", "movement"], wants = ["own", "surge", "strengthen", "push", "passive", "place", "pull", "swap", "strike", "move"]},
]
## Passives of the tamer only a player can use.
const FOR_PLAYERS: Array[String] = ["quick", "slot"]


static func is_tamer(g: Dictionary) -> bool:
	return g.get("tamer", false)


static func name_of(g: Dictionary) -> String:
	return "Tamer" if is_tamer(g) else NxContent.species(g.species).display_name


# ---------------------------------------------------------------- steps and stages

## The stage, 1 to 4. A monster breaks through with every third choice; the last step of a stage of the tamer already belongs
## to the next one.
static func stage_of(g: Dictionary) -> int:
	return mini(4, 1 + (int(g.rank) + 1) / NxContent.TAMER_STEPS if is_tamer(g) else 1 + int(g.rank) / NxContent.STEPS)


static func max_rank_of(g: Dictionary) -> int:
	return TAMER_MAX_RANK if is_tamer(g) else MAX_RANK


static func rank_of(g: Dictionary) -> String:
	var stage := NxContent.STAGES[stage_of(g) - 1]
	if not is_tamer(g):
		return "Immortal Completion" if g.rank == MAX_RANK else "%s · %d" % [stage, g.rank]
	return "Immortal Peak" if g.rank == TAMER_MAX_RANK else "%s %s" % [stage, ["Lower", "Middle", "High", "Breakthrough"][g.rank % NxContent.TAMER_STEPS]]


## The rank of a tamer who goes with monsters of `rank`: the same stage, as far along in it, both complete together.
static func tamer_rank(rank: int) -> int:
	return TAMER_MAX_RANK if rank >= MAX_RANK else rank + maxi(0, rank / NxContent.STEPS - 1)


## What has been earned: choices of a monster, rises of the tamer.
static func total(g: Dictionary, fits := {}) -> int:
	return TAMER_RISES * (g.rank + 1) + int(fits.get("harmony", g.get("harmony", 0))) if is_tamer(g) else int(g.rank)


static func spent(g: Dictionary) -> int:
	return g.nodes.size() + g.skills.size() if is_tamer(g) else g.choices.size()


static func left(g: Dictionary, fits := {}) -> int:
	return total(g, fits) - spent(g)


## Takes back what a lower rank no longer gives, the last learned first.
static func trim(g: Dictionary) -> void:
	if is_tamer(g):
		_trim_tamer(g)
		return
	g.rank = clampi(g.rank, 0, MAX_RANK)
	for build: Dictionary in [g, g.other] if g.has("other") else [g]:
		if build.choices.size() > g.rank:
			build.choices.resize(g.rank)
			build.erase("preset")


# ---------------------------------------------------------------- a monster and its tree

## A new monster that has chosen nothing; its talent (1 to 3) is drawn unless it is given.
static func fresh(species: StringName, rng: RandomNumberGenerator, rank := 0, talent := 0) -> Dictionary:
	if talent == 0:
		talent = random_talent(rng)
	var sp := NxContent.species(species)
	var start := NxBasics.start(sp, rng)
	return {species = species, talent = talent, start = start, tree = NxDrawnTree.draw(sp, rng, talent, start),
			rank = clampi(rank, 0, MAX_RANK), choices = []}


## Whether all that one who was kept names is in the game.
static func known(g: Dictionary) -> bool:
	if is_tamer(g):
		var nodes := NxContent.tamer_nodes().map(func(n: Dictionary) -> String: return n.id)
		return g.skills.all(func(id: StringName) -> bool: return NxContent.tamer_skill(id) != null) and g.nodes.keys().all(func(id: String) -> bool: return nodes.has(id))
	return NxContent.species(g.species) != null and g.start.all(func(s: Dictionary) -> bool: return s.has("base") and NxBasics.known(s.merged({effect = "card"}))) \
			and g.tree.all(func(k: Dictionary) -> bool: return (k.entries + k.extra).all(func(e: Dictionary) -> bool: return e.node.is_empty() or NxContent.known(e.node)))


## The talent of a new monster: 1 to 3, the higher the rarer.
static func random_talent(rng: RandomNumberGenerator) -> int:
	return rng.rand_weighted(NxContent.TALENT_ODDS) + 1


static func tree_locked(entry: Dictionary, fits: Dictionary) -> bool:
	return entry.has("home") and not fits.get("home", false)


## The entry an upgrade waits for, by name, or "": nobody takes one for what it has not chosen.
static func tree_needs(g: Dictionary, entry: Dictionary) -> String:
	var id: String = entry.node.get("needs", "")
	return "" if id == "" or g.choices.any(func(e: Dictionary) -> bool: return e.id == id) else entry.node.asks


## Why what it chose at the body knots before shuts the entry of the knot `at`, or "". A card that costs the own Copy is shut only once
## all choices before it are made, as Power may still come.
static func body_shuts(g: Dictionary, entry: Dictionary, at: int) -> String:
	var priced := NxDrawnTree.costs_copy(entry)
	if not entry.has("gives") and not (priced and g.choices.size() >= at):
		return ""
	var had := {}
	for e: Dictionary in g.choices.slice(0, at):
		if e.kind == "stat":
			had = NxDrawnTree.with_body(had, e)
	var sp := NxContent.species(g.species)
	return NxDrawnTree.price_why(sp, had) if priced else NxDrawnTree.body_why(sp, entry, at, had)


## Why `entry` cannot be taken now, or "".
static func tree_why(g: Dictionary, entry: Dictionary, fits := {}) -> String:
	if left(g) <= 0:
		return "no choice left"
	var knot: Dictionary = g.tree[g.choices.size()]
	if not knot.entries.has(entry) and not knot.extra.has(entry):
		return "choose at the next knot"
	if tree_locked(entry, fits):
		return "needs " + HOME
	if tree_needs(g, entry) != "":
		return "needs " + tree_needs(g, entry)
	if body_shuts(g, entry, g.choices.size()) != "":
		return body_shuts(g, entry, g.choices.size())
	if entry.kind == "mark":
		var why := NxBasics.why(card_of(g, entry.on), NxBasics.mark_of(entry.node))
		if why != "":
			return why
	if entry.kind == "passive" and g.choices.filter(func(e: Dictionary) -> bool: return e.kind == "passive").size() >= PASSIVES:
		return "it has %d passives" % PASSIVES
	return ""


## The card `id` of a monster with the marks it has chosen for it so far.
static func card_of(g: Dictionary, id: StringName) -> Dictionary:
	var learned: Array = g.start + g.choices.filter(func(e: Dictionary) -> bool: return e.kind == "active").map(func(e: Dictionary) -> Dictionary: return e.node)
	var its: Dictionary = learned.filter(func(s: Dictionary) -> bool: return NxBasics.id_of(s.base, {name = s.mark}) == id)[0]
	var c := NxBasics.card(StringName(its.base), StringName(its.pool), its.mark)
	for e: Dictionary in g.choices:
		if e.kind == "mark" and e.on == id:
			NxBasics.take(c, StringName(e.node.pool), NxBasics.mark_of(e.node))
	return c


static func tree_options(g: Dictionary, fits := {}) -> Array:
	if left(g) <= 0:
		return []
	var knot: Dictionary = g.tree[g.choices.size()]
	return (knot.entries + knot.extra).filter(func(e: Dictionary) -> bool: return tree_why(g, e, fits) == "")


static func tree_take(g: Dictionary, entry: Dictionary, fits := {}) -> void:
	if tree_why(g, entry, fits) == "":
		g.choices.append(entry)
		g.erase("preset")                     # chosen by hand from here on


static func tree_undo(g: Dictionary) -> void:
	if not g.choices.is_empty():
		g.choices.pop_back()
		g.erase("preset")


## Why `g` cannot change between two builds now, or "". One who has no home to ask (`fits` is empty) can.
static func why_one_build(fits: Dictionary) -> String:
	return "" if fits.is_empty() or fits.home else "needs " + HOME


## Changes to the other build: a second set of choices in the same tree.
static func change_build(g: Dictionary) -> void:
	var now := {choices = g.choices}
	if g.has("preset"):
		now.preset = g.preset
	g.erase("preset")
	g.merge(g.get("other", {choices = []}), true)
	g.other = now
	g.build = 1 - int(g.get("build", 0))


## Chooses anew the way `k` (`WAYS`), as far as its rank goes: at each knot what the way wants most of what this individual was offered.
static func follow(g: Dictionary, k: int) -> void:
	g.choices.clear()
	while left(g) > 0:
		var options := tree_options(g)
		if options.is_empty():                # nothing is open at this knot: the choices stop here
			break
		var ranks := options.map(_wanted.bind(WAYS[k]))
		tree_take(g, options[ranks.find(ranks.min())])
	g.preset = WAYS[k].name


## The place of an entry among the wishes of a way, the lowest first.
static func _wanted(e: Dictionary, way: Dictionary) -> int:
	if e.kind == "stat":
		return way.stats.find(e.favours)
	if e.side == "own" or e.kind == "passive":
		return way.wants.find("own" if e.side == "own" else "passive")
	return way.wants.find(String(NxBasics.basic_of(StringName(e.node.base)))) if e.node.has("base") else 0


## Makes the choices left at random.
static func choose_random(g: Dictionary, rng: RandomNumberGenerator) -> void:
	while left(g) > 0:
		var options := tree_options(g)
		if options.is_empty():                # nothing is open at this knot: the choices stop here
			break
		tree_take(g, options[rng.randi_range(0, options.size() - 1)])


## A monster drawn for a battle: it follows one of the two ways.
static func random_monster(species: StringName, rank: int, rng: RandomNumberGenerator) -> Dictionary:
	var g := fresh(species, rng, rank)
	follow(g, rng.randi_range(0, WAYS.size() - 1))
	return g


# ---------------------------------------------------------------- without the home

## How much `g` loses if what helps it stays at `fits`. A monster that holds a ⌂ entry in one of its builds loses every choice of
## both without a positive home or the Heart; the tamer the rises it has spent beyond what its Pavilion gives.
static func at_risk(g: Dictionary, fits: Dictionary) -> int:
	if is_tamer(g):
		return maxi(0, -left(g, fits))
	var all: Array = g.choices + g.get("other", {choices = []}).choices
	return 0 if fits.home or not all.any(func(e: Dictionary) -> bool: return e.has("home")) else all.size()


## What helps `g` is `fits` from now on: takes what is `at_risk`, the last rises of the tamer first.
static func at_home(g: Dictionary, fits: Dictionary) -> void:
	if at_risk(g, fits) > 0 and not is_tamer(g):
		g.choices.clear()
		for key in ["preset", "other", "build"]:
			g.erase(key)
	if is_tamer(g):
		g.harmony = fits.harmony
		_trim_tamer(g)


# ---------------------------------------------------------------- the tamer

static func fresh_tamer(rank := 0) -> Dictionary:
	return {tamer = true, skills = [], rank = rank, nodes = {}, rises = [], carried = []}


## The skills the tamer takes into a battle.
static func slots(t: Dictionary) -> int:
	return TAMER_SLOTS[stage_of(t) - 1] + NxContent.tamer_nodes().filter(func(n: Dictionary) -> bool: return t.nodes.has(n.id) and n.effect == "passive" and n.value == "slot").size()


## Why the tamer cannot learn `n` now, or "".
static func why_not(t: Dictionary, n: Dictionary, fits := {}) -> String:
	if t.nodes.has(n.id):
		return "learned"
	if int(n.tier) > stage_of(t):
		return "from %s" % NxContent.STAGES[int(n.tier) - 1]
	if n.effect != "passive" and not t.skills.has(StringName(n.target)):
		return "learn the skill first"
	if n.needs != "" and not t.nodes.has(n.needs):
		return "needs %s" % _named(n.needs)
	return "no rise left" if left(t, fits) < 1 else ""


static func _named(id: String) -> String:
	return NxContent.tamer_nodes().filter(func(o: Dictionary) -> bool: return o.id == id)[0].name


static func learn(t: Dictionary, n: Dictionary, fits := {}) -> void:
	if why_not(t, n, fits) != "":
		return
	t.nodes[n.id] = ""
	_record_rise(t, n.id, fits)


## Why the tamer cannot learn a skill now, or "".
static func why_no_skill(t: Dictionary, id: StringName, fits := {}) -> String:
	if t.skills.has(id):
		return "learned"
	if NxContent.tamer_skill(id).tier > stage_of(t):
		return "from %s" % NxContent.STAGES[NxContent.tamer_skill(id).tier - 1]
	return "no rise left" if left(t, fits) < 1 else ""


## A tamer skill is a rise too; it is carried while there is room.
static func learn_skill(t: Dictionary, id: StringName, fits := {}) -> void:
	if why_no_skill(t, id, fits) != "":
		return
	t.skills.append(id)
	_record_rise(t, "skill:" + String(id), fits)
	if t.carried.size() < slots(t):
		t.carried.append(id)


## Skills and upgrades share the Pavilion's budget. Remember their interleaved learning order.
static func _record_rise(t: Dictionary, id: String, fits: Dictionary) -> void:
	t.get_or_add("rises", []).append(id)
	if fits.has("harmony"):
		t.harmony = fits.harmony


## Forgets everything: every rise is free again.
static func empty(t: Dictionary) -> void:
	for all: Variant in [t.nodes, t.skills, t.carried, t.get_or_add("rises", [])]:
		all.clear()


static func _trim_tamer(t: Dictionary) -> void:
	for id: StringName in t.skills.duplicate():
		if NxContent.tamer_skill(id).tier > stage_of(t):
			_forget(t, id)
	var known := {}
	for n in NxContent.tamer_nodes():
		known[n.id] = n
	var had: Array = t.nodes.keys()
	t.nodes = {}
	for id: String in had:                    # in the order it was learned
		if _holds(t, known[id]):
			t.nodes[id] = ""
	while left(t) < 0 and not t.get("rises", []).is_empty():
		var last: String = t.rises.pop_back()
		if last.begins_with("skill:"):
			_forget(t, StringName(last.trim_prefix("skill:")))
		else:
			t.nodes.erase(last)
	# a tamer drawn at random has no order across skills and upgrades
	while left(t) < 0 and not t.nodes.is_empty():
		t.nodes.erase(t.nodes.keys()[-1])
	while left(t) < 0:
		_forget(t, t.skills[-1])
	t.carried = t.carried.slice(0, slots(t))


## Whether a node learned before still holds: its stage, its skill, what it needs.
static func _holds(t: Dictionary, n: Dictionary) -> bool:
	return int(n.tier) <= stage_of(t) and (n.needs == "" or t.nodes.has(n.needs)) \
			and (n.effect == "passive" or t.skills.has(StringName(n.target)))


static func _forget(t: Dictionary, skill: StringName) -> void:
	t.skills.erase(skill)
	t.carried.erase(skill)
	for n in NxContent.tamer_branch(skill):
		t.nodes.erase(n.id)


## A tamer of its own `rank` (`tamer_rank`) with skills, upgrades and passives drawn at random, who carries what it drew first: as many skills as
## it can carry, upgrades with the other rises. `player`: it may draw the passives only a player uses; what helps against a
## wild monster nobody draws.
static func random_tamer(rank: int, rng: RandomNumberGenerator, player := false) -> Dictionary:
	var t := fresh_tamer(rank)
	var ids := NxContent.tamer_skill_ids().filter(func(id: StringName) -> bool: return NxContent.tamer_skill(id).tier <= stage_of(t))
	while t.skills.size() < TAMER_SLOTS[stage_of(t) - 1] + int(player) and left(t) > 0 and not ids.is_empty():      # one more for Extra Slot
		t.skills.append(ids.pop_at(rng.randi_range(0, ids.size() - 1)))
	while left(t) > 0:
		t.carried = t.skills.slice(0, slots(t))
		var open := NxContent.tamer_nodes().filter(func(n: Dictionary) -> bool:      # upgrades of what it carries alone
			if why_not(t, n) != "":
				return false
			if n.effect != "passive":
				return t.carried.has(StringName(n.target))
			return (player or not String(n.value) in FOR_PLAYERS) and not String(n.value).begins_with("seal_"))
		if open.is_empty():
			break
		learn(t, open[rng.randi_range(0, open.size() - 1)])
	t.carried = t.skills.slice(0, slots(t))
	return t
