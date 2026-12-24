class_name Glide
extends RefCounted
## How the view follows the tamer in every place of the overworld: it glides after it by whole pixels of the screen and
## comes to rest soon. Gliding by parts of a pixel lets the pictures crawl, a view that stops at once makes dizzy.

## The share of its way the view makes up a second, and the pixels a second it makes at least, which end the glide.
const SPEED := 9.0
const END := 40.0

var _lag := Vector2.ZERO
var _last := Vector2.INF


## `at` on a whole pixel of the screen.
static func on_pixels(at: Vector2, view: Viewport) -> Vector2:
	var scale := view.get_screen_transform().get_scale().x
	return (at * scale).round() / scale


## Where the map stands now if it belongs at `target`; `shown` is the same for where the figure is drawn, which stands on
## whole pixels. Only the way behind is eased and rounded by itself, so that a figure walking evenly does not judder.
func follow(target: Vector2, shown: Vector2, delta: float, view: Viewport) -> Vector2:
	if _last != Vector2.INF:
		_lag += _last - target
	_last = target
	_lag = _lag.lerp(Vector2.ZERO, 1.0 - exp(-SPEED * delta)).move_toward(Vector2.ZERO, END * delta)
	return on_pixels(shown, view) + on_pixels(_lag, view)


## The next `follow` starts at rest, wherever it belongs.
func rest() -> void:
	_lag = Vector2.ZERO
	_last = Vector2.INF
