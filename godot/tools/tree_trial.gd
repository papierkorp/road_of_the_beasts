extends SceneTree
## A trial of the drawn tree (T127): draws trees for the test set out of the data of today and shows how far monsters of one
## species come apart. Changes nothing. See tools/README.md.
# -- [<trees a species> [<seed>]]

const STATS := NxStats.FIELDS
const INTENTS: Array[String] = ["copies", "statues", "chance"]

var rng := RandomNumberGenerator.new()


func _initialize() -> void:
	var a := OS.get_cmdline_user_args()
	var count := maxi(2, int(a[0])) if a.size() > 0 else 100
	rng.seed = int(a[1]) if a.size() > 1 else 1
	for talent in range(1, 4):
		_show(_drawn(NxContent.species(&"emberfang"), talent), talent)
	print("ROW | species | entries alike in two trees | knots chosen otherwise: copies, statues, chance | copies against statues in one tree | builds in %d by chance | stats differ by | category groups differ by | passives mean, most | actives mean, most" % count)
	var all := []
	for id in NxContent.TEST_SET:
		all.append(_measure(NxContent.species(id), count))
	print("MEAN ", range(all[0].size()).map(func(k: int) -> String: return "%.2f" % (all.reduce(func(s: float, r: Array) -> float: return s + r[k], 0.0) / all.size())))
	quit()


func _drawn(sp: NxMonster, talent: int) -> Array:
	return NxDrawnTree.draw(sp, rng, talent, NxBasics.start(sp, rng))


## Which entry a player takes who hunts Copies, who hunts Statues, or who takes any.
func _choose(knot: Dictionary, intent: String) -> Dictionary:
	if intent == "chance":
		return knot.entries[rng.randi_range(0, knot.entries.size() - 1)]
	var order: Array = {copies = ["movement", "ap", "hp", "power", "kin", "own", "elem"], statues = ["power", "hp", "ap", "movement", "elem", "own", "kin"]}[intent]
	var best: Dictionary = knot.entries[0]
	for e: Dictionary in knot.entries:
		if order.find(e.get("favours", e.side)) < order.find(best.get("favours", best.side)):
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
		out[s] = a.filter(func(e: Dictionary) -> bool: return e.get("favours", "") == s).size()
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


func _measure(sp: NxMonster, count: int) -> Array:
	var trees := range(count).map(func(_k: int) -> Array: return _drawn(sp, 1))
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
	var sig: bool = NxContent.own_card(sp).get("kind", &"") == &"passive"
	var start := NxBuild.unit(sp).skills.size()
	var mean := func(l: Array) -> float: return l.reduce(func(s: float, v: int) -> float: return s + v, 0.0) / l.size()
	var row := [same / pairs * 100, apart.copies / pairs, apart.statues / pairs, apart.chance / pairs, within / count, float(kinds.size()), stats / pairs, groups / pairs,
			mean.call(number.passive) + int(sig), float(number.passive.max() + int(sig)), mean.call(number.active) + start, float(number.active.max() + start)]
	print("ROW | %s%s | %s" % [sp.display_name, " (body)" if sig else "", " | ".join(row.map(func(v: float) -> String: return "%.1f" % v))])
	return row


func _show(t: Array, talent: int) -> void:
	print("TREE Emberfang, talent %d" % talent)
	for k: Dictionary in t:
		var words: Array = k.entries.map(func(e: Dictionary) -> String: return e.name)
		words.append_array(k.extra.map(func(e: Dictionary) -> String: return "%s %s" % [e.mark, e.get("name", "—")]))
		print("  %-12s %-8s %s" % [NxContent.STAGES[k.stage], k.kind, "  |  ".join(words)])
	for i in ["copies", "statues"]:
		var b := _build(t, i)
		print("  → %s: %s · stats %s · groups %s" % [i, ", ".join(b.filter(func(e: Dictionary) -> bool: return e.kind != "stat").map(func(e: Dictionary) -> String: return e.name)), _stats(b), _groups(b)])
