class_name NxBuild
extends RefCounted
## From a species and the nodes taken in its tree to the monster that fights (docs/battle.md §7).


## The nodes that can be taken next: not taken yet, the node they need is taken, and their tier is open at `stage`.
static func open_nodes(sp: NxSpecies, taken: Array, nature: StringName = &"", stage := 4, specials: Array = []) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	var all := NxContent.nodes(sp, nature, specials)
	for n in all:
		if taken.has(n.id) or int(n.get("tier", 1)) > stage or (String(n.needs) != "" and not taken.has(n.needs)):
			continue
		if n.has("group") and all.any(func(o: Dictionary) -> bool: return o.get("group", "") == n.group and taken.has(o.id)):
			continue                              # a mastery of the Kin is taken: the others are gone
		out.append(n)
	return out


## Takes `count` nodes at random, each from what is open at that moment.
static func random_nodes(sp: NxSpecies, count: int, rng: RandomNumberGenerator, nature: StringName = &"", stage := 4, specials: Array = [], skills_first := 0) -> Array:
	var taken := []
	for i in count:
		var open := open_nodes(sp, taken, nature, stage, specials)
		if i < skills_first:                      # its first rises learn skills, as far as one is open
			var learn := open.filter(func(n: Dictionary) -> bool: return n.effect == "learn")
			if not learn.is_empty():
				open = learn
		if open.is_empty():
			break
		taken.append(open[rng.randi_range(0, open.size() - 1)].id)
	return taken


## Removes a node and every node that hangs on it.
static func drop(sp: NxSpecies, taken: Array, id: String, nature: StringName = &"", specials: Array = []) -> void:
	taken.erase(id)
	for n in NxContent.nodes(sp, nature, specials):
		if String(n.needs) == id and taken.has(n.id):
			drop(sp, taken, n.id, nature, specials)


## A stat branch at random, as a wild monster is drawn with one.
static func random_nature(rng: RandomNumberGenerator) -> StringName:
	var all := NxContent.natures()
	return all[rng.randi_range(0, all.size() - 1)] if not all.is_empty() else &""


## A stat blueprint at random, more often the one its Kin leans to.
static func random_blueprint(sp: NxSpecies, rng: RandomNumberGenerator) -> StringName:
	var pool: Array[StringName] = []
	for id: StringName in NxContent.BLUEPRINTS:
		var lean: bool = sp.trees.any(func(t: StringName) -> bool: return NxContent.BLUEPRINTS[id].lean.has(t))
		for k in (3 if lean else 1):
			pool.append(id)
	return pool[rng.randi_range(0, pool.size() - 1)]


## A monster grows as the tamer does: a step between two stages is a rise, a stage opens the next tier of its tree
## and adds the stats of its blueprint. When the special branch opens (Core), its talent adds rises once.
static func rises(rank: int, talent := 1) -> int:
	return START_RISES + tamer_points(rank) + (NxContent.TALENT_RISES[clampi(talent, 1, 3) - 1] if tamer_stage(rank) >= NxContent.SPECIAL_STAGE else 0)


## The talent of a new monster: 1 to 3, the higher the rarer.
static func random_talent(rng: RandomNumberGenerator) -> int:
	var roll := rng.randi_range(1, 100)
	for k in 3:
		roll -= NxContent.TALENT_ODDS[k]
		if roll <= 0:
			return k + 1
	return 1


## The special branch of a new monster: nodes of the pool its Kin and Element may have, drawn at random; the
## higher its talent, the more.
static func random_specials(sp: NxSpecies, rng: RandomNumberGenerator, talent := 1) -> Array:
	var pool := NxContent.special_pool(sp)
	var out := []
	while out.size() < NxContent.TALENT_NODES[clampi(talent, 1, 3) - 1] and not pool.is_empty():
		var k := rng.randi_range(0, pool.size() - 1)
		out.append(pool[k].id)
		pool.remove_at(k)
	return out


## Skills a monster carries into a battle beside its own, by stage; a node may add one. Its own skill is always
## with it and takes no place.
const SKILL_SLOTS: Array[int] = [2, 2, 3, 3]


static func skill_slots(m: Dictionary, stage: int) -> int:
	var slots := SKILL_SLOTS[clampi(stage, 1, 4) - 1]
	for n in NxContent.nodes(NxContent.species(m.species), m.get("nature", &""), m.get("specials", [])):
		if n.effect == "slot" and m.nodes.has(n.id):
			slots += int(n.value)
	return slots


## Rises a monster has from the start: it has begun to cultivate.
const START_RISES := 3
## So many of the first rises of a monster that was not built by a player learn skills, as far as one is open.
const SKILLS_FIRST := 3


## A new monster as a wild one is: talent, stat branch, blueprint and special branch drawn, nodes taken at random,
## and carrying skills at random beside its own.
static func random_monster(sp: NxSpecies, rank: int, rng: RandomNumberGenerator, skills_first := 0) -> Dictionary:
	var talent := random_talent(rng)
	var m := {species = sp.id, talent = talent, nature = random_nature(rng), blueprint = random_blueprint(sp, rng), specials = random_specials(sp, rng, talent), nodes = [], carried = []}
	m.nodes = random_nodes(sp, rises(rank, talent), rng, m.nature, tamer_stage(rank), m.specials, skills_first)
	var known: Array = monster(m, tamer_stage(rank), true).skills.map(func(c: Dictionary) -> StringName: return c.id)
	known.erase(sp.signature)
	while m.carried.size() < skill_slots(m, tamer_stage(rank)) and not known.is_empty():
		var k := rng.randi_range(0, known.size() - 1)
		m.carried.append(known[k])
		known.remove_at(k)
	return m


## The skills a monster carries beside its own: what it chose, as far as it still knows them and has room; with
## nothing chosen, the first it knows. Written back into `m.carried`.
static func loadout(m: Dictionary, stage: int) -> Array:
	var own := NxContent.species(m.species).signature
	var known: Array = monster(m, stage, true).skills.map(func(c: Dictionary) -> StringName: return c.id)
	known.erase(own)
	var slots := skill_slots(m, stage)
	var out: Array = []
	for id in m.get("carried", []):
		if known.has(StringName(id)) and out.size() < slots and not out.has(StringName(id)):
			out.append(StringName(id))
	if out.is_empty():
		out = known.slice(0, slots)
	m["carried"] = out
	return out


## The monster of a team entry {species, talent, nature, blueprint, specials, nodes, carried} as it fights at `stage`;
## with `all`, with every skill it knows instead of those it carries.
static func monster(m: Dictionary, stage: int, all := false) -> NxUnit:
	var carried: Variant = null if all else loadout(m, stage)
	return unit(NxContent.species(m.species), m.nodes, m.get("nature", &""), m.get("blueprint", &""), stage, m.get("specials", []), carried)


static func unit(sp: NxSpecies, taken: Array, nature: StringName = &"", blueprint: StringName = &"", stage := 1, specials: Array = [], carried: Variant = null) -> NxUnit:
	var u := NxUnit.new()
	u.species = sp.id
	u.name = sp.display_name
	u.max_hp = sp.hp
	u.max_ap = sp.ap
	u.tempo = sp.tempo
	if NxContent.BLUEPRINTS.has(blueprint):
		for k in mini(stage - 1, 3):
			var g: Array = NxContent.BLUEPRINTS[blueprint].growth[k]
			u.max_hp += int(g[0])
			u.max_ap += int(g[1])
			u.tempo += int(g[2])
	u.aura = sp.aura
	for s in sp.skills:
		u.skills.append(NxContent.card(s))
	var nodes := NxContent.nodes(sp, nature, specials)
	for n in nodes:                       # new skills first, so that a node may change a learned skill
		if taken.has(n.id) and n.effect == "learn":
			u.skills.append(NxContent.card(StringName(n.target)))
	for n in nodes:
		if not taken.has(n.id):
			continue
		match n.effect:
			"hp": u.max_hp += int(n.value)
			"ap": u.max_ap += int(n.value)
			"tempo": u.tempo += int(n.value)
			"aura_wide": u.aura_wide = true
			"aura_strong": u.aura_strong = true
			"trait": u.traits.append(StringName(n.target))
			"all_instant", "all_announced":
				for c in u.skills:
					var instant: bool = c.kind == &"strike" or c.kind == &"dash"
					var announced: bool = c.kind == &"surge" or c.kind == &"leap"
					if c.damage > 0 and ((n.effect == "all_instant" and instant) or (n.effect == "all_announced" and announced)):
						c.damage += int(n.value)
			"damage", "push", "cost", "reach", "shape", "lasts":
				for c in u.skills:
					if String(c.id) != String(n.target):
						continue
					match n.effect:
						"damage": c.damage += int(n.value)
						"push": c.push += int(n.value) * (-1 if c.push < 0 else 1)
						"cost": c.cost = maxi(1, c.cost - int(n.value))
						"reach": c.reach += int(n.value)
						"lasts": c.lasts += int(n.value)
						"shape":
							if not NxContent.shape_reaches(StringName(n.value), c.shape):      # the wider step stays, whichever was taken first
								c.shape = StringName(n.value)
	u.hp = u.max_hp
	u.pace = u.tempo
	if carried != null:                   # it knows more than it carries
		u.skills = u.skills.filter(func(c: Dictionary) -> bool: return c.id == sp.signature or (carried as Array).has(c.id))
	return u


# ---------------------------------------------------------------- the tamer

## The stage (1–4) of a rank; ranks count the steps of all stages from 0.
static func tamer_stage(rank: int) -> int:
	return rank / NxContent.TAMER_STEPS + 1


static func tamer_rank_name(rank: int) -> String:
	return "%s %d" % [NxContent.TAMER_STAGES[tamer_stage(rank) - 1], rank % NxContent.TAMER_STEPS + 1]


static func tamer_max_rank() -> int:
	return NxContent.TAMER_STAGES.size() * NxContent.TAMER_STEPS - 1


## Points for upgrades: one for every step between two stages.
static func tamer_points(rank: int) -> int:
	return (tamer_stage(rank) - 1) * (NxContent.TAMER_STEPS - 1) + rank % NxContent.TAMER_STEPS


## Skills a tamer knows beside the Seal, by stage: about half of those its stage has opened.
const TAMER_PICKS: Array[int] = [2, 4, 5, 7]
## Skills a tamer carries into a battle, by stage. The Seal rides beside them.
const TAMER_SLOTS: Array[int] = [1, 2, 2, 3]
## Skills beside the Seal a tamer may use in one battle, by stage.
const TAMER_ACTIONS: Array[int] = [1, 1, 2, 2]


static func tamer_picks(rank: int) -> int:
	return TAMER_PICKS[tamer_stage(rank) - 1]


static func tamer_slots(rank: int, taken: Array = []) -> int:
	return TAMER_SLOTS[tamer_stage(rank) - 1] + (1 if tamer_passives(taken).has(&"slot") else 0)


static func tamer_actions(rank: int) -> int:
	return TAMER_ACTIONS[tamer_stage(rank) - 1]


static func tamer_passives(taken: Array) -> Array[StringName]:
	var out: Array[StringName] = []
	for n in NxContent.tamer_nodes():
		if n.effect == "passive" and taken.has(n.id):
			out.append(StringName(n.value))
	return out


## The upgrades that can be taken next: of the Seal and the learned skills, up to the tier of the stage.
static func open_tamer_nodes(taken: Array, learned: Array, rank: int) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for n in NxContent.tamer_nodes():
		var known: bool = n.effect == "passive" or StringName(n.target) == NxContent.SEAL or learned.has(StringName(n.target))
		if known and not taken.has(n.id) and int(n.tier) <= tamer_stage(rank) and (String(n.needs) == "" or taken.has(n.needs)):
			out.append(n)
	return out


static func drop_tamer_node(taken: Array, id: String) -> void:
	taken.erase(id)
	for n in NxContent.tamer_nodes():
		if String(n.needs) == id and taken.has(n.id):
			drop_tamer_node(taken, n.id)


## The tamer as a battle takes it: the Seal first (not against a tamer: nothing there can be caught), then the
## carried skills, each changed by the upgrades taken. `rank` sets how many skills it may use in a battle; without
## one there is no limit.
static func tamer(taken: Array, carried: Array, with_seal := true, rank := -1) -> Dictionary:
	var cards: Array = []
	if with_seal:
		cards.append(NxContent.tamer_card(NxContent.SEAL))
	for id in carried:
		cards.append(NxContent.tamer_card(StringName(id)))
	for n in NxContent.tamer_nodes():
		if not taken.has(n.id):
			continue
		for c: Dictionary in cards:
			if String(c.id) != String(n.target):
				continue
			match n.effect:
				"shape": c.shape = StringName(n.value)
				"reach": c.reach += int(n.value)
				"push": c.push += int(n.value)
				"damage": c.damage += int(n.value)
				"uses": c.uses += int(n.value)
				"flag": c.flags.append(StringName(n.value))
	var t := NxBattle.new_tamer(cards)
	t.passives = tamer_passives(taken)
	if rank >= 0:
		t.actions = tamer_actions(rank)
		t.stage = tamer_stage(rank)
	return t


## What a tamer of `rank` draws at random: {skills: learned, carried, nodes: upgrades and passives}. `player`: it
## may draw the Seal's upgrades and the passives only a player uses (Placement, Quick Hand, Reserve, Extra Slot).
static func random_tamer_choice(rank: int, rng: RandomNumberGenerator, player := false) -> Dictionary:
	var ids := NxContent.tamer_skill_ids().filter(func(id: StringName) -> bool: return NxContent.tamer_skill(id).tier <= tamer_stage(rank))
	var learned: Array = []
	while learned.size() < tamer_picks(rank) and not ids.is_empty():
		var k := rng.randi_range(0, ids.size() - 1)
		learned.append(ids[k])
		ids.remove_at(k)
	var taken := []
	for i in tamer_points(rank):
		var carried := learned.slice(0, tamer_slots(rank, taken))
		var open := open_tamer_nodes(taken, carried, rank).filter(func(n: Dictionary) -> bool:
			return player or (StringName(n.target) != NxContent.SEAL and not str(n.value) in ["place", "quick", "reserve", "slot"]))
		if open.is_empty():
			break
		taken.append(open[rng.randi_range(0, open.size() - 1)].id)
	return {skills = learned, carried = learned.slice(0, tamer_slots(rank, taken)), nodes = taken}


## A tamer of `rank` with skills and upgrades drawn at random, who carries what it drew first.
static func random_tamer(rank: int, rng: RandomNumberGenerator, with_seal := false) -> Dictionary:
	var c := random_tamer_choice(rank, rng, with_seal)
	var t := tamer(c.nodes, c.carried, with_seal, rank)
	t["nodes"] = c.nodes                   # what it drew, to be read by whoever shows or measures it
	return t
