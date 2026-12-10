class_name SheetFigure
extends Node2D
## A figure of the 2D board from a painted sheet: nine poses of one monster in a grid of 3 × 3 cells
## (`assets/monster/<species id>_sheet.png`). It has the movements of `MonsterBody` under the same names, made by
## changing the pose and moving, squashing, stretching, leaning and tinting the picture. Look only: no rule reads it.
##
## Three nodes: the figure stands on the board, `_rig` carries the movement of one action and is set back when the
## next begins, `_pic` carries what never stops (breath, sway, the squeeze of a turn).
##
## The sheet: every cell `CELL` pixels wide, the paper cut away, every pose looking to the right with its feet on
## the line `BASE` pixels below the top of its cell. Poses by row: seen from the front standing, striking, hit;
## the same seen from behind; gathering from the front, gathering from behind, fallen.

signal fell

const SHEETS := "res://assets/monster/%s_sheet.png"
## A paper figure: two cells side by side, seen from the front and from behind, cut and laid like the cells of a
## sheet. It has no poses: every movement is made with the one picture, and it falls by tipping over.
const PAPERS := "res://assets/monster/%s_paper.png"
const CELL := 340.0
const BASE := 324.0
## How wide a cell is laid, in squares.
const SIZE := 1.05
enum Pose { STAND, STRIKE, HIT, GATHER, DOWN }
## The cell of a pose seen from the front and from behind.
const CELLS := {Pose.STAND: [0, 3], Pose.STRIKE: [1, 4], Pose.HIT: [2, 5], Pose.GATHER: [6, 7], Pose.DOWN: [8, 8]}

var down := false
var _rig: Node2D
var _pic: Sprite2D
var _square := 100.0
var _back := false
var _dir := Vector2(0, 1)
var _pose := Pose.STAND
var _paper := false
var _tween: Tween
var _time := 0.0
## The width of the picture while it turns: 1 at rest.
var _turn := 1.0
var _turning: Tween


static func has_sheet(species: StringName) -> bool:
	return ResourceLoader.exists(SHEETS % String(species)) or ResourceLoader.exists(PAPERS % String(species))


## The figure of `species` for squares of `square` pixels; its feet stand on the node.
static func create(species: StringName, square: float) -> SheetFigure:
	var paper := not ResourceLoader.exists(SHEETS % String(species)) or (not NxSession.poses and ResourceLoader.exists(PAPERS % String(species)))
	return of_picture(load((PAPERS if paper else SHEETS) % String(species)), paper, square)


## The figure from a picture: a paper figure of two cells (`paper`) or a sheet of nine poses.
static func of_picture(picture: Texture2D, paper: bool, square: float) -> SheetFigure:
	var f := SheetFigure.new()
	f._square = square
	f._rig = Node2D.new()
	f.add_child(f._rig)
	f._pic = Sprite2D.new()
	f._paper = paper
	f._pic.texture = picture
	f._pic.hframes = 2 if f._paper else 3
	f._pic.vframes = 1 if f._paper else 3
	f._pic.centered = false
	f._pic.offset = Vector2(-CELL / 2.0, -BASE)
	f._pic.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	f._rig.add_child(f._pic)
	f._time = randf() * TAU                    # no two figures breathe in step
	f._show()
	f._process(0.0)
	return f


## Squares of another size.
func resize(square: float) -> void:
	_square = square
	_process(0.0)


func _process(delta: float) -> void:
	_time += delta
	var base := _square * SIZE / CELL
	var breath := 0.0 if down else sin(_time * 2.6)
	# it breathes: taller and a little narrower, then back; standing it also sways
	_pic.scale = Vector2(base * _turn * (1.0 - 0.012 * breath), base * (1.0 + 0.028 * breath))
	_pic.skew = 0.02 * sin(_time * 1.1) if _pose == Pose.STAND and not down else 0.0


func _show() -> void:
	_pic.frame = (1 if _back else 0) if _paper else CELLS[_pose][1 if _back else 0]
	# a pose looks to the right: one that looks down the board or to the left is mirrored
	_pic.flip_h = _dir.x < 0.0 or (_dir.x == 0.0 and _dir.y > 0.0)
	_pic.rotation = (-PI / 2.0 if _pic.flip_h else PI / 2.0) if _paper and _pose == Pose.DOWN else 0.0      # paper tips over
	if _pose == Pose.DOWN and not _paper:
		_pic.flip_h = not _pic.flip_h          # the fallen pose looks to the left


func _set_pose(pose: Pose) -> void:
	_pose = pose
	_show()


func _begin() -> Tween:
	if down or not is_inside_tree():
		return null
	if _tween != null:
		_tween.kill()
	_rig.position = Vector2.ZERO
	_rig.rotation = 0.0
	_rig.skew = 0.0
	_rig.scale = Vector2.ONE
	_rig.modulate = Color.WHITE
	if _pose != Pose.STAND:
		_set_pose(Pose.STAND)
	_tween = create_tween()
	return _tween


## Squash (`wide` > 1) or stretch (`wide` < 1) from the feet; the height answers so that the figure keeps its mass.
func _shape(tw: Tween, wide: float, seconds: float) -> PropertyTweener:
	return tw.tween_property(_rig, "scale", Vector2(wide, 2.0 - wide), seconds)


## To which side the picture leans for a board direction: with it sideways, else the way the picture looks.
func _side(dir: Vector2) -> float:
	if dir.x != 0.0:
		return signf(dir.x)
	return -1.0 if _pic.flip_h else 1.0


## Turn to a board direction: up the board shows the back. A turn squeezes the picture thin and opens it again.
func face(dir: Vector2, at_once := false) -> void:
	if dir.length_squared() < 0.001:
		return
	var was := [_pic.frame, _pic.flip_h]
	_dir = dir
	_back = dir.y < 0.0
	_show()
	if at_once or down or not is_inside_tree() or was == [_pic.frame, _pic.flip_h]:
		return
	if _turning != null:
		_turning.kill()
	_turn = 0.35
	_turning = create_tween()
	_turning.tween_property(self, "_turn", 1.0, 0.14).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


## Hops: it ducks, leaps stretched and leaning forward, lands flat and comes up again.
func walk(seconds: float) -> void:
	var tw := _begin()
	if tw == null:
		return
	var hops := maxi(1, roundi(seconds / 0.22))
	var part := seconds / hops
	var lean := 0.1 * _side(_dir)
	for i in hops:
		_shape(tw, 1.1, part * 0.15)
		_shape(tw, 0.92, part * 0.3).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		tw.parallel().tween_property(_rig, "position:y", -_square * 0.16, part * 0.3) \
			.set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		tw.parallel().tween_property(_rig, "skew", lean, part * 0.3)
		_shape(tw, 1.0, part * 0.3).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
		tw.parallel().tween_property(_rig, "position:y", 0.0, part * 0.3) \
			.set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
		tw.parallel().tween_property(_rig, "skew", 0.0, part * 0.3)
		_shape(tw, 1.12, part * 0.1)
		_shape(tw, 1.0, part * 0.15)


## Duck and draw back, lunge stretched, hold, return. The blow lands `MonsterBody.strike_time()` after the start.
func attack() -> void:
	var tw := _begin()
	if tw == null:
		return
	var d := _dir.normalized() * _square
	var lean := 0.16 * _side(_dir)
	tw.tween_property(_rig, "position", -d * 0.12, 0.09).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tw.parallel().tween_property(_rig, "scale", Vector2(1.12, 0.88), 0.09)
	tw.parallel().tween_property(_rig, "skew", -lean, 0.09)
	tw.tween_callback(_set_pose.bind(Pose.STRIKE))
	tw.tween_property(_rig, "position", d * 0.42, 0.06).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	tw.parallel().tween_property(_rig, "scale", Vector2(1.14, 0.94), 0.06)
	tw.parallel().tween_property(_rig, "skew", lean, 0.06)
	tw.tween_property(_rig, "scale", Vector2.ONE, 0.1).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tw.parallel().tween_property(_rig, "position", d * 0.36, 0.1)
	tw.tween_interval(0.06)
	tw.tween_property(_rig, "position", Vector2.ZERO, 0.22).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN_OUT)
	tw.parallel().tween_property(_rig, "skew", 0.0, 0.22)
	tw.tween_callback(_set_pose.bind(Pose.STAND))
	_shape(tw, 1.05, 0.06)
	_shape(tw, 1.0, 0.1)


## A skill that is no blow: it ducks, rises swelling and bright, trembles and settles.
func cast() -> void:
	var tw := _begin()
	if tw == null:
		return
	_shape(tw, 1.1, 0.08)
	tw.tween_callback(_set_pose.bind(Pose.GATHER))
	tw.tween_property(_rig, "scale", Vector2(1.12, 1.16), 0.16).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tw.parallel().tween_property(_rig, "position:y", -_square * 0.06, 0.16)
	tw.parallel().tween_property(_rig, "modulate", Color(1.35, 1.3, 1.15), 0.16)
	for i in 3:
		tw.tween_property(_rig, "scale", Vector2(1.08, 1.12), 0.05)
		tw.tween_property(_rig, "scale", Vector2(1.12, 1.16), 0.05)
	tw.tween_property(_rig, "scale", Vector2.ONE, 0.16).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	tw.parallel().tween_property(_rig, "position:y", 0.0, 0.16)
	tw.parallel().tween_property(_rig, "modulate", Color.WHITE, 0.16)
	tw.tween_callback(_set_pose.bind(Pose.STAND))
	_shape(tw, 1.06, 0.05)
	_shape(tw, 1.0, 0.1)


## A flash, a squash under the blow, a shake that dies away.
func hit(delay := 0.0) -> void:
	var tw := _begin()
	if tw == null:
		return
	if delay > 0.0:
		tw.tween_interval(delay)
	tw.tween_callback(_set_pose.bind(Pose.HIT))
	tw.tween_callback(func() -> void: _rig.modulate = Color(2.2, 2.0, 1.9))
	tw.tween_property(_rig, "scale", Vector2(1.16, 0.84), 0.05)
	tw.tween_property(_rig, "modulate", Color(1.0, 0.5, 0.45), 0.06)
	tw.parallel().tween_property(_rig, "position:x", _square * 0.08, 0.06)
	tw.tween_property(_rig, "position:x", -_square * 0.07, 0.06)
	tw.parallel().tween_property(_rig, "scale", Vector2(0.95, 1.05), 0.06)
	tw.tween_property(_rig, "position:x", _square * 0.04, 0.05)
	tw.tween_property(_rig, "position:x", -_square * 0.02, 0.05)
	tw.tween_property(_rig, "position:x", 0.0, 0.05)
	tw.parallel().tween_property(_rig, "scale", Vector2.ONE, 0.1)
	tw.parallel().tween_property(_rig, "modulate", Color.WHITE, 0.2)
	tw.tween_callback(_set_pose.bind(Pose.STAND))


## Shoved along `board_dir`: it leans back against the way it is moved and rocks forward as it stops.
func pushed(board_dir: Vector2, seconds: float) -> void:
	var tw := _begin()
	if tw == null:
		return
	_set_pose(Pose.HIT)
	var lean := -0.3 * _side(board_dir)
	tw.tween_property(_rig, "skew", lean, seconds * 0.25).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tw.parallel().tween_property(_rig, "scale", Vector2(1.06, 0.94), seconds * 0.25)
	tw.tween_interval(seconds * 0.45)
	tw.tween_property(_rig, "skew", -lean * 0.4, seconds * 0.3)
	tw.parallel().tween_property(_rig, "scale", Vector2.ONE, seconds * 0.3)
	tw.tween_callback(_set_pose.bind(Pose.STAND))
	tw.tween_property(_rig, "skew", 0.0, 0.14).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


## It lights up green and rises on its toes.
func healed(delay := 0.0) -> void:
	var tw := _begin()
	if tw == null:
		return
	if delay > 0.0:
		tw.tween_interval(delay)
	tw.tween_property(_rig, "modulate", Color(0.75, 1.4, 1.0), 0.1)
	tw.parallel().tween_property(_rig, "scale", Vector2(0.94, 1.08), 0.1)
	tw.parallel().tween_property(_rig, "position:y", -_square * 0.05, 0.1)
	tw.tween_property(_rig, "modulate", Color.WHITE, 0.3)
	tw.parallel().tween_property(_rig, "scale", Vector2.ONE, 0.3).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tw.parallel().tween_property(_rig, "position:y", 0.0, 0.3)


## It staggers, drops flat with a bounce and fades.
func defeated(delay := 0.0) -> void:
	var tw := _begin()
	if tw == null:
		return
	down = true
	if delay > 0.0:
		tw.tween_interval(delay)
	tw.tween_callback(_set_pose.bind(Pose.HIT))
	tw.tween_property(_rig, "skew", -0.25 * _side(_dir), 0.14)
	tw.parallel().tween_property(_rig, "scale", Vector2(0.94, 1.06), 0.14)
	tw.tween_callback(_set_pose.bind(Pose.DOWN))
	tw.tween_callback(func() -> void:
		_rig.skew = 0.0
		_rig.scale = Vector2(0.9, 1.15)
		_rig.position.y = -_square * 0.1)
	tw.tween_property(_rig, "position:y", 0.0, 0.1).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	tw.tween_property(_rig, "scale", Vector2(1.14, 0.8), 0.06)
	tw.tween_property(_rig, "scale", Vector2.ONE, 0.2).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tw.tween_interval(0.25)
	tw.tween_property(_rig, "modulate:a", 0.0, 0.35)
	tw.tween_callback(fell.emit)
