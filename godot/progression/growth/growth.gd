class_name Growth
extends RefCounted
## How a monster and the tamer grow, the only way there is (docs/battle/monsters.md, docs/battle/tamer.md §2): the steps of
## a monster give points for its stats and slots for what its pools offer, those of the tamer rises; what a home opens, good
## feng shui, the bond; and how a monster and a tamer are drawn at random. What fights is made from it by `NxBuild`.
##
## One who grows is a Dictionary: {species, talent, specials: the foreign entries it can choose from, rank: its steps from 0,
## nodes: id → the skill an upgrade goes on, "" for anything else, in the order learned, bonds: branch → the help that
## opened it as a node of it was learned, harmony: the slot good feng shui gives it (0 or 1), lotus: the Element of the zone
## its Lotus Pool stands in, carried: skills it takes into a battle, other: its second build {nodes, bonds, carried}, build:
## 0 or 1, which of the two it has now}; the tamer has {tamer = true, skills: learned} in place of the first three;
## `heart`: it is bound to the Heart of the World. `fits` is what helps it now: branch → the keys that are met, and
## `harmony` → what good feng shui gives; {} where nobody asks for a home (the battle setup, wild ones): every branch is open.

## Five active, two passive and one flexible place.
const SLOTS_MOST := 8
## The slots good feng shui gives a monster, and the buildings with good feng shui it takes for that.
const HARMONY_MOST := 1
const HARMONY_NEEDS := 2
## The upgrades one skill takes, and the skills a monster takes into a battle.
const UPGRADES := 3
const CARDS := 6
## The rises of the tamer for each step.
const TAMER_RISES := 1
const BRANCHES: Array[String] = ["stats", "own", "kin", "element", "special"]
const TAMER_BRANCH := "tamer"
## What opens a branch of a monster at home: [key, in words]. The foreign entries of its talent are always open, those of a
## Lotus Pool are there as long as it is; the branch of the tamer is always open.
const HELP := {
	"stats": ["home", "a home"],
	"own": ["home", "a home"],
	"kin": ["ground", "a home on the ground of its Kin"],
	"element": ["zone", "a home in the zone of its Element"],
}


# ---------------------------------------------------------------- steps and stages

## The stage (1 to 4) of a rank of a monster; ranks count the steps of all stages from 0. The last step of a stage already
## belongs to the next one.
static func stage(rank: int, steps := NxContent.STEPS) -> int:
	return mini(4, (rank + 1) / steps + 1)


## The stage of one who grows: the tamer has fewer steps in each.
static func stage_of(g: Dictionary) -> int:
	return stage(g.rank, NxContent.TAMER_STEPS if is_tamer(g) else NxContent.STEPS)


static func rank_name(rank: int) -> String:
	if rank == max_rank():
		return "Immortal Completion"
	return "%s %s" % [NxContent.STAGES[stage(rank) - 1], ["Lower", "Middle", "High", "Peak", "Breakthrough"][rank % NxContent.STEPS]]


static func rank_of(g: Dictionary) -> String:
	if not is_tamer(g):
		return rank_name(g.rank)
	if g.rank == max_rank_of(g):
		return "Immortal Peak"
	return "%s %s" % [NxContent.STAGES[stage_of(g) - 1], ["Lower", "Middle", "High", "Breakthrough"][g.rank % NxContent.TAMER_STEPS]]


static func max_rank() -> int:
	return NxContent.STAGES.size() * NxContent.STEPS - 1


static func max_rank_of(g: Dictionary) -> int:
	return NxContent.STAGES.size() * NxContent.TAMER_STEPS - 1 if is_tamer(g) else max_rank()


## The rank of a monster kept when a stage had four steps, Lower, Middle, High and breakthrough: the same step of its stage.
static func rank_from_four(rank: int) -> int:
	rank = clampi(rank, 0, 15)
	return rank / 4 * NxContent.STEPS + [0, 1, 2, 4][rank % 4]


## The rank of a tamer who goes with monsters of `rank`: the same stage, as far along in it.
static func tamer_rank(rank: int) -> int:
	return rank / NxContent.STEPS * NxContent.TAMER_STEPS + [0, 1, 2, 2, 3][rank % NxContent.STEPS]


## The trainings earned, one at each Middle and each Peak, and at most two from the world.
static func points(g: Dictionary) -> int:
	return (int(g.rank) + 4) / NxContent.STEPS + (int(g.rank) + 2) / NxContent.STEPS + extra(g)


static func extra(g: Dictionary) -> int:
	return clampi(g.get("extra_training", 0), 0, Training.EXTRA_MOST)


static func points_left(g: Dictionary) -> int:
	return points_open(g, false) + points_open(g, true)


## The trainings still to choose from the simple pool or from the trades; below 0 when it has more than its rank gives. From
## Core on what the world gave and nobody used is a trade.
static func points_open(g: Dictionary, trade: bool) -> int:
	var had := [0, 0]
	for id: String in g.nodes:
		if is_stat(id):
			had[int(Training.is_trade(id))] += 1
	if stage_of(g) < Training.TRADE_STAGE:
		return -had[1] if trade else points(g) - had[0]
	if not trade:
		return maxi(0, Training.SIMPLE_MOST - had[0])
	return points(g) - maxi(Training.SIMPLE_MOST, had[0]) - had[1]


static func is_stat(id: String) -> bool:
	return id.begins_with("stat_")


## Skills a tamer carries into a battle and skills it may use in one, by stage.
const TAMER_SLOTS: Array[int] = [1, 2, 2, 3]
const TAMER_ACTIONS: Array[int] = [1, 1, 2, 2]


## The skills one who grows chooses for a battle: a monster beside its own one, if that is a card.
static func slots(g: Dictionary) -> int:
	if not is_tamer(g):
		return active_limit(g) - int(NxContent.skill(NxContent.species(g.species).signature).kind != &"passive")
	return TAMER_SLOTS[stage_of(g) - 1] + NxContent.tamer_nodes().filter(func(n: Dictionary) -> bool: return g.nodes.has(n.id) and n.effect == "passive" and n.value == "slot").size()


# ---------------------------------------------------------------- one who grows

## Talent, aptitude and the draw seed belong to the individual, across both builds.
static func fresh(species: StringName, rng: RandomNumberGenerator, rank := 0, focus := -1, chance := 0) -> Dictionary:
	var talent := random_talent(rng)
	return {species = species, profile = Training.draw(NxContent.species(species), rng, focus, chance), draw_seed = rng.randi(), talent = talent, specials = random_specials(NxContent.species(species), rng, talent),
			rank = rank, nodes = {}, bonds = {}, carried = []}


static func fresh_tamer(rank := 0) -> Dictionary:
	return {tamer = true, skills = [], rank = rank, nodes = {}, bonds = {}, carried = []}


static func is_tamer(g: Dictionary) -> bool:
	return g.get("tamer", false)


static func branches(g: Dictionary) -> Array[String]:
	return [TAMER_BRANCH] if is_tamer(g) else BRANCHES


static func name_of(g: Dictionary) -> String:
	return "Tamer" if is_tamer(g) else NxContent.species(g.species).display_name


static func branch_name(g: Dictionary, branch: String) -> String:
	match branch:
		"own": return "Its own"
		"kin": return NxContent.tree_name(NxContent.species(g.species).kin)
		"element": return NxContent.tree_name(NxContent.species(g.species).element) if NxContent.species(g.species).element != &"" else "No Element"
		"stats": return "Stats"
		"special": return "Foreign"
	return "Skills and passives"


static func nodes(g: Dictionary, branch: String) -> Array[Dictionary]:
	if is_tamer(g):
		return NxContent.tamer_nodes()
	var sp := NxContent.species(g.species)
	match branch:
		"own": return NxContent.own_nodes(sp)
		"kin": return NxContent.pool_nodes(sp, sp.kin)
		"element": return NxContent.pool_nodes(sp, sp.element)
		"stats": return Training.pool(g.get("profile", 0))
	return NxContent.special_nodes(g.specials) + NxContent.lotus_nodes(sp, StringName(g.get("lotus", "")))


## Every node it can ever learn.
static func all_nodes(g: Dictionary) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for branch in branches(g):
		out.append_array(nodes(g, branch))
	return out


## Skill decisions earned, independent of the number of battle slots.
static func total(g: Dictionary, fits := {}) -> int:
	var by_home := int(fits.get("harmony", g.get("harmony", 0)))
	if is_tamer(g):
		return TAMER_RISES * (g.rank + 1) + by_home
	return earned(g, true) + earned(g, false)


## What it has spent: the slots taken; the nodes and the skills of the tamer.
static func spent(g: Dictionary) -> int:
	return in_slots(g).size() + (g.skills.size() if is_tamer(g) else 0)


static func in_slots(g: Dictionary) -> Array:
	return g.nodes.keys().filter(func(id: String) -> bool: return not is_stat(id))


static func left(g: Dictionary, fits := {}) -> int:
	return total(g, fits) - spent(g)


## The nodes that work now: what was learned last rests while there are fewer slots than it fills (good feng shui is gone).
static func active(g: Dictionary) -> Dictionary:
	var out: Dictionary = g.nodes.duplicate()
	var filled := in_slots(g)
	for k in maxi(0, -left(g)):
		out.erase(filled[filled.size() - 1 - k])
	return out


## Whether nothing can be learned in `branch`, nor taken out, for want of what opens it.
static func closed(branch: String, fits: Dictionary) -> bool:
	return HELP.has(branch) and fits.has(branch) and not fits[branch].has(HELP[branch][0])


## What the Heart gives the monster bound to it: every branch is open, a second build, and the slot of good feng shui.
static func all_helps() -> Dictionary:
	var out := {harmony = HARMONY_MOST, special = [], training_bonus = true}
	for branch: String in HELP:
		out[branch] = [HELP[branch][0]]
	for help: Array in TWO_BUILDS:
		out[help[0]].append(help[1])
	return out


## What a home gives beside opening branches, kept with the monster: the slot of good feng shui and the Lotus Pool.
static func at_home(g: Dictionary, fits: Dictionary) -> void:
	if fits.has("harmony"):
		g.harmony = fits.harmony
	if fits.has("special"):
		g.lotus = fits.special[0] if not fits.special.is_empty() else &""


## Looses a monster from the Heart: it forgets everything, in both its builds.
static func loose(g: Dictionary) -> void:
	g.erase("heart")
	g.erase("other")
	g.erase("passives")
	g.erase("harmony")
	g.nodes.clear()
	g.bonds.clear()
	g.carried.clear()


## The skills an upgrade can go on now: that it fits, with room for one more; [""] for a node that is no upgrade.
static func cards_for(g: Dictionary, n: Dictionary, unit: NxUnit = null) -> Array[String]:
	var out: Array[String] = []
	if not n.has("pool") and not n.has("on"):
		out.append("")
		return out
	if unit == null:
		unit = NxBuild.monster(g, true)
	for c in unit.skills:
		var id := String(c.id)
		if g.nodes.values().count(id) < UPGRADES and (id == n.on if n.has("on") else NxContent.fits(n, c)):
			out.append(id)
	return out


## Why `n` of `branch` cannot be learned now, or "". `all`: the nodes of the branch, if they are at hand.
static func why_not(g: Dictionary, branch: String, n: Dictionary, fits := {}, all: Array = [], unit: NxUnit = null) -> String:
	var tier := int(n.get("tier", 1))
	if g.nodes.has(n.id):
		return "learned"
	if closed(branch, fits):
		return "needs %s" % HELP[branch][1]
	if tier > stage_of(g):
		return "from %s" % NxContent.STAGES[tier - 1]
	if is_tamer(g) and n.effect != "passive" and not g.skills.has(StringName(n.target)):
		return "learn the skill first"
	if all.is_empty():
		all = nodes(g, branch)
	if g.nodes.has(n.get("either", "")):
		return "it has chosen %s" % _named(all, n.either)
	if String(n.needs) != "" and not g.nodes.has(n.needs):
		return "needs %s" % _named(all, n.needs)
	if is_stat(n.id):
		if unit == null:
			unit = NxBuild.monster(g, true)
		if points_open(g, n.trade) < 1 and (n.trade or points_open(g, true) < 1 or _can_trade(g, unit)):
			return "no training left"
		if not Training.valid(unit, n):
			return "it has too little to give"
		return ""
	if branch == "special" and all.any(func(o: Dictionary) -> bool: return g.nodes.has(o.id)):
		return "it has its foreign entry"
	if not is_tamer(g) and remaining(g, major(n.id)) <= 0:
		return "no Major left" if major(n.id) else "no Minor left"
	if is_tamer(g) and left(g, fits) < 1:
		return "no rise left"
	if not is_tamer(g) and unit == null and n.effect in ["learn", "trait"]:
		unit = NxBuild.monster(g, true)
	if not is_tamer(g) and n.effect == "trait" and unit.traits.has(StringName(n.target)):
		return "already has this passive"
	if not is_tamer(g) and n.effect == "learn" and unit.skills.any(func(c: Dictionary) -> bool: return c.id == StringName(n.target)):
		return "it knows this skill"
	if not is_tamer(g) and cards_for(g, n, unit).is_empty():
		return "no skill it fits" if n.has("pool") else "this skill has its %d upgrades" % UPGRADES
	return ""


## Whether there is a trade left it can pay; where there is none, what the world gave comes from its simple pool.
static func _can_trade(g: Dictionary, unit: NxUnit) -> bool:
	return Training.pool(g.get("profile", 0)).any(func(n: Dictionary) -> bool: return n.trade and not g.nodes.has(n.id) and Training.valid(unit, n))


static func _named(all: Array, id: String) -> String:
	return all.filter(func(o: Dictionary) -> bool: return o.id == id)[0].name


## Learns `n`, an upgrade on `card` (the first it fits without one); the branch is bound to what opened it.
static func learn(g: Dictionary, branch: String, n: Dictionary, fits := {}, card := "") -> void:
	if why_not(g, branch, n, fits) != "":
		return
	if not is_tamer(g):
		var on := cards_for(g, n)
		card = card if on.has(card) else on[0]
	g.nodes[n.id] = card
	if not is_tamer(g) and is_passive(n) and g.has("passives") and g.passives.size() < passive_limit(g):
		g.passives.append(n.id)
	_remember(g, fits)
	if fits.has(branch) and HELP.has(branch):
		g.bonds[branch] = [HELP[branch][0]]
	elif String(n.id).begins_with("lotus_"):
		g.bonds[branch] = [String(g.lotus)]


static func _remember(g: Dictionary, fits: Dictionary) -> void:
	if fits.has("harmony"):
		g.harmony = fits.harmony


## Takes a node out of its slot again, or a point back, for nothing; upgrades of a skill that is forgotten go with it.
static func forget(g: Dictionary, branch: String, id: String) -> void:
	g.nodes.erase(id)
	trim(g)
	if learned(g, branch) == 0:
		g.bonds.erase(branch)


## Why the tamer cannot learn a skill now, or "".
static func why_no_skill(g: Dictionary, id: StringName, fits := {}) -> String:
	if g.skills.has(id):
		return "learned"
	if NxContent.tamer_skill(id).tier > stage_of(g):
		return "from %s" % NxContent.STAGES[NxContent.tamer_skill(id).tier - 1]
	return "no rise left" if left(g, fits) < 1 else ""


## A tamer skill is a rise too; it is carried while there is room.
static func learn_skill(g: Dictionary, id: StringName, fits := {}) -> void:
	if why_no_skill(g, id, fits) != "":
		return
	g.skills.append(id)
	_remember(g, fits)
	if g.carried.size() < slots(g):
		g.carried.append(id)


## What can be learned now: [branch, node, the skill it goes on or ""] each.
static func open(g: Dictionary, fits := {}) -> Array:
	var unit: NxUnit = null if is_tamer(g) else NxBuild.monster(g, true)
	var out := []
	for branch in branches(g):
		var all := nodes(g, branch)
		for n in all:
			if why_not(g, branch, n, fits, all, unit) == "":
				for card in cards_for(g, n, unit) if not is_tamer(g) else [""] as Array[String]:
					out.append([branch, n, card])
	return out


## Takes back what a lower rank no longer gives, and what no longer holds: skills of the tamer, then the last nodes learned,
## until what is left fits its stage, its points and its slots. What good feng shui gave rests (`active`) and stays.
static func trim(g: Dictionary) -> void:
	if is_tamer(g):
		for id: StringName in g.skills.duplicate():
			if NxContent.tamer_skill(id).tier > stage_of(g):
				_forget(g, id)
	var known := {}
	for n in all_nodes(g):
		known[n.id] = n
	var has: Dictionary = g.nodes.duplicate()
	var foreign := nodes(g, "special").map(func(n: Dictionary) -> String: return n.id) if not is_tamer(g) else []
	g.nodes.clear()
	for id: String in has:                    # first what is no upgrade: it teaches the skills these go on
		if known.has(id) and not known[id].has("pool") and not known[id].has("on") and _holds(g, known[id], foreign):
			g.nodes[id] = "" if not is_tamer(g) else has[id]
	for id: String in has:
		if known.has(id) and (known[id].has("pool") or known[id].has("on")) and _holds(g, known[id], foreign) and cards_for(g, known[id]).has(str(has[id])):
			g.nodes[id] = str(has[id])
	var kept: Dictionary = g.nodes
	g.nodes = {}
	for id: String in has:                    # in the order it was learned
		if kept.has(id):
			g.nodes[id] = kept[id]
	if is_tamer(g):
		while left(g) < 0 and not g.nodes.is_empty():
			g.nodes.erase(g.nodes.keys()[-1])
		while left(g) < 0:
			_forget(g, g.skills[-1])
	else:
		while points_open(g, false) < 0 or points_open(g, true) < 0:      # trades first, then the last simple ones
			var its: Array = g.nodes.keys().filter(is_stat)
			var trades: Array = its.filter(Training.is_trade)
			g.nodes.erase((its if trades.is_empty() else trades)[-1])
		Training.settle(g)
		for big in [true, false]:
			while remaining(g, big) < 0:
				g.nodes.erase(in_slots(g).filter(func(id: String) -> bool: return major(id) == big)[-1])
		var skills := known_skills(g)
		for id: String in in_slots(g):        # an upgrade of a skill that went just now
			if g.nodes[id] != "" and not skills.has(StringName(g.nodes[id])) and g.nodes[id] != String(NxContent.species(g.species).signature):
				g.nodes.erase(id)
		g.carried = g.carried.filter(func(id: StringName) -> bool: return skills.has(id))
	for branch: String in g.bonds.keys():
		if learned(g, branch) == 0:
			g.bonds.erase(branch)
	g.carried = g.carried.slice(0, slots(g))
	if not is_tamer(g):
		if not g.carried.is_empty():
			g.carried = NxBuild.loadout(g)     # an attack stays with it
		if g.has("passives"):
			g.passives = passives(g)


## Whether a node learned before still holds: its stage, what it needs, one foreign entry.
static func _holds(g: Dictionary, n: Dictionary, foreign: Array) -> bool:
	if int(n.get("tier", 1)) > stage_of(g) or g.nodes.has(n.get("either", "")) or String(n.needs) != "" and not g.nodes.has(n.needs):
		return false
	if is_tamer(g):
		return n.effect == "passive" or g.skills.has(StringName(n.target))
	return not foreign.has(n.id) or not g.nodes.keys().any(func(o: String) -> bool: return foreign.has(o))


static func _forget(g: Dictionary, skill: StringName) -> void:
	g.skills.erase(skill)
	g.carried.erase(skill)
	for n in NxContent.tamer_branch(skill):
		g.nodes.erase(n.id)


## Empties a branch: its slots or points are free again.
static func empty(g: Dictionary, branch: String) -> void:
	for id: String in g.nodes.keys():
		if is_tamer(g) or nodes(g, branch).any(func(n: Dictionary) -> bool: return n.id == id) or branch == "special" and (id.begins_with("lotus_") or id.begins_with("sp_")):
			g.nodes.erase(id)
	if is_tamer(g):
		g.skills.clear()
		g.carried.clear()
	g.bonds.erase(branch)
	trim(g)


## How many nodes it has learned in a branch.
static func learned(g: Dictionary, branch: String) -> int:
	return nodes(g, branch).filter(func(n: Dictionary) -> bool: return g.nodes.has(n.id)).size() + (g.skills.size() if is_tamer(g) else 0)


# ---------------------------------------------------------------- two builds

## What a home needs for a second build: [branch, key, in words] each, beside what opens the branch.
const TWO_BUILDS := [["kin", "landmark", "the landmark of its Kin"], ["element", "grade", "a zone of grade 2 or more"]]


## Why `g` cannot change between two builds now, or "". One who has no home to ask (`fits` is empty) can.
static func why_one_build(g: Dictionary, fits: Dictionary) -> String:
	if is_tamer(g):
		return "monsters alone have two builds"
	for help: Array in TWO_BUILDS:
		if fits.is_empty() or nodes(g, help[0]).is_empty():
			continue
		if closed(help[0], fits):
			return "needs %s" % HELP[help[0]][1]
		if not (fits.get(help[0], []) as Array).has(help[1]):
			return "needs %s" % help[2]
	return ""


## Changes to the other build: nodes, bonds and carried skills, for which the same slots are filled a second time.
static func change_build(g: Dictionary) -> void:
	var other: Dictionary = g.get("other", {nodes = {}, bonds = {}, carried = []})
	g.other = {nodes = g.nodes, bonds = g.bonds, carried = g.carried, passives = passives(g)}
	if other.has("passives"):
		g.passives = other.passives
	else:
		g.erase("passives")
	g.nodes = other.nodes
	g.bonds = other.bonds
	g.carried = other.carried
	g.build = 1 - int(g.get("build", 0))
	trim(g)


## What is broken: the branches whose bond is, for what opened them as a node was learned opens them no more. What was
## learned in the wild is bound to nothing.
static func broken(g: Dictionary, fits: Dictionary) -> Array[String]:
	var out: Array[String] = []
	for branch: String in g.bonds:
		if closed(branch, fits) or branch == "special" and fits.has("special") and not fits.special.map(func(x: Variant) -> String: return String(x)).has(g.bonds.special[0]):
			out.append(branch)
	return out


# ---------------------------------------------------------------- the ways written down

## Lets `g` grow the way `k` its species has written down, as far as its rank goes; returns what of it could not be learned.
static func follow(g: Dictionary, k: int) -> Array[String]:
	var rng := RandomNumberGenerator.new()
	rng.seed = int(g.get("draw_seed", 0)) + k
	g.nodes = {}
	g.bonds = {}
	g.carried = []
	g.erase("passives")
	g.passives = []
	var way: Dictionary = NxContent.species(g.species).ways[k]
	var priorities: Array = way.slots.duplicate()
	for id in way.carried:                    # the attack it is about comes first where it is not known from the start
		if NxContent.attacks(NxContent.species(g.species)).has(StringName(id)):
			priorities.push_front("learn_" + id)
	for id in priorities:
		_take(g, id, [])
	for i in way.stats.size():
		if not _train(g, way.stats[i], i >= Training.SIMPLE_MOST):
			_train(g, "hp", i >= Training.SIMPLE_MOST)
	for id in way.carried:
		if known_skills(g).has(StringName(id)) and g.carried.size() < slots(g):
			g.carried.append(StringName(id))
	spend(g, rng)
	return []


## Takes the first training it can that raises `stat`, out of its simple pool or its trades; whether there was one.
static func _train(g: Dictionary, stat: String, trade: bool) -> bool:
	for n in nodes(g, "stats"):
		if n.trade == trade and n.value[Training.FIELDS.find(stat)] > 0 and why_not(g, "stats", n) == "":
			learn(g, "stats", n)
			return true
	return false


## Learns "node" or "node@skill"; what goes wrong is added to `out`.
static func _take(g: Dictionary, what: String, out: Array[String]) -> void:
	var id := what.get_slice("@", 0)
	var card := what.get_slice("@", 1) if "@" in what else ""
	for branch in BRANCHES:
		for n in nodes(g, branch):
			if n.id != id:
				continue
			var why := why_not(g, branch, n)
			if why == "" and card != "" and not cards_for(g, n).has(card):
				why = "does not go on %s" % card
			if why != "":
				out.append("%s: %s" % [what, why])
			else:
				learn(g, branch, n, {}, card)
			return
	out.append("%s: no such node" % what)


# ---------------------------------------------------------------- drawn at random

## Passives of the tamer only a player can use.
const FOR_PLAYERS: Array[String] = ["quick", "slot"]


## The talent of a new monster: 1 to 3, the higher the rarer.
static func random_talent(rng: RandomNumberGenerator) -> int:
	var roll := rng.randi_range(1, 100)
	for k in 3:
		roll -= NxContent.TALENT_ODDS[k]
		if roll <= 0:
			return k + 1
	return 1


## The foreign entries a new monster can choose from: as many as its talent, drawn from the pool.
static func random_specials(sp: NxMonster, rng: RandomNumberGenerator, talent := 1) -> Array:
	var out := []
	var pool := NxContent.special_pool(sp)
	for i in clampi(talent, 1, 3):
		if pool.is_empty():
			break
		var k := rng.randi_range(0, pool.size() - 1)
		out.append(pool[k].id)
		pool.remove_at(k)
	return out


## A monster as a wild one is: drawn, its points and slots filled at random; one with ways written down goes one of them.
static func random_monster(species: StringName, rank: int, rng: RandomNumberGenerator) -> Dictionary:
	var g := fresh(species, rng, rank)
	var ways := NxContent.species(species).ways.size()
	if ways > 0:
		follow(g, rng.randi_range(0, ways - 1))
	else:
		spend(g, rng)
	return g


## Fills available decisions, including upgrades for stored skills.
## `choose`, `func(open: Array) -> Array`, may narrow what it draws from ([branch, node, skill] each).
static func spend(g: Dictionary, rng: RandomNumberGenerator, choose := Callable()) -> void:
	while left(g) > 0 or not is_tamer(g) and points_left(g) > 0:
		var from := open(g)
		if choose.is_valid():
			from = choose.call(from)
		if from.is_empty():
			break
		var pick: Array = from[rng.randi_range(0, from.size() - 1)]
		learn(g, pick[0], pick[1], {}, pick[2])
	if not is_tamer(g):
		for id in known_skills(g):
			if not g.carried.has(id) and g.carried.size() < slots(g):
				g.carried.append(id)


## Whether `id` is the only attack among the skills `carried`: it cannot be put away.
static func last_attack(g: Dictionary, carried: Array, id: StringName) -> bool:
	var attacks := NxContent.attacks(NxContent.species(g.species))
	return attacks.has(id) and carried.filter(func(o: StringName) -> bool: return attacks.has(o)) == [id]


## The skills in storage beside its own one: those known from the start, its attacks first, then what it has learned.
static func known_skills(g: Dictionary) -> Array[StringName]:
	var out := NxContent.innate(NxContent.species(g.species))
	for n in all_nodes(g):
		if n.effect == "learn" and g.nodes.has(n.id):
			out.append(StringName(n.target))
	return out


## A tamer of its own `rank` (`tamer_rank`) with skills, upgrades and passives drawn at random, who carries what it drew first: as many skills as
## it can carry, upgrades with the other rises. `player`: it may draw the passives only a player uses; what helps against a
## wild monster nobody draws.
static func random_tamer(rank: int, rng: RandomNumberGenerator, player := false) -> Dictionary:
	var g := fresh_tamer(rank)
	var ids := NxContent.tamer_skill_ids().filter(func(id: StringName) -> bool: return NxContent.tamer_skill(id).tier <= stage_of(g))
	while g.skills.size() < TAMER_SLOTS[stage_of(g) - 1] + int(player) and left(g) > 0 and not ids.is_empty():      # one more for Extra Slot
		var k := rng.randi_range(0, ids.size() - 1)
		g.skills.append(ids[k])
		ids.remove_at(k)
	g.carried = g.skills.slice(0, slots(g))
	spend(g, rng, func(from: Array) -> Array:      # upgrades of what it carries alone
		g.carried = g.skills.slice(0, slots(g))
		return from.filter(func(x: Array) -> bool:
			var n: Dictionary = x[1]
			if n.effect != "passive":
				return g.carried.has(StringName(n.target))
			return (player or not String(n.value) in FOR_PLAYERS) and not String(n.value).begins_with("seal_")))
	g.carried = g.skills.slice(0, slots(g))
	return g

static func major(id: String) -> bool:
	return id in ["kin_passive", "elem_statue", "own_mastery", "elem_up3", "strike_up2", "art_eager", "art_reserve", "art_stride"]


## Each breakthrough and the completion give a Major, each Lower and each High a Minor.
static func earned(g: Dictionary, big: bool) -> int:
	var rank := int(g.rank)
	return (rank + 1) / NxContent.STEPS if big else rank / NxContent.STEPS + 1 + (rank + 3) / NxContent.STEPS


static func remaining(g: Dictionary, big: bool) -> int:
	return earned(g, big) - in_slots(g).filter(func(id: String) -> bool: return major(id) == big).size()


static func is_passive(n: Dictionary) -> bool:
	return n.effect in ["trait", "gift"] and not n.has("on")


static func passive_limit(g: Dictionary) -> int:
	return 1 + int(stage_of(g) >= 3) + int(g.get("harmony", 0) > 0 and g.get("flex_passive", false)) - int(NxContent.skill(NxContent.species(g.species).signature).kind == &"passive")


static func active_limit(g: Dictionary) -> int:
	return [3, 4, 4, 5][stage_of(g) - 1] + int(g.get("harmony", 0) > 0 and not g.get("flex_passive", false))


static func passives(g: Dictionary) -> Array:
	var learned_ids := []
	for n in all_nodes(g):
		if is_passive(n) and g.nodes.has(n.id):
			learned_ids.append(n.id)
	return g.get("passives", learned_ids).filter(func(id: String) -> bool: return learned_ids.has(id)).slice(0, passive_limit(g))


## A stable draw for this individual and choice number. Declined entries can come up again.
static func offers(g: Dictionary, kind: String, fits := {}) -> Array:
	var choices := []
	var unit := NxBuild.monster(g, true)
	var taken := 0
	for id: String in g.nodes:
		if kind == ("Training" if is_stat(id) else "Major" if major(id) else "Minor"):
			taken += 1
	for branch in branches(g):
		if (branch == "stats") != (kind == "Training"):
			continue
		var pool := nodes(g, branch)
		for n in pool:
			if branch != "stats" and major(n.id) != (kind == "Major"):
				continue
			if why_not(g, branch, n, fits, pool, unit) == "":
				choices.append([branch, n])
	var rng := RandomNumberGenerator.new()
	rng.seed = hash([g.get("draw_seed", 0), kind, taken])
	var bonus: bool = fits.get("training_bonus", false) if kind == "Training" else int(fits.get("harmony", 0)) > 0
	var out := []
	for i in mini(choices.size(), int(g.talent) + 1 + int(bonus)):
		if choices.is_empty():
			break
		var pick: Array = choices.pop_at(rng.randi_range(0, choices.size() - 1))
		out.append(pick)
		if kind == "Training":                # the pool holds some twice: no two alike side by side
			choices = choices.filter(func(o: Array) -> bool: return o[1].text != pick[1].text)
	return out
