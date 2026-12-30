class_name NxThinker
extends RefCounted
## Lets `NxAi` think beside the game, so that the picture never stands still: it plans on a quiet copy of the battle in a
## thread of its own. `NxAi` keeps what it needs for a plan in static variables, so there is one search at a time in the
## whole game: a new one first drops the one that runs. Call it from the main thread alone.

static var _running: NxThinker = null

var _thread: Thread = null
## The battle it thinks about, and how it stood then (`_stand`).
var _battle: NxBattle = null
var _stood := 0


## Begins to think about the turn of the active Copy of `b`.
func start(b: NxBattle, difficulty := NxAi.HARD, style := NxAi.FREE) -> void:
	if _running != null:
		_running.drop()
	_battle = b
	_stood = _stand(b)
	_running = self
	_thread = Thread.new()
	_thread.start(NxAi.plan.bind(b.clone(true), difficulty, style))


func thinking() -> bool:
	return _thread != null and _thread.is_alive()


## The plan, once it no longer thinks; null when there is none or the battle has changed since: then it has to think anew.
func take(b: NxBattle) -> Variant:
	if _thread == null:
		return null
	var out: Variant = _thread.wait_to_finish()
	var same := b == _battle and _stand(b) == _stood
	_forget()
	return out if same else null


## Gives up a search that runs, at the next action it tries, and waits for its thread to end.
func drop() -> void:
	if _thread == null:
		return
	NxAi.stop = true
	_thread.wait_to_finish()
	NxAi.stop = false
	_forget()


func _forget() -> void:
	_thread = null
	_battle = null
	_stood = 0
	if _running == self:
		_running = null


## Tells whether a battle has changed: a number, for a key of `NxAi` holds lists that change with the battle.
static func _stand(b: NxBattle) -> int:
	return hash([b.serial, b.active().ap, b.active().pace, NxAi._key(b)])
