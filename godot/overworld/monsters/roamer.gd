class_name Roamer
extends RefCounted
## How a monster with a model walks about on its own, wherever it roams (the map, the monster room): freely, not
## from square to square, a few strides in a row, each a little off the way of the last, then a rest, and on another
## way. A stride that would end where the place gives no room turns it aside. The roaming one is a dictionary of the
## place's, holding at least `node` (its figure), `heading`, `strides` and `rest` (`fresh`); `to` is where its last
## stride ends.

## Squares one stride covers, and its seconds.
const STRIDE := 0.62
const STRIDE_TIME := 0.5


## The state a roaming monster starts with.
static func fresh(rng: RandomNumberGenerator) -> Dictionary:
	return {heading = rng.randf() * TAU, strides = 0, rest = rng.randf_range(0.2, 1.5)}


## Lets `w` roam for `delta` seconds, `square` pixels to a square; `room` says whether it may end a stride at a point:
## `func(at: Vector2, w: Dictionary) -> bool`. Whether it set out on a stride, which ends at `w.to`.
static func roam(w: Dictionary, delta: float, rng: RandomNumberGenerator, square: float, room: Callable) -> bool:
	w.rest -= delta
	if w.rest > 0.0:
		return false
	if w.strides <= 0:
		w.strides = rng.randi_range(2, 5)
		w.heading += rng.randf_range(-1.8, 1.8)
		w.rest = rng.randf_range(0.7, 2.4)
		return false
	w.strides -= 1
	var node: Node2D = w.node
	var from := node.position
	var to := from
	var found := false
	for attempt in 6:
		to = from + Vector2.from_angle(w.heading) * square * STRIDE
		if room.call(to, w):
			found = true
			break
		w.heading += rng.randf_range(0.9, 2.2) * (1.0 if rng.randf() < 0.5 else -1.0)
	if not found:
		w.rest = 0.6
		return false
	w.heading += rng.randf_range(-0.45, 0.45)
	node.face(to - from)
	node.walk(STRIDE_TIME)
	var even: bool = node.body.walks_evenly()      # its strides flow into one another, without a halt between
	var move := node.create_tween().tween_property(node, "position", to, STRIDE_TIME)
	if not even:
		move.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	w.to = to
	w.rest = STRIDE_TIME + (0.0 if even else rng.randf_range(0.0, 0.22))
	return true
