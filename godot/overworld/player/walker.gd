class_name Walker
extends RefCounted
## How the tamer walks, in every place of the overworld alike (outside and inside a house): freely, not from square to
## square, `SPEED` squares a second and `RUN` times that while `world_run` is held. Its feet are the box `FOOT`, which
## must find room where they go; what stops them is the place's (`fits`). It slides along what stops it, and toward
## the middle of a square when it stops going up or down. A tapped square is reached along the shortest way over
## squares (`way`), each square then walked to freely. The place moves its figure's picture; this only says where the
## feet are.

const SPEED := 4.0
const RUN := 2.0
const STEP_TIME := 0.24
## The feet as a box round the foot, in squares.
const FOOT := Rect2(-0.22, -0.14, 0.44, 0.2)
const DIRS: Array[Vector2i] = [Vector2i(0, -1), Vector2i(1, 0), Vector2i(0, 1), Vector2i(-1, 0)]

## The figure that walks: it faces and plays its walk.
var figure: Node2D
## The feet, in squares.
var pos := Vector2.ZERO
## Whether the feet have room at a point (in squares): `func(at: Vector2) -> bool`.
var fits: Callable
## The squares still to walk to, the next first.
var route: Array[Vector2i] = []
## The main direction it faces.
var facing := Vector2i(0, 1)
var _clock := 0.0
## The direction the figure was last turned to.
var _faced := Vector2.ZERO


func _init(who: Node2D, room: Callable) -> void:
	figure = who
	fits = room


## The point a figure stands on in square `c`: its middle, a little toward the front.
static func feet_of(c: Vector2i) -> Vector2:
	return Vector2(c) + Vector2(0.5, 0.72)


func square() -> Vector2i:
	return Vector2i(pos.floor())


## The box of the feet at `at`, in squares.
static func box(at: Vector2) -> Rect2:
	return Rect2(at + FOOT.position, FOOT.size)


## Squares a second now: faster while `world_run` is held.
func speed() -> float:
	return SPEED * (RUN if Input.is_action_pressed(&"world_run") else 1.0)


## Where the tamer wants to go now: as the keys say, else to the next square of its route; zero when it stands.
func wanted() -> Vector2:
	var dir := Input.get_vector(&"world_west", &"world_east", &"world_north", &"world_south")
	if dir != Vector2.ZERO:
		route.clear()
	elif not route.is_empty():
		var to := feet_of(route[0])
		if pos.distance_to(to) < 0.08:
			route.pop_front()
		else:
			dir = (to - pos).normalized()
	if dir == Vector2.ZERO:
		_clock = 0.0
	return dir


## How far it would go in `dir` in `delta` seconds, in squares.
func stride(dir: Vector2, delta: float) -> Vector2:
	return dir * speed() * delta


## Walks in `dir` for `delta` seconds as far as the feet find room; whether it moved.
func walk(dir: Vector2, delta: float) -> bool:
	var main := Vector2i(int(signf(dir.x)), 0) if absf(dir.x) > absf(dir.y) else Vector2i(0, int(signf(dir.y)))
	if dir != _faced or _clock <= 0.0:          # every change of direction, also from a slant back to straight
		figure.face(dir)
		_faced = dir
	facing = main
	var step := stride(dir, delta)
	var was := pos
	if fits.call(pos + Vector2(step.x, 0)):
		pos.x += step.x
	if fits.call(pos + Vector2(0, step.y)):
		pos.y += step.y
	elif step.x == 0.0:                       # stopped going up or down: slide toward the middle of the square
		var nudge := clampf(floorf(pos.x) + 0.5 - pos.x, -absf(step.y), absf(step.y))
		if fits.call(pos + Vector2(nudge, step.y)):
			pos += Vector2(nudge, step.y)
	if pos == was:
		_clock = 0.0
		route.clear()
		return false
	_clock -= delta
	if _clock <= 0.0:
		var time := STEP_TIME * SPEED / speed()
		figure.walk(time)
		_clock = time
	return true


## The shortest way from `from` to `to` over squares, without the first; empty when there is none. `open` says
## whether one may go from a square to the next beside it: `func(a: Vector2i, b: Vector2i) -> bool`.
static func way(from: Vector2i, to: Vector2i, open: Callable) -> Array[Vector2i]:
	var out: Array[Vector2i] = []
	if from == to:
		return out
	var came := {from: from}
	var todo: Array[Vector2i] = [from]
	while not todo.is_empty() and not came.has(to):
		var c: Vector2i = todo.pop_front()
		for d in DIRS:
			var n := c + d
			if not came.has(n) and open.call(c, n):
				came[n] = c
				todo.append(n)
	if not came.has(to):
		return out
	var c := to
	while c != from:
		out.push_front(c)
		c = came[c]
	return out
