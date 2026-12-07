class_name SheetFigure
extends Node2D
## A figure of the 2D board from a painted sheet: nine poses of one monster in a grid of 3 × 3 cells
## (`assets/monster/<species id>_sheet.png`). It has the movements of `MonsterBody` under the same names, made by
## changing the pose and moving, tilting and tinting the picture. Look only: no rule reads it.
##
## The sheet: every cell `CELL` pixels wide, the paper cut away, every pose looking to the right with its feet on
## the line `BASE` pixels below the top of its cell. Poses by row: seen from the front standing, striking, hit;
## the same seen from behind; gathering from the front, gathering from behind, fallen.

signal fell

const SHEETS := "res://assets/monster/%s_sheet.png"
const CELL := 340.0
const BASE := 324.0
## How wide a cell is laid, in squares.
const SIZE := 1.05
enum Pose { STAND, STRIKE, HIT, GATHER, DOWN }
## The cell of a pose seen from the front and from behind.
const CELLS := {Pose.STAND: [0, 3], Pose.STRIKE: [1, 4], Pose.HIT: [2, 5], Pose.GATHER: [6, 7], Pose.DOWN: [8, 8]}

var down := false
var _pic: Sprite2D
var _square := 100.0
var _back := false
var _dir := Vector2(0, 1)
var _pose := Pose.STAND
var _tween: Tween
var _time := 0.0


static func has_sheet(species: StringName) -> bool:
	return ResourceLoader.exists(SHEETS % String(species))


## The figure of `species` for squares of `square` pixels; its feet stand on the node.
static func create(species: StringName, square: float) -> SheetFigure:
	var f := SheetFigure.new()
	f._square = square
	f._pic = Sprite2D.new()
	f._pic.texture = load(SHEETS % String(species))
	f._pic.hframes = 3
	f._pic.vframes = 3
	f._pic.centered = false
	f._pic.offset = Vector2(-CELL / 2.0, -BASE)
	f._pic.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	f._pic.scale = Vector2.ONE * square * SIZE / CELL
	f.add_child(f._pic)
	f._show()
	return f


## Squares of another size.
func resize(square: float) -> void:
	_square = square
	_pic.scale = Vector2.ONE * square * SIZE / CELL


func _process(delta: float) -> void:
	_time += delta
	if _pose == Pose.STAND and not down:                # it breathes
		_pic.scale.y = _square * SIZE / CELL * (1.0 + 0.012 * sin(_time * 2.4))


func _show() -> void:
	_pic.frame = CELLS[_pose][1 if _back else 0]
	# a pose looks to the right: one that looks down the board or to the left is mirrored
	_pic.flip_h = _dir.x < 0.0 or (_dir.x == 0.0 and _dir.y > 0.0)
	if _pose == Pose.DOWN:
		_pic.flip_h = not _pic.flip_h          # the fallen pose looks to the left


func _set_pose(pose: Pose) -> void:
	_pose = pose
	_show()


func _begin() -> Tween:
	if down or not is_inside_tree():
		return null
	if _tween != null:
		_tween.kill()
	_pic.position = Vector2.ZERO
	_pic.rotation = 0.0
	_pic.modulate = Color.WHITE
	_pic.scale = Vector2.ONE * _square * SIZE / CELL
	_tween = create_tween()
	return _tween


## Turn to a board direction: up the board shows the back.
func face(dir: Vector2, _at_once := false) -> void:
	if dir.length_squared() < 0.001:
		return
	_dir = dir
	_back = dir.y < 0.0
	_show()


func walk(seconds: float) -> void:
	var tw := _begin()
	if tw == null:
		return
	var hops := maxi(1, roundi(seconds / 0.2))
	for i in hops:
		tw.tween_property(_pic, "position:y", -_square * 0.08, seconds / hops / 2.0).set_ease(Tween.EASE_OUT)
		tw.tween_property(_pic, "position:y", 0.0, seconds / hops / 2.0).set_ease(Tween.EASE_IN)


## Draw back, lunge and return. The blow lands `MonsterBody.strike_time()` after the start.
func attack() -> void:
	var tw := _begin()
	if tw == null:
		return
	var d := _dir.normalized() * _square
	tw.tween_property(_pic, "position", -d * 0.08, 0.07)
	tw.tween_callback(_set_pose.bind(Pose.STRIKE))
	tw.tween_property(_pic, "position", d * 0.3, 0.08).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	tw.tween_interval(0.12)
	tw.tween_property(_pic, "position", Vector2.ZERO, 0.2).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tw.tween_callback(_set_pose.bind(Pose.STAND))


## A skill that is no blow: it gathers and swells.
func cast() -> void:
	var tw := _begin()
	if tw == null:
		return
	var s := _pic.scale
	_set_pose(Pose.GATHER)
	tw.tween_property(_pic, "scale", s * 1.1, 0.15).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tw.tween_interval(0.3)
	tw.tween_property(_pic, "scale", s, 0.15)
	tw.tween_callback(_set_pose.bind(Pose.STAND))


func hit(delay := 0.0) -> void:
	var tw := _begin()
	if tw == null:
		return
	if delay > 0.0:
		tw.tween_interval(delay)
	tw.tween_callback(_set_pose.bind(Pose.HIT))
	tw.tween_property(_pic, "modulate", Color(1.0, 0.45, 0.4), 0.05)
	tw.tween_property(_pic, "position:x", _square * 0.05, 0.04)
	tw.tween_property(_pic, "position:x", -_square * 0.05, 0.06)
	tw.tween_property(_pic, "position:x", 0.0, 0.05)
	tw.tween_property(_pic, "modulate", Color.WHITE, 0.2)
	tw.tween_callback(_set_pose.bind(Pose.STAND))


## Shoved along `board_dir`: it leans back against the way it is moved.
func pushed(board_dir: Vector2, seconds: float) -> void:
	var tw := _begin()
	if tw == null:
		return
	_set_pose(Pose.HIT)
	var lean := 0.22 * (signf(board_dir.x) if board_dir.x != 0.0 else (-1.0 if _pic.flip_h else 1.0))
	tw.tween_property(_pic, "rotation", lean, seconds * 0.4)
	tw.tween_property(_pic, "rotation", 0.0, seconds * 0.6)
	tw.tween_callback(_set_pose.bind(Pose.STAND))


func healed(delay := 0.0) -> void:
	var tw := _begin()
	if tw == null:
		return
	if delay > 0.0:
		tw.tween_interval(delay)
	tw.tween_property(_pic, "modulate", Color(0.6, 1.0, 0.8), 0.1)
	tw.tween_property(_pic, "modulate", Color.WHITE, 0.3)


func defeated(delay := 0.0) -> void:
	var tw := _begin()
	if tw == null:
		return
	down = true
	if delay > 0.0:
		tw.tween_interval(delay)
	tw.tween_callback(_set_pose.bind(Pose.DOWN))
	tw.tween_interval(0.45)
	tw.tween_property(_pic, "modulate:a", 0.0, 0.35)
	tw.tween_callback(fell.emit)
