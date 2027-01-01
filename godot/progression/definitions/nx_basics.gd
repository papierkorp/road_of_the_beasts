class_name NxBasics
extends RefCounted
## The cards of the basic skills (docs/battle/monsters.md §2, §3): a bare one of `NxMarks.BASIC`, the mark of a Kin or an Element on it, and the
## upgrades of both. What the words of a mark do in a battle stands in `NxMarks`, what they say in `BattleTerms.MARKS`.
##
## Such a card has besides what every card has: basic, marks, way (see `NxMarks`) · bears: the pools whose mark is on it · got: the words
## its special upgrades gave · ups: the names of its upgrades · sources: where all of it comes from, for the details.


static func bare(basic: StringName) -> Dictionary:
	var c := NxContent.card(basic)
	c.merge({basic = basic, way = &"", marks = {}, bears = [], got = [], ups = [], sources = []})
	c["strike"] = basic == &"strike"
	c["elem"] = basic == &"surge"
	return c


## An own Surge can take upgrades too: those that ask for nothing but an attack that is announced.
static func own_surge(c: Dictionary) -> Dictionary:
	c.merge({basic = &"surge", elem = true, marks = {}, bears = [], got = [], ups = [], sources = []})
	return c


static func id_of(basic: StringName, pool: StringName) -> StringName:
	return StringName("%s_%s" % [basic, String(pool).get_slice("_", 1)])


## A basic skill as it is learned: with the mark of `pool`, in a few words like “Charging Strike”.
static func card(basic: StringName, pool: StringName) -> Dictionary:
	var c := bare(basic)
	var mark: Dictionary = NxContent.tree(pool).mark
	c.id = id_of(basic, pool)
	c.name = "%s %s" % [mark.name, c.name]
	c.category = categories(c.category, mark.on.get(String(basic), {}))
	take(c, pool, mark)
	return c


## The basic skills the mark of a pool goes on.
static func offered(pool: StringName) -> Array[StringName]:
	return NxMarks.BASIC.filter(func(b: StringName) -> bool: return NxContent.tree(pool).mark.on.has(String(b)))


## Every upgrade of a pool for basic skills: its mark, the second step of it, the others. {name, on}.
static func upgrades_of(pool: StringName) -> Array[Dictionary]:
	var t := NxContent.tree(pool)
	return [t.mark, t.second] + t.extras


## Puts an upgrade of a pool on a card.
static func take(c: Dictionary, pool: StringName, up: Dictionary) -> void:
	var t := NxContent.tree(pool)
	var fx: Dictionary = up.on.get(String(c.basic), {})
	NxMarks.put(c, fx)
	c.ups.append(up.name)
	c.sources.append("%s (%s): %s" % [up.name, t.display_name, BattleTerms.fx_text(String(c.basic), fx, t.mark.on.get(String(c.basic), {}) if up.name == t.second.name else {})])
	if up.name == t.mark.name:
		c.bears.append(pool)
	elif up.name != t.second.name:
		c.got.append_array(fx.keys())


## Whether an upgrade of a pool goes on a card. The mark of the other side once; its second step where that mark is; any other once, and
## nothing twice.
static func fits(c: Dictionary, pool: StringName, up: Dictionary) -> bool:
	if not c.has("basic") or not up.on.has(String(c.basic)) or up.name in c.ups:
		return false
	var t := NxContent.tree(pool)
	if up.name == t.mark.name or up.name == t.second.name:
		return c.bears.has(pool) == (up.name == t.second.name) and NxMarks.fits(c, up.on[String(c.basic)], true)
	return NxMarks.fits(c, up.on[String(c.basic)])


## The node of an upgrade for the card `c`.
static func node(c: Dictionary, pool: StringName, up: Dictionary) -> Dictionary:
	return {id = "%s/%s" % [c.id, up.name], name = up.name, effect = "fx", pool = String(pool), basic = String(c.basic), target = String(c.id)}


## The node that teaches a marked basic skill.
static func card_node(basic: StringName, pool: StringName) -> Dictionary:
	return {id = String(id_of(basic, pool)), name = card(basic, pool).name, effect = "card", pool = String(pool), basic = String(basic), target = String(id_of(basic, pool))}


static func mastery_node(pool: StringName, m: Dictionary) -> Dictionary:
	return {id = "%s/%s" % [pool, m.name], name = m.name, effect = "mastery", pool = String(pool), target = "", mastery = true}


## The upgrade or the mastery of a pool by its name; {} where it is gone.
static func named(all: Array, name: String) -> Dictionary:
	var found := all.filter(func(x: Dictionary) -> bool: return x.name == name)
	return {} if found.is_empty() else found[0]


## Every node of a pool, for the overview and the categories.
static func nodes(pool: StringName) -> Array[Dictionary]:
	var t := NxContent.tree(pool)
	var out: Array[Dictionary] = []
	for b in offered(pool):
		out.append(card_node(b, pool))
	for id in t.cards:
		out.append(NxContent.learn_node(id))
	for id in t.passives:
		out.append(NxContent.trait_node(id))
	for up in upgrades_of(pool).slice(1):
		for b: String in up.on:
			out.append({id = "%s/%s/%s" % [pool, b, up.name], name = up.name, effect = "fx", pool = String(pool), basic = b, target = ""})
	for m in t.masteries:
		out.append(mastery_node(pool, m))
	return out


## What `node` says: a card as it is, an upgrade or a mastery by what it changes.
static func text(n: Dictionary) -> String:
	match n.effect:
		"card": return BattleTerms.card_text(card(StringName(n.basic), StringName(n.pool)))
		"fx":
			var t := NxContent.tree(StringName(n.pool))
			return BattleTerms.fx_text(n.basic, named(upgrades_of(t.id), n.name).on[n.basic], t.mark.on.get(n.basic, {}) if n.name == t.second.name else {})
	return named(NxContent.tree(StringName(n.pool)).masteries, n.name).text


## Whether what `n` names is still in the game.
static func known(n: Dictionary) -> bool:
	if NxContent.tree(StringName(n.pool)) == null:
		return false
	match n.effect:
		"card": return offered(StringName(n.pool)).has(StringName(n.basic))
		"fx": return named(upgrades_of(StringName(n.pool)), n.name).get("on", {}).has(n.basic)
	return not named(NxContent.tree(StringName(n.pool)).masteries, n.name).is_empty()


## What the words of an upgrade are for (`BattleTerms.CATEGORIES`).
const CATEGORY := {
	"damage": "attack/damage", "heavy": "attack/damage", "shape": "attack/larger", "bigger": "attack/larger", "further": "attack/larger", "push": "others/push", "pull": "others/pull", "reach": "movement/runs",
	"follow": "movement/steps", "back": "others/pull", "barge": "others/push", "ram": "others/push", "step": "movement/steps", "stepafter": "movement/steps", "run": "movement/runs",
	"over": "movement/runs", "rush": "movement/runs", "rooted": "statue/guard", "passage": "movement/leaps", "join": "movement/leaps", "castle": "others/places", "trade": "others/places",
	"through": "movement/runs", "vault": "movement/leaps", "ride": "terrain/flow", "tow": "others/pull", "shed": "terrain/block", "first": "", "throw": "others/push", "behind": "others/pull",
	"flow": "terrain/flow", "nail": "hindering/attacks", "gather": "movement/steps", "wall": "terrain/block", "thorns": "attack/damage", "barbs": "attack/damage", "hp": "protection/hp",
	"hpshare": "protection/hp", "cover": "protection/immune", "coverfree": "protection/immune", "cover_uses": "protection/immune", "stoke": "attack/larger", "haste": "tempo/speed", "hasteshare": "tempo/speed",
	"gain": "tempo/ap", "root": "protection/unmoved", "anchor": "protection/unmoved", "brace": "protection/less", "spare": "protection/immune", "send": "movement/steps", "sendall": "movement/steps",
	"again": "tempo/uses", "relay": "tempo/uses", "along": "movement/steps",
}


## The categories of `fx` behind those of `first`, two at most and of different groups.
static func categories(first: Array, fx: Dictionary) -> Array[StringName]:
	var out: Array[StringName] = []
	out.assign(first)
	for key: String in fx:
		var c := StringName(CATEGORY.get(key.trim_prefix("more_").trim_prefix("least_").trim_prefix("if_hp_"), ""))
		if c != &"" and out.size() < 2 and not out.any(func(o: StringName) -> bool: return NxCategory.group(o) == NxCategory.group(c)):
			out.append(c)
	return out


static func category(n: Dictionary) -> Array[StringName]:
	match n.effect:
		"card": return card(StringName(n.basic), StringName(n.pool)).category
		"fx": return categories([], named(upgrades_of(StringName(n.pool)), n.name).on[n.basic])
	var m := named(NxContent.tree(StringName(n.pool)).masteries, n.name)
	if m.has("effect"):
		return NxCategory.of({effect = m.effect, target = str(m.value), value = m.value})
	return categories([], m.on.values()[0])


# ---------------------------------------------------------------- the start

## The side of its first attack and the other one. The Void has one side.
static func sides(sp: NxMonster) -> Array[StringName]:
	if sp.element == &"":
		return [sp.kin, sp.kin]
	var out: Array[StringName] = [sp.kin, sp.element]
	if sp.first_mark == &"elem":
		out.reverse()
	return out


## What a monster of a species begins with besides its own thing: its first attack, and one other basic skill with the mark of the other
## side, by chance (without `rng` the first there is). [{basic, pool}, {basic, pool}].
static func start(sp: NxMonster, rng: RandomNumberGenerator = null) -> Array[Dictionary]:
	var pools := sides(sp)
	var others := offered(pools[1]).filter(func(b: StringName) -> bool: return b != sp.first)
	var second: StringName = others[rng.randi_range(0, others.size() - 1) if rng != null else 0]
	return [{basic = sp.first, pool = pools[0]}, {basic = second, pool = pools[1]}]
