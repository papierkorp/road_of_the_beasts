extends SceneTree
## Counts what the drawn trees (docs/battle/monsters.md §6) offer: draws trees for every species and every talent out of the data of today.
## Changes nothing. See tools/README.md.
# -- [<trees a species and talent> [<seed>]]

## One with a pool of its own and one without, shown whole.
const SHOWN: Array[StringName] = [&"emberfang", &"cinderape"]

var rng := RandomNumberGenerator.new()


func _initialize() -> void:
	var a := OS.get_cmdline_user_args()
	var count := maxi(2, int(a[0])) if a.size() > 0 else 20
	rng.seed = int(a[1]) if a.size() > 1 else 1
	for id in SHOWN:
		_show(NxContent.species(id))
	_pairs()
	for talent in range(1, 4):
		_count(talent, count)
	_alike(count)
	quit()


func _drawn(sp: NxMonster, talent: int) -> Array:
	return NxDrawnTree.draw(sp, rng, talent, NxBasics.start(sp, rng))


func _mean(l: Array) -> float:
	return l.reduce(func(s: float, v: float) -> float: return s + v, 0.0) / maxi(1, l.size())


## How many pairs of a basic skill and a first mark a monster could be offered.
func _pairs() -> void:
	var of_sides := {"own": [], "Kin": [], "Element": [], "everybody": [], "all but its own": []}
	for id in NxContent.species_ids():
		var sp := NxContent.species(id)
		var n := func(pool: StringName) -> int:
			return NxBasics.marks_of(pool).reduce(func(sum: int, m: Dictionary) -> int: return sum + NxBasics.basics_of(sp).filter(func(b: StringName) -> bool: return NxBasics.why(NxContent.card(b), m) == "").size(), 0) if pool != &"" else 0
		if not sp.marks.is_empty():
			of_sides.own.append(n.call(id))
		of_sides.Kin.append(n.call(sp.kin))
		of_sides.Element.append(n.call(sp.element))
		of_sides.everybody.append(n.call(NxBasics.GENERAL))
		of_sides["all but its own"].append(of_sides.Kin[-1] + of_sides.Element[-1] + of_sides.everybody[-1])
	for side: String in of_sides:
		print("PAIRS %s | mean %.1f | %d to %d" % [side, _mean(of_sides[side]), of_sides[side].min(), of_sides[side].max()])


func _count(talent: int, count: int) -> void:
	var entries := {}                          # of a skill knot: how many without and with ⌂ → how often
	var open := {}                             # of an upgrade knot: open to all → how often
	var later := {}                            # and with ●
	var without := 0
	var masteries := {}
	var body := {}
	var doubled := 0                           # skill knots with a basic skill twice
	var knots := 0
	for id in NxContent.species_ids():
		for k in count:
			var bodies := []
			for knot: Dictionary in _drawn(NxContent.species(id), talent):
				var home: int = knot.extra.filter(func(e: Dictionary) -> bool: return e.mark == "⌂").size()
				var all: int = knot.entries.size() + knot.extra.size()
				match knot.kind:
					"skill":
						knots += 1
						var key := "%d, with ⌂ %d" % [all - home, all]
						entries[key] = entries.get(key, 0) + 1
						var bases := {}
						for e: Dictionary in knot.entries + knot.extra:
							bases[e.node.base] = true
						doubled += int(bases.size() < all)
					"up":
						open[knot.entries.size()] = open.get(knot.entries.size(), 0) + 1
						later[all] = later.get(all, 0) + 1
						without += knot.get("without", []).size()
					"mastery":
						masteries[all] = masteries.get(all, 0) + 1
					"stat":
						bodies.append(knot.entries)
						var names: Array = knot.entries.map(func(e: Dictionary) -> String: return e.name)
						names.sort()
						body[names] = body.get(names, 0) + 1
			if not (bodies[0] + bodies[1]).any(func(e: Dictionary) -> bool: return int(e.gives.get("power", 0)) > 0):
				print("FAULT %s: no Power at the first two body knots" % id)
	print("TALENT %d | entries of a skill knot %s | the same basic skill twice in %d of %d | upgrade knots by open entries %s, by all %s, ● left out %d | entries of the mastery %s | different body knots %d" % [
			talent, entries, doubled, knots, open, later, without, masteries, body.size()])


func _ids(tree: Array) -> Array:
	return tree.filter(func(k: Dictionary) -> bool: return k.kind != "stat").reduce(func(l: Array, k: Dictionary) -> Array: return l + (k.entries + k.extra).map(func(e: Dictionary) -> String: return e.id), [])


func _share(one: Array, two: Array) -> float:
	return 100.0 * one.filter(func(id: String) -> bool: return id in two).size() / one.size()


## Of 100 entries of a tree, the body apart, how many stand in another one of the same species, of the same Kin and Element, of any.
func _alike(count: int) -> void:
	var trees := {}
	for id in NxContent.species_ids():
		trees[id] = range(mini(count, 10)).map(func(_k: int) -> Array: return _ids(_drawn(NxContent.species(id), 1)))
	var same := []
	var pair := []
	var any := []
	for a: StringName in trees:
		for x in trees[a].size():
			for y in range(x + 1, trees[a].size()):
				same.append(_share(trees[a][x], trees[a][y]))
		for b: StringName in trees:
			if a != b:
				(pair if NxContent.species(a).trees == NxContent.species(b).trees else any).append(_share(trees[a][0], trees[b][0]))
	print("ALIKE of 100 entries, talent 1 | two of one species %.0f | two species of one Kin and Element %.0f (%d pairs) | any two %.0f" % [_mean(same), _mean(pair), pair.size() / 2, _mean(any)])


func _show(sp: NxMonster) -> void:
	var start := NxBasics.start(sp, rng)
	print("TREE %s, %s; begins with %s" % [sp.display_name, NxContent.TALENT_NAMES[2], ", ".join(start.map(func(s: Dictionary) -> String: return "%s %s" % [s.mark, s.base]))])
	for k: Dictionary in NxDrawnTree.draw(sp, rng, 3, start):
		var words: Array = (k.entries + k.extra).map(func(e: Dictionary) -> String:
			return ("%s %s" % [e.get("mark", ""), e.name + (" · " + NxDrawnTree.card_name(e) if e.kind == "mark" else "")]).strip_edges())
		print("  %-12s %-8s %s" % [NxContent.STAGES[k.stage], k.kind, "  |  ".join(words)])
