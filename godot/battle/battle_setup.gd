class_name BattleSetup
extends RefCounted
## Everything a battle is told, and the only way into it: whoever wants a battle fills one of these and calls `open`.
## The battle asks nobody for more. It does not know where a fighter comes from, how it grew, or what follows; it tells
## the way out that was chosen how it ended.

const SCENE := "res://battle/screen/battle.tscn"

## The setup of the battle that is opened next, or runs.
static var next: BattleSetup = null

## The monsters of both sides, up to three each: finished fighters, the moulds of their Statues and Copies.
var teams: Array = [[] as Array[NxUnit], [] as Array[NxUnit]]
## The tamer of each side (`NxBattle.new_tamer`); without skills there is none.
var tamers: Array[Dictionary] = [NxBattle.new_tamer(), NxBattle.new_tamer()]
## Which sides are played at this device; the AI plays the others.
var human: Array[bool] = [true, false]
## Side two is a wild monster: side one may lay the Seal and catch it.
var wild := false
## The show board in place of a battle: a board set by hand, on which nothing ends the battle.
var showcase := false
## The monsters that can be set on the show board: [name, func() -> NxUnit] each.
var bench: Array = []
## The ways out, in the order shown: {text, pause: shown in the pause menu, end: shown when the battle is over,
## act: func(tree: SceneTree, result: Dictionary)}. The result: {winner: 0 or 1, 2 a draw, -1 not ended, rounds, caught}.
var ways: Array[Dictionary] = []


func way(text: String, act: Callable, pause := true, end := true) -> void:
	ways.append({text = text, act = act, pause = pause, end = end})


func open(tree: SceneTree) -> void:
	next = self
	tree.paused = false
	tree.change_scene_to_file(SCENE)


## Two against two made by hand here, for a battle opened by nobody: the scene started on its own.
static func example() -> BattleSetup:
	var s := BattleSetup.new()
	for side in 2:
		s.teams[side].append(_fighter("Ram", 1, Color(0.62, 0.45, 0.32), [
			_card("Charge", &"surge", 2, 3, 0, &"line2"), _card("Butt", &"strike", 1, 1, 1, &"front")]))
		s.teams[side].append(_fighter("Hawk", 2, Color(0.45, 0.52, 0.6), [
			_card("Dive", &"surge", 2, 3, 0, &"far"), _card("Gust", &"strike", 1, 0, 2, &"line2")]))
	s.way("Again", func(tree: SceneTree, _result: Dictionary) -> void: example().open(tree))
	return s


static func _fighter(name: String, movement: int, color: Color, skills: Array) -> NxUnit:
	var u := NxUnit.new()
	u.name = name
	u.max_hp = 4
	u.max_ap = 2
	u.power = 2
	u.movement = movement
	u.speed = movement * 20
	u.look = {id = &"", kin = 0, body = "auto", color = color, mark = &""}
	u.skills.assign(skills)
	return u


## A card of the basic skill `kind`, a Strike or a Surge, without marks, with its own numbers and name.
static func _card(name: String, kind: StringName, cost: int, damage: int, push: int, shape: StringName) -> Dictionary:
	return {id = StringName(name.to_lower()), name = name, kind = kind, basic = kind, base = kind, cost = cost, damage = damage, push = push, shape = shape,
			category = [&"attack/announced" if kind == &"surge" else &"attack/at_once"] as Array[StringName], way = &"", reach = 0, lays = &"block", hits = 1, uses = 0,
			gives = {}, marks = {}, marked = [], announces = {}, price = false, speed = 0}
