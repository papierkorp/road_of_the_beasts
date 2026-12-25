class_name InnerFengShui
extends RefCounted
## The wishes of a building (docs/inner_world/inner_world.md §3). A blueprint is a single thing with wishes of its own,
## drawn when it is found: a zone it likes, something beside it that it likes and something beside it that it does
## not. A building with a `zone` in `InnerWorld.BUILDINGS` always likes that one.
## A wish is {good: bool, kind: "zone" | "ground" | "thing", id}.


static func roll(def: Dictionary, rng: RandomNumberGenerator) -> Array:
	var zone: String = def.get("zone", InnerWorld.ZONES[rng.randi() % InnerWorld.ZONES.size()].id)
	var pool: Array = []
	for g in InnerWorld.GROUNDS:
		if g.id != "garden":                      # the ground everything starts on: liked or not, it says nothing
			pool.append({kind = "ground", id = g.id})
	for d in InnerWorld.DECO:
		if not d.has("edge") and not d.get("turned", false):
			pool.append({kind = "thing", id = d.id})
	var out: Array = [{good = true, kind = "zone", id = zone}]
	for good: bool in [true, false]:
		var wish: Dictionary = pool.pop_at(rng.randi() % pool.size())
		out.append({good = good, kind = wish.kind, id = wish.id})
	return out


static func text(w: InnerWorld, wish: Dictionary) -> String:
	var sign := "+ " if wish.good else "− "
	match wish.kind:
		"zone": return sign + "%s zone" % w._zone_def(wish.id).name
		"ground": return sign + "%s beside it" % w._ground_def(wish.id).name
	return sign + "%s beside it" % w._building_def(wish.id).name


## The squares that touch `r` by an edge.
static func ring(r: Rect2i) -> Array[Vector2i]:
	var out: Array[Vector2i] = []
	for x in range(r.position.x, r.end.x):
		out.append(Vector2i(x, r.position.y - 1))
		out.append(Vector2i(x, r.end.y))
	for y in range(r.position.y, r.end.y):
		out.append(Vector2i(r.position.x - 1, y))
		out.append(Vector2i(r.end.x, y))
	return out


## The squares by which `wish` is met for a building on `r`; empty where it is not.
static func met(w: InnerWorld, wish: Dictionary, r: Rect2i) -> Array[Vector2i]:
	var out: Array[Vector2i] = []
	if wish.kind == "zone":
		for y in range(r.position.y, r.end.y):
			for x in range(r.position.x, r.end.x):
				if w._zone_at(Vector2i(x, y)) != wish.id:
					return []
				out.append(Vector2i(x, y))
		return out
	for c in ring(r):
		if wish.kind == "ground":
			if w._is_land(c) and InnerWorld.GROUNDS[w._ground_index(c)].id == wish.id:
				out.append(c)
		else:
			var b := w._building_at(c)
			if b != {} and w._building_def(b.id).name == w._building_def(wish.id).name:      # a turned bench is a bench
				out.append(c)
	return out


## The likes met less the dislikes met.
static func harmony(w: InnerWorld, wishes: Array, r: Rect2i) -> int:
	var sum := 0
	for wish: Dictionary in wishes:
		if not met(w, wish, r).is_empty():
			sum += 1 if wish.good else -1
	return sum


## Good feng shui: everything it likes is there and nothing it does not.
static func is_good(w: InnerWorld, wishes: Array, r: Rect2i) -> bool:
	return not wishes.is_empty() and harmony(w, wishes, r) == wishes.filter(func(x: Dictionary) -> bool: return x.good).size()


## The wishes in lines, each marked if met on `r`, and the harmony.
static func report(w: InnerWorld, wishes: Array, r: Rect2i) -> String:
	var out := ""
	for wish: Dictionary in wishes:
		out += "%s%s\n" % [text(w, wish), "" if met(w, wish, r).is_empty() else ("  ✓" if wish.good else "  ✗")]
	return out + "Harmony %d%s" % [harmony(w, wishes, r), ": good feng shui" if is_good(w, wishes, r) else ""]
