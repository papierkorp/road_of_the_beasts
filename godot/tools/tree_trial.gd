extends SceneTree
## A trial of the drawn tree (T127): draws trees for the test set out of the data of today and shows how far monsters of one
## species come apart. Changes nothing. See tools/README.md.
# -- [<trees a species> [<seed>]]
# Layout A: the sides of a knot are fixed (Kin or its own | Element), damage and mastery are the same knot for every one.
# Layout B: both entries of a knot come out of all pools together; damage stands among the other strong entries; every
# monster draws which knot asks for which kind of thing but for the first and the last.

const STAGES: Array[String] = ["Qi Gathering", "Foundation", "Core", "Immortal"]
const STATS: Array[String] = ["hp", "ap", "movement", "power"]
const STEP := {"hp": 2, "ap": 1, "movement": 1, "power": 1}
const INTENTS: Array[String] = ["copies", "statues", "chance"]

var rng := RandomNumberGenerator.new()


func _initialize() -> void:
	var a := OS.get_cmdline_user_args()
	var count := int(a[0]) if a.size() > 0 else 100
	rng.seed = int(a[1]) if a.size() > 1 else 1
	for layout: String in ["A", "B"]:
		print("== Layout ", layout)
		for k in 3:
			var t := _tree(NxContent.species(&"emberfang"), layout, k + 1)
			_show(t, k + 1)
		print("ROW | species | entries alike in two trees | knots chosen otherwise: copies, statues, chance | copies against statues in one tree | builds in %d by chance | stats differ by | category groups differ by | passives mean, most | actives mean, most" % count)
		var all := []
		for id in NxContent.TEST_SET:
			all.append(_measure(NxContent.species(id), layout, count))
		print("MEAN ", layout, " ", range(all[0].size()).map(func(k: int) -> String: return "%.2f" % (all.reduce(func(s: float, r: Array) -> float: return s + r[k], 0.0) / all.size())))
	quit()


## An entry: {id, name, kind, cats, side}.
func _entry(n: Dictionary, side: String, on := "") -> Dictionary:
	var kind := "active" if n.effect == "learn" else "passive" if n.effect in ["trait", "gift"] else "change"
	return {id = String(n.id) + on, name = n.name + (" (%s)" % on if on != "" else ""), kind = kind, cats = NxCategory.of(n).map(func(c: StringName) -> String: return String(NxCategory.group(c))), side = side}


## All a species can draw, by the kind of knot: new skills, upgrades, passives, strong ones, its masteries.
func _pools(sp: NxMonster) -> Dictionary:
	var out := {skill = [], up = [], passive = [], strong = [], mastery = []}
	var strike := NxContent.card(NxContent.strike(sp))
	strike.strike = true
	var blast := NxContent.card(NxContent.attack(sp))
	blast.elem = true
	for c: Dictionary in [strike, blast]:
		c.twists = c.get("twists", [])
	for n in NxContent.tree_nodes(sp.kin):
		if n.effect == "learn":
			out.skill.append(_entry(n, "kin"))
		elif n.effect == "trait":
			out.passive.append(_entry(n, "kin"))
		elif NxContent.fits(n, strike):
			out["strong" if int(n.get("tier", 1)) > 1 else "up"].append(_entry(n, "kin", "▲"))
	for n in NxContent.tree_nodes(sp.element):
		if n.effect == "learn":
			out.skill.append(_entry(n, "elem"))
		elif n.effect == "trait":
			out.passive.append(_entry(n, "elem"))
		elif NxContent.fits(n, blast):
			out["strong" if int(n.get("tier", 1)) > 1 else "up"].append(_entry(n, "elem", "◆"))
	for n in NxContent.own_nodes(sp):
		if n.get("mastery", false):
			out.mastery.append(_entry(n, "own"))
		elif String(n.id).begins_with("art_"):
			out.passive.append(_entry(n, "own"))
		else:
			out.up.append(_entry(n, "own"))
	return out


func _draw(from: Array, wanted: Array = []) -> Dictionary:
	var fit: Array = from.filter(func(e: Dictionary) -> bool: return wanted.is_empty() or e.side in wanted)
	if fit.is_empty():
		fit = from
	if fit.is_empty():
		return {}
	var e: Dictionary = fit[rng.randi_range(0, fit.size() - 1)]
	from.erase(e)
	return e


## A tree: 12 knots {stage, kind, entries, star, home}.
func _tree(sp: NxMonster, layout: String, talent: int) -> Array:
	var pool := _pools(sp)
	var body: bool = NxContent.skill(sp.signature).kind == &"passive"
	var minors := ["skill", "skill", "up", "up"]
	var majors := ["up" if body else "passive", "strong", "passive", "mastery"]
	if layout == "B":
		pool.strong.append_array(pool.up.filter(func(e: Dictionary) -> bool: return not "attack" in e.cats))      # an effect besides is worth a Major too
		pool.up = pool.up.filter(func(e: Dictionary) -> bool: return not pool.strong.has(e))
		var mid := ["skill", "up", "up"]
		var up := ["strong", "up" if body else "passive"]
		for list: Array in [mid, up]:          # shuffled by the seed of the monster
			for k in range(list.size() - 1, 0, -1):
				var j := rng.randi_range(0, k)
				var x: Variant = list[k]
				list[k] = list[j]
				list[j] = x
		minors = ["skill"] + mid
		majors = ["passive"] + up + ["mastery"]
	var out := []
	var gained := {"hp": 0, "ap": 0, "movement": 0, "power": 0}
	for stage in 4:
		for place in 3:
			var knot := {stage = stage, kind = "", entries = [], extra = []}
			if place == 1:
				knot.kind = "stat"
				var left := STATS.duplicate()
				left.erase("movement" if gained.movement >= 2 else "")
				for k in 2:
					var s: String = left.pop_at(rng.randi_range(0, left.size() - 1))
					gained[s] += 1
					knot.entries.append({id = s, name = "+%d %s" % [STEP[s], s.to_upper() if s.length() == 2 else s.capitalize()], kind = "stat", cats = [], side = "stat"})
			else:
				knot.kind = minors[stage] if place == 0 else majors[stage]
				var from: Array = pool[knot.kind]
				if from.size() < 2:
					from = pool.up + pool.strong
				if layout == "A" or knot.kind == "mastery":
					knot.entries = [_draw(from, ["kin", "own"]), _draw(from, ["elem"])]
				else:
					knot.entries = [_draw(from), _draw(from)]
				knot.entries = knot.entries.filter(func(e: Dictionary) -> bool: return not e.is_empty())
			out.append(knot)
	var open := range(12).filter(func(k: int) -> bool: return out[k].kind in ["skill", "passive"])
	var foreign := NxContent.special_pool(sp).map(func(n: Dictionary) -> Dictionary: return _entry(n, "foreign"))
	for k in mini(talent, open.size()):
		var at: int = open.pop_at(rng.randi_range(0, open.size() - 1))
		var fit := foreign.filter(func(e: Dictionary) -> bool: return e.kind == ("active" if out[at].kind == "skill" else "passive"))
		out[at].extra.append(_draw(fit).merged({mark = "★"}))
	for stage in 4:                              # one shut entry a stage, two for the ground, two for the zone
		var side: String = ["kin", "elem"][stage % 2]
		var kinds := range(stage * 3, stage * 3 + 3).filter(func(k: int) -> bool: return out[k].kind in ["skill", "up", "strong", "passive"] and pool[out[k].kind].any(func(e: Dictionary) -> bool: return e.side == side))
		if not kinds.is_empty():
			var at: int = kinds[rng.randi_range(0, kinds.size() - 1)]
			out[at].extra.append(_draw(pool[out[at].kind], [side]).merged({mark = "⌂"}))
	return out


## Which entry a player takes who hunts Copies, who hunts Statues, or who takes any.
func _choose(knot: Dictionary, intent: String) -> Dictionary:
	if intent == "chance":
		return knot.entries[rng.randi_range(0, knot.entries.size() - 1)]
	var order: Array = {copies = ["movement", "ap", "hp", "power", "kin", "own", "elem"], statues = ["power", "hp", "ap", "movement", "elem", "own", "kin"]}[intent]
	var best: Dictionary = knot.entries[0]
	for e: Dictionary in knot.entries:
		if order.find(e.id if e.kind == "stat" else e.side) < order.find(best.id if best.kind == "stat" else best.side):
			best = e
	return best


func _build(tree: Array, intent: String) -> Array:
	return tree.map(func(k: Dictionary) -> Dictionary: return _choose(k, intent))


## In how many of the 12 entries one build has what the other has not (stats by how often).
func _apart(a: Array, b: Array) -> int:
	var left: Array = b.map(func(e: Dictionary) -> String: return e.id)
	var n := 0
	for e: Dictionary in a:
		if e.id in left:
			left.erase(e.id)
		else:
			n += 1
	return n


func _stats(a: Array) -> Dictionary:
	var out := {}
	for s in STATS:
		out[s] = a.filter(func(e: Dictionary) -> bool: return e.id == s).size()
	return out


func _groups(a: Array) -> Dictionary:
	var out := {}
	for e: Dictionary in a:
		for c: String in e.cats:
			out[c] = int(out.get(c, 0)) + 1
	return out


## Half the sum of the differences: so many steps or entries lie elsewhere.
func _shift(a: Dictionary, b: Dictionary) -> float:
	var n := 0.0
	for k in a.merged(b):
		n += absf(float(a.get(k, 0)) - float(b.get(k, 0)))
	return n / 2.0


func _measure(sp: NxMonster, layout: String, count: int) -> Array:
	var trees := range(count).map(func(_k: int) -> Array: return _tree(sp, layout, 1))
	var builds := {}
	for i in INTENTS:
		builds[i] = trees.map(func(t: Array) -> Array: return _build(t, i))
	var same := 0.0
	var apart := {copies = 0.0, statues = 0.0, chance = 0.0}
	var stats := 0.0
	var groups := 0.0
	var pairs := 0
	for x in count:
		for y in range(x + 1, count):
			pairs += 1
			var ids := func(t: Array) -> Array: return t.filter(func(k: Dictionary) -> bool: return k.kind != "stat").reduce(func(l: Array, k: Dictionary) -> Array: return l + k.entries.map(func(e: Dictionary) -> String: return e.id), [])
			var one: Array = ids.call(trees[x])
			var two: Array = ids.call(trees[y])
			same += one.filter(func(id: String) -> bool: return id in two).size() / float(one.size())
			for i in INTENTS:
				apart[i] += _apart(builds[i][x], builds[i][y])
			stats += _shift(_stats(builds.chance[x]), _stats(builds.chance[y]))
			groups += _shift(_groups(builds.chance[x]), _groups(builds.chance[y]))
	var within := 0.0
	var kinds := {}
	var number := {active = [], passive = []}
	for k in count:
		within += _apart(builds.copies[k], builds.statues[k])
		var ids: Array = builds.chance[k].map(func(e: Dictionary) -> String: return e.id)
		ids.sort()
		kinds[ids] = true
		for kind: String in number:
			number[kind].append(builds.chance[k].filter(func(e: Dictionary) -> bool: return e.kind == kind).size())
	var sig := NxContent.skill(sp.signature).kind == &"passive"
	var mean := func(l: Array) -> float: return l.reduce(func(s: float, v: int) -> float: return s + v, 0.0) / l.size()
	var row := [same / pairs * 100, apart.copies / pairs, apart.statues / pairs, apart.chance / pairs, within / count, float(kinds.size()), stats / pairs, groups / pairs,
			mean.call(number.passive) + int(sig), float(number.passive.max() + int(sig)), mean.call(number.active) + 2 + int(not sig), float(number.active.max() + 2 + int(not sig))]
	print("ROW | %s%s | %s" % [sp.display_name, " (body)" if sig else "", " | ".join(row.map(func(v: float) -> String: return "%.1f" % v))])
	return row


func _show(t: Array, talent: int) -> void:
	print("TREE Emberfang, talent %d" % talent)
	for k: Dictionary in t:
		var words: Array = k.entries.map(func(e: Dictionary) -> String: return e.name)
		words.append_array(k.extra.map(func(e: Dictionary) -> String: return "%s %s" % [e.mark, e.get("name", "—")]))
		print("  %-12s %-8s %s" % [STAGES[k.stage], k.kind, "  |  ".join(words)])
	for i in ["copies", "statues"]:
		var b := _build(t, i)
		print("  → %s: %s · stats %s · groups %s" % [i, ", ".join(b.filter(func(e: Dictionary) -> bool: return e.kind != "stat").map(func(e: Dictionary) -> String: return e.name)), _stats(b), _groups(b)])
