class_name InnerGrowth
extends RefCounted
## How a monster and the tamer grow in the inner world: skill points (SP), what a node costs by the home, and the bond
## (docs/inner_world/inner_world.md §5, docs/battle/monsters.md §6). A first version to try; the battle does not read
## it yet and still counts rises (`NxBuild`).
## One who grows is a Dictionary: {species, talent, nature, blueprint, specials, rank, nodes: id → SP paid, bonds:
## branch → the fits that made a node of it cheaper}; the tamer has {tamer = true, skills: learned} in place of the
## first five. `fits` is what helps it now: branch → the keys of `HELP` that are met.

const SP_RISE := 15
## What a node of one rise costs with none, one and both of the helps of its branch.
const COST: Array[int] = [20, 15, 10]
## The nodes that have to be learned in a branch before its mastery opens (its own skill: all upgrades).
const MASTERY_NODES := 3
## The squares for each monster from which a home is larger than needed.
const ROOMY := 12
const BRANCHES: Array[String] = ["own", "kin", "element", "stats", "special"]
const TAMER_BRANCH := "tamer"
## The two helps of a branch: [key, in words].
const HELP := {
	"own": [["home", "has a home"], ["room", "a home of 12 squares for each monster"]],
	"kin": [["ground", "a home on the ground of its Kin"], ["landmark", "the landmark of its Kin"]],
	"element": [["zone", "a home in the zone of its Element"], ["grade", "a zone of grade 2 or more"]],
	"stats": [["touch", "a Training Ground touches its home"], ["harmony", "with good feng shui"]],
	"special": [["touch", "a Lotus Pool touches its home"], ["harmony", "with good feng shui"]],
	"tamer": [["stands", "a Meditation Pavilion stands"], ["harmony", "with good feng shui"]],
}


static func fresh(species: StringName, rng: RandomNumberGenerator, rank := 0) -> Dictionary:
	var sp := NxContent.species(species)
	var talent := NxBuild.random_talent(rng)
	return {species = species, talent = talent, nature = NxBuild.random_nature(rng), blueprint = NxBuild.random_blueprint(sp, rng),
			specials = NxBuild.random_specials(sp, rng, talent), rank = rank, nodes = {}, bonds = {}}


static func fresh_tamer() -> Dictionary:
	return {tamer = true, skills = [], rank = 0, nodes = {}, bonds = {}}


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
		"element": return NxContent.tree_name(NxContent.species(g.species).element)
		"stats": return NxContent.tree_name(g.nature)
		"special": return "Special"
	return "Skills and passives"


static func nodes(g: Dictionary, branch: String) -> Array[Dictionary]:
	if is_tamer(g):
		return NxContent.tamer_nodes()
	var sp := NxContent.species(g.species)
	match branch:
		"own": return NxContent.own_nodes(sp)
		"kin": return NxContent.tree_nodes(sp.kin, sp.skills)
		"element": return NxContent.tree_nodes(sp.element, sp.skills)
		"stats": return NxContent.tree_nodes(g.nature)
	return NxContent.special_nodes(g.specials)


static func total(g: Dictionary) -> int:
	return SP_RISE * (NxBuild.tamer_points(g.rank) if is_tamer(g) else NxBuild.rises(g.rank, g.talent))


static func spent(g: Dictionary) -> int:
	return g.nodes.values().reduce(func(a: int, b: int) -> int: return a + b, 0)


static func left(g: Dictionary) -> int:
	return total(g) - spent(g)


## What `n` costs with `helps` of the two helps of its branch.
static func price(n: Dictionary, helps: int) -> int:
	return NxBuild.price(n) * COST[clampi(helps, 0, 2)]


## Why `n` of `branch` cannot be learned now, or "".
static func why_not(g: Dictionary, branch: String, n: Dictionary, fits: Dictionary) -> String:
	var tier := int(n.get("tier", 1))
	if g.nodes.has(n.id):
		return "learned"
	if tier > NxBuild.tamer_stage(g.rank):
		return "from %s" % NxContent.TAMER_STAGES[tier - 1]
	if is_tamer(g) and n.effect != "passive" and not g.skills.has(StringName(n.target)):
		return "learn the skill first"
	var all := nodes(g, branch)
	if String(n.needs) != "" and not g.nodes.has(n.needs):
		return "needs %s" % all.filter(func(o: Dictionary) -> bool: return o.id == n.needs)[0].name
	if n.has("group") and all.any(func(o: Dictionary) -> bool: return o.get("group", "") == n.group and g.nodes.has(o.id)):
		return "one mastery only"
	if n.get("mastery", false) and n.get("group", "") != "statue_mastery":      # that of a Statue needs its path alone
		var plain := all.filter(func(o: Dictionary) -> bool: return not o.get("mastery", false))
		var need: int = plain.size() if branch == "own" else MASTERY_NODES
		var have := plain.filter(func(o: Dictionary) -> bool: return g.nodes.has(o.id)).size()
		if have < need:
			return "%d of %d nodes of the branch" % [have, need]
	if price(n, (fits.get(branch, []) as Array).size()) > left(g):
		return "too few SP"
	return ""


## Learns `n` at the price of this moment; bought cheaper, the branch is bound to what helped.
static func learn(g: Dictionary, branch: String, n: Dictionary, fits: Dictionary) -> void:
	if why_not(g, branch, n, fits) != "":
		return
	var helps: Array = fits.get(branch, [])
	g.nodes[n.id] = price(n, helps.size())
	if g.nodes[n.id] > 0 and not helps.is_empty():
		var bond: Array = g.bonds.get_or_add(branch, [])
		for key: String in helps:
			if not bond.has(key):
				bond.append(key)


## Empties a branch: every SP paid in it comes back.
static func empty(g: Dictionary, branch: String) -> void:
	for n in nodes(g, branch):
		g.nodes.erase(n.id)
	g.bonds.erase(branch)


## {count, sp} of the nodes learned in a branch.
static func learned(g: Dictionary, branch: String) -> Dictionary:
	var out := {count = 0, sp = 0}
	for n in nodes(g, branch):
		if g.nodes.has(n.id):
			out.count += 1
			out.sp += int(g.nodes[n.id])
	return out


## The branches whose bond is broken: something that made a node cheaper helps no more.
static func broken(g: Dictionary, fits: Dictionary) -> Array[String]:
	var out: Array[String] = []
	for branch: String in g.bonds:
		if g.bonds[branch].any(func(key: String) -> bool: return not (fits.get(branch, []) as Array).has(key)):
			out.append(branch)
	return out
