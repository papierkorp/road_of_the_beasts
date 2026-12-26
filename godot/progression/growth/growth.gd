class_name Growth
extends RefCounted
## How a monster and the tamer grow, the only way there is (docs/battle/monsters.md §4 to §7, docs/battle/tamer.md §2):
## skill points (SP), what a node costs by the home, masteries, the bond; and how a monster and a tamer are drawn at
## random. What fights is made from it by `NxBuild`.
##
## One who grows is a Dictionary: {species, talent, nature: its stat branch, specials: ids of its nodes of the
## pool, rank: its steps from 0, nodes: id → SP paid, in the order learned, bonds: branch → the helps that made a node
## of it cheaper, carried: skills it takes into a battle, other: its second build {nodes, bonds, carried}, build: 0 or 1, which
## of the two it has now}; the tamer has {tamer = true, skills: learned} in place of the
## first five. `fits` is what helps it now: branch → the keys of `HELP` that are met; {} where there is no home.

## SP of a new monster, and of every step between two stages; the tamer starts with none.
const SP_START := 50
const SP_STEP := 15
## SP of a monster for every stage it has reached after the first.
const SP_STAGE := 20
## The five prices a node may have, in SP without help: small, normal, strong, and two for what raises a Statue. A node
## with a `price` says it itself, the others have it by what they do (`full_price`).
const PRICES: Array[int] = [15, 20, 30, 40, 60]
## What each of the two helps of a branch takes off a price, in percent of the full one.
const HELP_OFF := 20
## The nodes that have to be learned in a branch before its mastery opens; in that of its own skill one upgrade.
const MASTERY_NODES := 3
const MASTERY_NODES_OWN := 1
## The squares for each monster from which a home is larger than needed.
const ROOMY := 12
const BRANCHES: Array[String] = ["own", "kin", "element", "stats", "special"]
const TAMER_BRANCH := "tamer"
## The branch that has to be opened by the first of its helps; only the second makes it cheaper. Wild ones and those of
## the setup, who have no home to ask (`fits` says nothing of it), have it open.
const CLOSED_BRANCH := "special"
## The two helps of a branch: [key, in words].
const HELP := {
	"own": [["home", "has a home"], ["room", "a home of 12 squares for each monster"]],
	"kin": [["ground", "a home on the ground of its Kin"], ["landmark", "the landmark of its Kin"]],
	"element": [["zone", "a home in the zone of its Element"], ["grade", "a zone of grade 2 or more"]],
	"stats": [["touch", "a Training Ground touches its home"], ["harmony", "with good feng shui"]],
	"special": [["touch", "a Lotus Pool of its own touches its home"], ["harmony", "with good feng shui"]],
	"tamer": [["stands", "a Meditation Pavilion stands"], ["harmony", "with good feng shui"]],
}


# ---------------------------------------------------------------- steps and stages

## The stage (1 to 4) of a rank; ranks count the steps of all stages from 0.
static func stage(rank: int) -> int:
	return rank / NxContent.STEPS + 1


static func rank_name(rank: int) -> String:
	return "%s %d" % [NxContent.STAGES[stage(rank) - 1], rank % NxContent.STEPS + 1]


static func max_rank() -> int:
	return NxContent.STAGES.size() * NxContent.STEPS - 1


## The steps between two stages up to a rank: each gives SP. A stage opens the next tier of nodes and gives a monster `SP_STAGE`.
static func steps(rank: int) -> int:
	return (stage(rank) - 1) * (NxContent.STEPS - 1) + rank % NxContent.STEPS


## Skills a tamer knows, skills it carries into a battle and skills it may use in one, by stage.
const TAMER_PICKS: Array[int] = [2, 4, 5, 7]
const TAMER_SLOTS: Array[int] = [1, 2, 2, 3]
const TAMER_ACTIONS: Array[int] = [1, 1, 2, 2]
## Skills a monster carries into a battle beside its own, by stage; a node may add one. Its own skill and the attack of
## its Element are always with it and take no place.
const SKILL_SLOTS: Array[int] = [2, 2, 3, 3]


static func picks(rank: int) -> int:
	return TAMER_PICKS[stage(rank) - 1]


## The skills one who grows may carry into a battle.
static func slots(g: Dictionary) -> int:
	var more := 0
	for n in all_nodes(g):
		if g.nodes.has(n.id) and (n.effect == "slot" or (n.effect == "passive" and n.value == "slot")):
			more += 1 if is_tamer(g) else int(n.value)
	return (TAMER_SLOTS if is_tamer(g) else SKILL_SLOTS)[stage(g.rank) - 1] + more


# ---------------------------------------------------------------- one who grows

## A new monster: talent, stat branch and special branch drawn, nothing learned; it knows
## its own skill, the attack of its Element and the first skill of its Kin.
static func fresh(species: StringName, rng: RandomNumberGenerator, rank := 0) -> Dictionary:
	var sp := NxContent.species(species)
	var talent := random_talent(rng)
	return {species = species, talent = talent, nature = random_nature(rng),
			specials = random_specials(sp, rng, talent), rank = rank, nodes = {}, bonds = {}, carried = []}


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
		"own": return "Its own skill"
		"kin": return NxContent.tree_name(NxContent.species(g.species).kin)
		"element": return NxContent.tree_name(NxContent.species(g.species).element) if NxContent.species(g.species).element != &"" else "No Element"
		"stats": return NxContent.tree_name(g.nature)
		"special": return "Special"
	return "Skills and passives"


static func nodes(g: Dictionary, branch: String) -> Array[Dictionary]:
	if is_tamer(g):
		return NxContent.tamer_nodes()
	var sp := NxContent.species(g.species)
	match branch:
		"own": return NxContent.own_nodes(sp)
		"kin": return NxContent.tree_nodes(sp.kin, NxContent.known(sp))
		"element": return NxContent.tree_nodes(sp.element, NxContent.known(sp))
		"stats": return NxContent.stat_nodes(g.nature, int(g.get("talent", 1)))
	return NxContent.special_nodes(g.specials)


## Every node it can ever learn.
static func all_nodes(g: Dictionary) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for branch in branches(g):
		out.append_array(nodes(g, branch))
	return out


## The SP it has won: what it started with, its steps, and by its talent when the special branch opens.
static func total(g: Dictionary) -> int:
	var sp := SP_STEP * steps(g.rank)
	if is_tamer(g):
		return sp
	return SP_START + sp + SP_STAGE * (stage(g.rank) - 1) + (NxContent.TALENT_SP[clampi(g.talent, 1, 3) - 1] if stage(g.rank) >= NxContent.SPECIAL_STAGE else 0)


static func spent(g: Dictionary) -> int:
	return g.nodes.values().reduce(func(a: int, b: int) -> int: return a + b, 0)


static func left(g: Dictionary) -> int:
	return total(g) - spent(g)


## What `n` costs with `helps` of the two helps of its branch.
static func price(n: Dictionary, helps := 0) -> int:
	var part := 100 - HELP_OFF * clampi(helps, 0, 2)
	if n.has("before"):                       # cheap trainings: rounded over the sum, not each for itself
		return ceili((n.before + full_price(n)) * part / 100.0) - ceili(n.before * part / 100.0)
	return full_price(n) * part / 100


## What `n` costs without help: what it says, a mastery else nothing, any other node one of `PRICES` by what it does.
## Small: damage of announced skills, pushes and reach. Strong: AP, a skill slot.
static func full_price(n: Dictionary) -> int:
	if n.has("price") or n.get("mastery", false):
		return int(n.get("price", 0))
	match n.effect:
		"push", "reach": return PRICES[0]
		"damage":
			var sk := NxContent.skill(StringName(n.target))      # null: a tamer skill
			return PRICES[0] if sk != null and sk.kind in [&"surge", &"leap"] else PRICES[1]
		"ap", "slot": return PRICES[2]
	return PRICES[1]


## The price of a branch in words, by how many helps make it cheaper.
static func price_text(helps: int) -> String:
	return "full price" if helps <= 0 else "−%d %%" % (HELP_OFF * mini(helps, 2))


## Whether nothing can be learned in `branch` for want of what opens it.
static func closed(branch: String, fits: Dictionary) -> bool:
	return branch == CLOSED_BRANCH and fits.has(branch) and not fits[branch].has(HELP[branch][0][0])


## How many of the helps of `branch` make its nodes cheaper now.
static func helped(branch: String, fits: Dictionary) -> int:
	var met := (fits.get(branch, []) as Array).size()
	return maxi(met - 1, 0) if branch == CLOSED_BRANCH else met


## Why `n` of `branch` cannot be learned now, or "". `all`: the nodes of the branch, if they are at hand.
static func why_not(g: Dictionary, branch: String, n: Dictionary, fits := {}, all: Array = []) -> String:
	var tier := int(n.get("tier", 1))
	if g.nodes.has(n.id):
		return "learned"
	if closed(branch, fits):
		return "needs a Lotus Pool of its own"
	if tier > stage(g.rank):
		return "from %s" % NxContent.STAGES[tier - 1]
	if is_tamer(g) and n.effect != "passive" and not g.skills.has(StringName(n.target)):
		return "learn the skill first"
	if all.is_empty():
		all = nodes(g, branch)
	if String(n.needs) != "" and not g.nodes.has(n.needs):
		if n.get("training", false):
			return "needs the training before it"
		return "needs %s" % all.filter(func(o: Dictionary) -> bool: return o.id == n.needs)[0].name
	if n.has("group") and all.any(func(o: Dictionary) -> bool: return o.get("group", "") == n.group and g.nodes.has(o.id)):
		return "one mastery only"
	if n.get("mastery", false) and n.get("group", "") != "statue_mastery":      # that of a Statue needs its path alone
		var plain := all.filter(func(o: Dictionary) -> bool: return not o.get("mastery", false))
		var need := MASTERY_NODES_OWN if branch == "own" else MASTERY_NODES
		var have := _count(g, plain)
		if have < need:
			return "%d of %d nodes of the branch" % [have, need]
	if price(n, helped(branch, fits)) > left(g):
		return "too few SP"
	return ""


## Learns `n` at the price of this moment; the branch is bound to what helped.
static func learn(g: Dictionary, branch: String, n: Dictionary, fits := {}) -> void:
	if why_not(g, branch, n, fits) != "":
		return
	var helps: Array = fits.get(branch, [])
	g.nodes[n.id] = price(n, helped(branch, fits))
	if g.nodes[n.id] > 0 and not helps.is_empty():
		var bond: Array = g.bonds.get_or_add(branch, [])
		for key: String in helps:
			if not bond.has(key):
				bond.append(key)


## A tamer skill costs no SP; it is carried while there is room.
static func learn_skill(g: Dictionary, id: StringName) -> void:
	g.skills.append(id)
	if g.carried.size() < slots(g):
		g.carried.append(id)


## What can be learned now: [branch, node] each.
static func open(g: Dictionary, fits := {}) -> Array:
	var out := []
	for branch in branches(g):
		var all := nodes(g, branch)
		for n in all:
			if n.get("training", false) and (g.nodes.has(n.id) or String(n.needs) != "" and not g.nodes.has(n.needs)):
				continue                          # most of the trainings: seen at a glance
			if why_not(g, branch, n, fits, all) == "":
				out.append([branch, n])
	return out


## Takes back what a lower rank no longer gives: skills of the tamer, then the last nodes learned, until what is left
## fits its stage and its SP.
static func trim(g: Dictionary) -> void:
	if is_tamer(g):
		for id: StringName in g.skills.duplicate():
			if NxContent.tamer_skill(id).tier > stage(g.rank):
				_forget(g, id)
		while g.skills.size() > picks(g.rank):
			_forget(g, g.skills[-1])
	elif not NxContent.natures().has(g.nature):      # a save from before the stat branches changed
		g.nature = NxContent.natures()[hash(g.species) % NxContent.natures().size()]
	var tiers := {}
	for n in all_nodes(g):
		tiers[n.id] = int(n.get("tier", 1))
	if not is_tamer(g) and not g.specials.is_empty() and NxContent.special_nodes(g.specials).is_empty():      # a save from before the pool changed: drawn anew
		var rng := RandomNumberGenerator.new()
		rng.seed = hash([g.species, g.specials])
		g.specials = random_specials(NxContent.species(g.species), rng, g.talent)
	for id: String in g.nodes.keys():         # a save from before the branches changed
		if not tiers.has(id):
			g.nodes.erase(id)
	for n in all_nodes(g):                    # a training whose one before is missing
		if n.get("training", false) and (String(n.needs) != "" and not g.nodes.has(n.needs) or int(g.nodes.get(n.id, 0)) > price(n)):
			g.nodes.erase(n.id)               # or one that was paid when a training gave more
	var ids: Array = g.nodes.keys()
	var over := spent(g) - total(g)
	var high := ids.filter(func(id: String) -> bool: return tiers[id] > stage(g.rank)).size()
	while over > 0 or high > 0:
		var last: String = ids.pop_back()
		over -= int(g.nodes[last])
		high -= int(tiers[last] > stage(g.rank))
		g.nodes.erase(last)
	if not is_tamer(g):
		var known := known_skills(g)
		g.carried = g.carried.filter(func(id: StringName) -> bool: return known.has(id))
	for branch: String in g.bonds.keys():
		if learned(g, branch).sp == 0:
			g.bonds.erase(branch)
	g.carried = g.carried.slice(0, slots(g))


static func _forget(g: Dictionary, skill: StringName) -> void:
	g.skills.erase(skill)
	g.carried.erase(skill)
	for n in NxContent.tamer_branch(skill):
		g.nodes.erase(n.id)


## Empties a branch: every SP paid in it comes back.
static func empty(g: Dictionary, branch: String) -> void:
	for n in nodes(g, branch):
		g.nodes.erase(n.id)
	g.bonds.erase(branch)


## {count, sp} of the nodes learned in a branch.
static func learned(g: Dictionary, branch: String) -> Dictionary:
	var out := {count = _count(g, nodes(g, branch)), sp = 0}
	for n in nodes(g, branch):
		if g.nodes.has(n.id):
			out.sp += int(g.nodes[n.id])
	return out


## How many of `list` are learned; of trainings that are small, so many as `part` says count as one.
static func _count(g: Dictionary, list: Array) -> int:
	var parts := {}
	for n: Dictionary in list:
		if g.nodes.has(n.id):
			var part := int(n.get("part", 1))
			parts[part] = parts.get(part, 0) + 1
	return parts.keys().reduce(func(sum: int, part: int) -> int: return sum + parts[part] / part, 0)


## The next `times` trainings of `stat`, fewer where it ends.
static func next_trainings(g: Dictionary, stat: StringName, times: int) -> Array:
	return nodes(g, "stats").filter(func(n: Dictionary) -> bool: return n.effect == String(stat) and n.get("training", false) and not g.nodes.has(n.id)).slice(0, times)


## What `trainings` cost together.
static func price_of(trainings: Array, helps := 0) -> int:
	return trainings.reduce(func(sum: int, n: Dictionary) -> int: return sum + price(n, helps), 0)


# ---------------------------------------------------------------- two builds

## The branches whose helps have to be met, all of them, for a second build.
const TWO_BUILDS: Array[String] = ["kin", "element"]


## Why `g` cannot change between two builds now, or "". One who has no home to ask (`fits` is empty) can.
static func why_one_build(g: Dictionary, fits: Dictionary) -> String:
	if is_tamer(g):
		return "monsters alone have two builds"
	for branch in TWO_BUILDS:
		if fits.is_empty() or nodes(g, branch).is_empty():
			continue
		for help: Array in HELP[branch]:
			if not (fits.get(branch, []) as Array).has(help[0]):
				return "needs %s" % help[1]
	return ""


## Changes to the other build: nodes, bonds and carried skills, for which the same SP are spent a second time.
static func change_build(g: Dictionary) -> void:
	var other: Dictionary = g.get("other", {nodes = {}, bonds = {}, carried = []})
	g.other = {nodes = g.nodes, bonds = g.bonds, carried = g.carried}
	g.nodes = other.nodes
	g.bonds = other.bonds
	g.carried = other.carried
	g.build = 1 - int(g.get("build", 0))
	trim(g)


## The branches whose bond is broken: something that made a node cheaper, or opened the branch, helps no more.
static func broken(g: Dictionary, fits: Dictionary) -> Array[String]:
	var out: Array[String] = []
	for branch: String in g.bonds:
		if g.bonds[branch].any(func(key: String) -> bool: return not (fits.get(branch, []) as Array).has(key)):
			out.append(branch)
	if not is_tamer(g) and not out.has(CLOSED_BRANCH) and closed(CLOSED_BRANCH, fits) and learned(g, CLOSED_BRANCH).count > 0:
		out.append(CLOSED_BRANCH)
	return out


# ---------------------------------------------------------------- drawn at random

## So many of the first nodes of a monster that was not built by a player learn skills, as far as one is open.
const SKILLS_FIRST := 3
## Of 100 things it learns after them, how many are trainings of its stats, and of 100 trainings, how many go to its
## strengths.
const TRAINS := 60
const TRAINS_STRENGTHS := 75
## So many trainings of Speed at most it takes in a row.
const TRAINS_ROW := 10
## Passives of the tamer only a player can use.
const FOR_PLAYERS: Array[String] = ["quick", "slot"]


## A stat branch at random, as a wild monster is drawn with one.
static func random_nature(rng: RandomNumberGenerator) -> StringName:
	var all := NxContent.natures()
	return all[rng.randi_range(0, all.size() - 1)] if not all.is_empty() else &""


## The talent of a new monster: 1 to 3, the higher the rarer.
static func random_talent(rng: RandomNumberGenerator) -> int:
	var roll := rng.randi_range(1, 100)
	for k in 3:
		roll -= NxContent.TALENT_ODDS[k]
		if roll <= 0:
			return k + 1
	return 1


## The special branch of a new monster: nodes of the pool, drawn at random; the higher its talent, the more.
static func random_specials(sp: NxMonster, rng: RandomNumberGenerator, talent := 1) -> Array:
	var out := []
	var pool := NxContent.special_pool(sp)
	for i in NxContent.TALENT_NODES[clampi(talent, 1, 3) - 1]:
		if pool.is_empty():
			break
		var k := rng.randi_range(0, pool.size() - 1)
		out.append(pool[k].id)
		pool.remove_at(k)
	return out


## A monster as a wild one is: drawn, its SP spent at random at the full price, carrying skills at random beside its own.
static func random_monster(species: StringName, rank: int, rng: RandomNumberGenerator, skills_first := 0) -> Dictionary:
	var g := fresh(species, rng, rank)
	spend(g, rng, skills_first)
	carry(g, rng)
	return g


## Spends the SP of `g` at random, each time on a node that is open at that moment, more than every second time on a
## training of its stats. `choose`, `func(open: Array) ->
## Array`, may narrow what it draws from ([branch, node] each).
static func spend(g: Dictionary, rng: RandomNumberGenerator, skills_first := 0, choose := Callable()) -> void:
	while true:                                   # a mastery that costs nothing is taken when the SP are spent, too
		var from := open(g)
		if g.nodes.size() < skills_first:
			var learning := from.filter(func(x: Array) -> bool: return x[1].effect == "learn")
			if not learning.is_empty():
				from = learning
		if choose.is_valid():
			from = choose.call(from)
		if from.is_empty():
			return
		var trainings := from.filter(func(x: Array) -> bool: return x[1].get("training", false))
		if not trainings.is_empty() and trainings.size() < from.size() and g.nodes.size() >= skills_first:
			if rng.randi_range(1, 100) <= TRAINS:
				from = trainings
				var strengths: Array = NxContent.tree(g.nature).strengths
				var strong := from.filter(func(x: Array) -> bool: return strengths.has(StringName(x[1].effect)))
				if not strong.is_empty() and rng.randi_range(1, 100) <= TRAINS_STRENGTHS:
					from = strong
			else:
				from = from.filter(func(x: Array) -> bool: return not x[1].get("training", false))
		var pick: Array = from[rng.randi_range(0, from.size() - 1)]
		learn(g, pick[0], pick[1])
		if int(pick[1].get("part", 1)) > 1:       # small trainings come in a row
			for n: Dictionary in next_trainings(g, StringName(pick[1].effect), rng.randi_range(0, TRAINS_ROW - 1)):
				learn(g, pick[0], n)


## Lets a monster carry skills at random, as many as it has room for, beside those it carries.
static func carry(g: Dictionary, rng: RandomNumberGenerator) -> void:
	var known := known_skills(g).filter(func(id: StringName) -> bool: return not g.carried.has(id))
	while g.carried.size() < slots(g) and not known.is_empty():
		var k := rng.randi_range(0, known.size() - 1)
		g.carried.append(known[k])
		known.remove_at(k)


## The skills a monster knows beside its own and the attack of its Element: the first of its Kin and what it learned.
static func known_skills(g: Dictionary) -> Array[StringName]:
	var out: Array[StringName] = [NxContent.first_skill(NxContent.species(g.species))]
	for n in all_nodes(g):
		if n.effect == "learn" and g.nodes.has(n.id):
			out.append(StringName(n.target))
	return out


## A tamer of `rank` with skills, upgrades and passives drawn at random, who carries what it drew first. `player`: it may
## draw the passives only a player uses; what helps against a wild monster nobody draws.
static func random_tamer(rank: int, rng: RandomNumberGenerator, player := false) -> Dictionary:
	var g := fresh_tamer(rank)
	var ids := NxContent.tamer_skill_ids().filter(func(id: StringName) -> bool: return NxContent.tamer_skill(id).tier <= stage(rank))
	while g.skills.size() < picks(rank) and not ids.is_empty():
		var k := rng.randi_range(0, ids.size() - 1)
		g.skills.append(ids[k])
		ids.remove_at(k)
	g.carried = g.skills.slice(0, slots(g))
	spend(g, rng, 0, func(from: Array) -> Array:      # upgrades of what it carries alone
		g.carried = g.skills.slice(0, slots(g))
		return from.filter(func(x: Array) -> bool:
			var n: Dictionary = x[1]
			if n.effect != "passive":
				return g.carried.has(StringName(n.target))
			return (player or not String(n.value) in FOR_PLAYERS) and not String(n.value).begins_with("seal_")))
	g.carried = g.skills.slice(0, slots(g))
	return g
