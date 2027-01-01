class_name NxBasics
extends RefCounted
## The cards of the basic skills and the marks on them (docs/battle/monsters.md §2, §3). A mark comes from a pool: a Kin, an Element, `general` or
## the own one of a species, and is named by the id of that pool and its own name. What its words do in a battle stands in `NxMarks`, what they
## say in `BattleTerms.MARKS`.
##
## A card has beside what the battle reads: base (the basic skill it is made from, like `strengthen_hp`), marked: its marks in the order they
## came, {name, pool, text, cats, speed} each.

## The pool of everybody.
const GENERAL := &"general"
## So many marks a card bears at most (`NxMarks.MAX_MARKS`).
const MAX_MARKS := NxMarks.MAX_MARKS
## The five basic skills everybody has.
const FOR_ALL: Array[StringName] = [&"strike", &"surge", &"push", &"pull", &"move"]
## What no first mark does: it costs more than AP, or has no use before the first Copy has fallen.
const NOT_AT_START: Array[String] = ["payhp", "payap", "wait", "heavy", "seed"]


static func basic_of(id: StringName) -> StringName:
	var basic := StringName(String(id).get_slice("_", 0))
	return basic if NxMarks.BASIC.has(basic) else &""


## The basic skills a species can have.
static func basics_of(sp: NxMonster) -> Array[StringName]:
	var out := FOR_ALL.duplicate()
	for id in sp.trees.map(func(pool: StringName) -> Array: return NxContent.tree(pool).basics) + [sp.basics]:
		out.append_array(id.filter(func(b: StringName) -> bool: return not out.has(b)))
	return out


## Every basic skill there is.
static func all_basics() -> Array[StringName]:
	return NxContent.skill_ids().filter(func(id: StringName) -> bool: return basic_of(id) != &"")


# ---------------------------------------------------------------- pools

## Whose marks a monster can get: its own pool, its Kin, its Element, everybody's.
static func pools_of(sp: NxMonster) -> Array[StringName]:
	return ([sp.id] if not sp.marks.is_empty() else [] as Array[StringName]) + sp.trees + ([GENERAL] as Array[StringName])


static func pool_name(pool: StringName) -> String:
	return NxContent.species(pool).display_name if NxContent.species(pool) != null else NxContent.tree_name(pool)


## The marks of a pool that go on a card.
static func marks_of(pool: StringName) -> Array[Dictionary]:
	var all: Array[Dictionary] = NxContent.species(pool).marks if NxContent.species(pool) != null else NxContent.tree(pool).marks
	return all.filter(func(m: Dictionary) -> bool: return m.has("on"))


## A mark of a pool by its name; {} where it is gone.
static func mark(pool: StringName, name: String) -> Dictionary:
	if NxContent.species(pool) == null and NxContent.tree(pool) == null:
		return {}
	return named(marks_of(pool), name)


static func named(all: Array, name: String) -> Dictionary:
	var found := all.filter(func(x: Dictionary) -> bool: return x.name == name)
	return {} if found.is_empty() else found[0]


## The masteries of a pool.
static func masteries_of(pool: StringName) -> Array[Dictionary]:
	var sp := NxContent.species(pool)
	if sp == null:
		return NxContent.tree(pool).masteries
	return [] as Array[Dictionary] if sp.mastery.is_empty() else [sp.mastery] as Array[Dictionary]


## What a mark does on the basic skill `base`; {} where it does not go on it.
static func words(m: Dictionary, base: StringName) -> Dictionary:
	return m.on.get(String(base), m.on.get(String(basic_of(base)), {}))


## The Speed a mark gives the monster, −3 to +3: what makes an attack heavy, stronger or wider slows, what moves somebody further or gives
## something for the next turn quickens (docs/battle/monsters.md §3).
static func speed(m: Dictionary) -> int:
	return int(m.get("speed", 0))


# ---------------------------------------------------------------- a card and its marks

static func id_of(base: StringName, m: Dictionary) -> StringName:
	return StringName("%s/%s" % [base, m.name])


## A basic skill as it is learned: with its first mark.
static func card(base: StringName, pool: StringName, name: String) -> Dictionary:
	var c := NxContent.card(base)
	var m := mark(pool, name)
	take(c, pool, m)
	c.id = id_of(base, m)
	return c


## Puts a mark on a card.
static func take(c: Dictionary, pool: StringName, m: Dictionary) -> void:
	var fx := words(m, c.base)
	NxMarks.put(c, fx)
	c.speed += speed(m)
	var cats := categories(fx)
	c.category = BattleTerms.joined(c.category, cats)
	c.marked.append({name = m.name, pool = pool, text = _said(m, String(c.basic), fx), cats = cats, speed = speed(m)})
	c.name = " ".join(c.marked.slice(0, 2).map(func(its: Dictionary) -> String: return its.name) + [NxContent.skill(c.base).display_name])


## Why a mark does not go on a card, or "".
static func why(c: Dictionary, m: Dictionary) -> String:
	if words(m, c.base).is_empty():
		return "not for this skill"
	if c.marked.any(func(its: Dictionary) -> bool: return its.name == m.name):
		return "it has that already"
	if c.marked.size() >= MAX_MARKS:
		return "it has %d marks" % MAX_MARKS
	return NxMarks.why(c, words(m, c.base))


## Whether a mark can be the first one of a skill a monster begins with.
static func begins(m: Dictionary, base: StringName) -> bool:
	var fx := words(m, base)
	return not fx.is_empty() and not fx.keys().any(func(key: String) -> bool: return key in NOT_AT_START) and why(NxContent.card(base), m) == ""


# ---------------------------------------------------------------- nodes

## The node that puts a mark on the card `id`, made from `base`.
static func mark_node(id: StringName, base: StringName, pool: StringName, m: Dictionary) -> Dictionary:
	return {id = "%s/%s" % [id, m.name], name = m.name, effect = "mark", pool = String(pool), base = String(base), target = String(id)}


## The node that teaches a basic skill with its first mark.
static func card_node(base: StringName, pool: StringName, m: Dictionary) -> Dictionary:
	return {id = String(id_of(base, m)), name = "%s %s" % [m.name, NxContent.skill(base).display_name], effect = "card", pool = String(pool), base = String(base), mark = m.name, target = String(id_of(base, m))}


static func mastery_node(pool: StringName, m: Dictionary) -> Dictionary:
	return {id = "%s/%s" % [pool, m.name], name = m.name, effect = "mastery", pool = String(pool), target = "", mastery = true}


## What `n` puts on a card, its mark.
static func mark_of(n: Dictionary) -> Dictionary:
	return mark(StringName(n.pool), n.mark if n.effect == "card" else n.name)


static func mastery_of(n: Dictionary) -> Dictionary:
	return named(masteries_of(StringName(n.pool)), n.name)


## Whether what `n` names is still in the game.
static func known(n: Dictionary) -> bool:
	if NxContent.tree(StringName(n.pool)) == null and NxContent.species(StringName(n.pool)) == null:
		return false
	if n.effect == "mastery":
		return not mastery_of(n).is_empty()
	return NxContent.skill(StringName(n.base)) != null and not mark_of(n).is_empty() and not words(mark_of(n), StringName(n.base)).is_empty()


## What `n` says: a card as it is, a mark by what it does and its Speed, a mastery by its sentence.
static func text(n: Dictionary) -> String:
	match n.effect:
		"card": return BattleTerms.card_text(card(StringName(n.base), StringName(n.pool), n.mark))
		"mark": return mark_text(mark_of(n), StringName(n.base))
	return mastery_of(n).text


## What a mark does on a card, and what it gives the whole monster beside (Searing: who fells it takes damage).
static func _said(m: Dictionary, basic: String, fx: Dictionary) -> String:
	var out := BattleTerms.fx_text(basic, fx)
	if m.get("effect", "") == "felled":
		out += ("; " if out != "" else "") + BattleTerms.felled_text(m.value).replace("a Copy of it", "its Copy")
	return out


static func mark_text(m: Dictionary, base: StringName) -> String:
	var out := _said(m, String(basic_of(base)), words(m, base))
	return out if speed(m) == 0 else "%s · %s" % [out, BattleTerms.speed_text(speed(m))]


## What a mark does on the basic skills it goes on, a line for all that it does the same on: [[basic skills], text].
static func mark_lines(m: Dictionary) -> Array[Array]:
	var out: Array[Array] = []
	for key: String in m.on:
		var line := mark_text(m, StringName(key))
		var its := out.filter(func(x: Array) -> bool: return x[1] == line)
		if its.is_empty():
			out.append([[key], line])
		else:
			its[0][0].append(key)
	return out


# ---------------------------------------------------------------- what it is for

## What the words of a mark are for (`BattleTerms.CATEGORIES`).
const CATEGORY := {
	"damage": "attack/damage", "heavy": "attack/damage", "hits": "attack/damage", "shape": "attack/larger", "bigger": "attack/larger", "further": "attack/larger", "push": "others/push", "pull": "others/pull",
	"reach": "movement/runs", "cost": "tempo/cheaper", "uses": "tempo/uses", "wait": "attack/damage", "again": "tempo/uses", "spreads": "attack/larger",
	"follow": "movement/steps", "back": "others/pull", "barge": "others/push", "ram": "others/push", "step": "movement/steps", "stepafter": "movement/steps", "run": "movement/runs", "strafe": "movement/runs", "trample": "others/push",
	"over": "movement/runs", "rush": "movement/runs", "stoop": "movement/leaps", "stalk": "movement/leaps", "rooted": "statue/guard", "atstatue": "statue/guard", "atcopies": "attack/larger", "join": "movement/leaps",
	"castle": "others/places", "trade": "others/places", "mirror": "others/places", "shift": "others/places", "burrow": "terrain/block", "homeward": "movement/leaps", "advance": "movement/leaps",
	"through": "movement/runs", "vault": "movement/leaps", "tow": "others/pull", "shed": "terrain/block", "throw": "others/push", "behind": "others/pull", "eddy": "others/pull", "blast": "others/push",
	"flow": "terrain/flow", "wake": "terrain/flow", "moat": "terrain/flow", "steer": "terrain/flow", "carries": "terrain/flow", "block": "terrain/block", "wall": "terrain/block", "heap": "terrain/block", "pen": "terrain/block",
	"nail": "hindering/attacks", "delay": "hindering/attacks", "usurp": "hindering/attacks", "turn": "hindering/attacks", "breakoff": "hindering/attacks", "hold": "hindering/hold", "holdround": "hindering/hold",
	"slow": "hindering/slow", "becalm": "hindering/slow", "pilfer": "hindering/steal", "splash": "attack/larger", "crossed": "attack/larger",
	"gather": "movement/steps", "send": "movement/steps", "leadall": "movement/steps", "thorns": "attack/damage", "barbs": "attack/damage", "thornshare": "attack/damage",
	"hp": "protection/hp", "nurse": "protection/hp", "feed": "protection/hp", "seed": "protection/hp", "cover": "protection/immune", "coverfree": "protection/immune", "veil": "protection/immune",
	"spare": "protection/immune", "stoke": "attack/larger", "fan": "attack/larger", "haste": "tempo/speed", "spur": "tempo/speed", "howl": "tempo/speed", "gain": "tempo/ap",
	"root": "protection/unmoved", "rootshare": "protection/unmoved", "anchor": "protection/unmoved", "brace": "protection/less", "fleet": "movement/steps", "lead": "movement/steps", "along": "movement/steps",
}
## A mark that makes a skill of another kind of a basic one.
const KINDS := {"dash": "movement/runs", "line": "statue/guard", "flood": "terrain/flow", "toll": "others/push", "flight": "movement/steps"}


## The categories of what `fx` changes. What it costs is none of them.
static func categories(fx: Dictionary) -> Array[StringName]:
	var out: Array[StringName] = []
	for key: String in fx:
		var all: Array = [CATEGORY.get(key.trim_prefix("more_").trim_prefix("least_"), "")]
		match key:
			"kind": all = [KINDS[fx.kind]]
			"announces": all = fx.announces.keys().map(func(k: String) -> String: return NxCategory.ANNOUNCES.get(k, ""))
			"cost", "damage":
				if (int(fx[key]) > 0) == (key == "cost"):
					continue
		for c: String in all:
			if c != "" and not out.has(StringName(c)):
				out.append(StringName(c))
	return out


## Of a node: a mark has the sign of the basic skill it is for first, then what it adds.
static func category(n: Dictionary) -> Array[StringName]:
	match n.effect:
		"card": return card(StringName(n.base), StringName(n.pool), n.mark).category
		"mark": return BattleTerms.joined(NxContent.skill(StringName(n.base)).category, categories(words(mark_of(n), StringName(n.base))))
	var m := mastery_of(n)
	var all: Array[StringName] = []
	for fx: Dictionary in m.get("on", {}).values():
		all.append_array(categories(fx))
	for part: Dictionary in parts(m):
		all.append_array(NxCategory.of(part))
	return BattleTerms.joined([], all)


## What a mastery, or a mark that changes the whole monster, does beside the cards, a node each: {effect, target, value}.
static func parts(m: Dictionary) -> Array:
	return (([m] if m.has("effect") else []) + m.get("more", [])).map(func(x: Dictionary) -> Dictionary:
		return {effect = x.effect, target = String(x.value) if x.effect in ["trait", "learn"] else "", value = x.value})


# ---------------------------------------------------------------- the start

## What a monster of a species begins with: its first attack and one more basic skill by chance, a mark on each (without `rng` the first there
## is). The first mark of its own pool comes on the first attack, or on the other skill where it does not go on that; the other card has one
## of its Kin or its Element. Without an own pool one card has a mark of its Kin and the other of its Element; which pool marks the first attack,
## which basic skill is the second and whose mark it bears stand in the data of the species (`start_pool`, `second`, `second_pool`), and only
## the marks are drawn. [{base, pool, mark}, …].
static func start(sp: NxMonster, rng: RandomNumberGenerator = null) -> Array[Dictionary]:
	var pick := func(items: Array) -> Variant: return items[rng.randi_range(0, items.size() - 1) if rng != null else 0]
	var bases := basics_of(sp).filter(func(b: StringName) -> bool: return b != sp.first)
	var own := marks_of(sp.id)
	var first := {}
	var second := {}
	var sides := sp.trees.duplicate()
	if not own.is_empty() and begins(own[0], sp.first):
		first = {base = sp.first, pool = sp.id, mark = own[0].name}
	elif not own.is_empty():
		second = {base = pick.call(bases.filter(func(b: StringName) -> bool: return begins(own[0], b))), pool = sp.id, mark = own[0].name}
	if own.is_empty() and sp.start_pool != &"":      # its kind begins so: only the marks are drawn
		first = pick.call(_begins([sp.start_pool], [sp.first]))
		second = pick.call(_begins([sp.second_pool], [sp.second]).filter(func(s: Dictionary) -> bool: return s.mark != first.mark))
		return [first, second]
	if first.is_empty():
		var options := _begins(sides, [sp.first])
		first = pick.call(options)
		if sides.size() > 1:
			sides.erase(first.pool)
	if second.is_empty():
		var options := _begins(sides, bases).filter(func(s: Dictionary) -> bool: return s.mark != first.mark)
		var base: StringName = pick.call(bases.filter(func(b: StringName) -> bool: return options.any(func(s: Dictionary) -> bool: return s.base == b)))
		second = pick.call(options.filter(func(s: Dictionary) -> bool: return s.base == base))
	return [first, second]


static func _begins(pools: Array, bases: Array) -> Array:
	var out := []
	for pool: StringName in pools:
		for m in marks_of(pool):
			for b: StringName in bases:
				if begins(m, b):
					out.append({base = b, pool = pool, mark = m.name})
	return out
