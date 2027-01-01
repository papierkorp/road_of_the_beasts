extends RefCounted
## The shapes the rules are tested with, whatever shape the skills begin with in the game: tests of rules do not
## change when numbers and shapes are tuned.

## Plain cards for the tests of the rules, named by what they are: the game's own are basic skills with marks or belong to one monster.
const PLAIN := {
	&"shove": {kind = &"strike", push = 2}, &"tug": {kind = &"strike", push = -1, shape = &"far"},
	&"pull_around": {kind = &"strike", push = -1, shape = &"ring2"}, &"push_around": {kind = &"strike", push = 1, shape = &"ring"},
	&"charge": {kind = &"dash", push = 1, reach = 2}, &"dash_through": {kind = &"dash", reach = 2, also = &"through"},
	&"hit_line": {kind = &"strike", cost = 2, damage = 1, shape = &"line2"}, &"hit_push": {kind = &"strike", cost = 2, damage = 1, push = 1},
	&"hit_wide": {kind = &"strike", cost = 2, damage = 1, shape = &"arc"}, &"hit_around": {kind = &"strike", cost = 2, damage = 1, shape = &"ring"},
	&"hit_dash": {kind = &"dash", cost = 2, damage = 1, reach = 3},
	&"late_wide": {kind = &"surge", cost = 2, damage = 2, shape = &"arc"}, &"late_around": {kind = &"surge", cost = 2, damage = 1, shape = &"ring"},
	&"late_far": {kind = &"surge", cost = 2, damage = 2, shape = &"far"}, &"late_step": {kind = &"surge", cost = 2, damage = 2, shape = &"far", basic = &"surge", way = &"", marks = {"step": 1}},
	&"late_flow": {kind = &"surge", cost = 2, damage = 2, shape = &"line2", basic = &"surge", way = &"", marks = {"flow": 1}},
}
## Those that count as a Strike, as a Surge and as a skill of a Kin.
const STRIKES: Array[StringName] = [&"hit_line", &"hit_push", &"hit_wide", &"hit_around", &"hit_dash"]
const SURGES: Array[StringName] = [&"late_wide", &"late_around", &"late_far", &"late_step", &"late_flow"]
const OF_KINS: Array[StringName] = [&"shove", &"tug", &"pull_around", &"push_around", &"charge", &"dash_through", &"strengthen_root", &"split"]


## The card `id` of `PLAIN` or of the game.
static func card(id: StringName) -> Dictionary:
	if not PLAIN.has(id):
		return NxContent.card(id)
	var c := {id = id, name = String(id).capitalize()}
	c.merge(PLAIN[id], true)
	return filled(c)


## What the battle reads of every card, where a test card does not say it; `also`, a word of the marks (`NxMarks`), goes among its marks.
static func filled(c: Dictionary) -> Dictionary:
	c.merge({base = c.get("id", &""), basic = &"", cost = 1, damage = 0, push = 0, category = [] as Array[StringName], shape = &"front", way = &"", reach = 0,
		lays = &"block", hits = 1, uses = 0, gives = {}, marks = {}, marked = [], announces = {}, price = false, speed = 0})
	var also: StringName = c.get("also", &"")
	if also != &"":
		c.marks = c.marks.duplicate()
		c.marks[String({&"rouse": &"gain"}.get(also, also))] = 1
	c.erase("also")
	if c.get("strike", false):
		c.basic = &"strike"
	return c


## Damage as an announced attack deals it: a blow at once is held to 1.
static func blow(x: NxBattle, u: NxUnit, amount: int) -> void:
	x._announced = true
	x._damage(u, amount, "test", &"skill")
	x._announced = false


## Leaves every Statue room for Copies up to `most`, the next one `copy_rounds` rounds off: what is called in the fight
## can be seen without a fall first.
static func room(x: NxBattle, most: int) -> void:
	for st in x.units:
		if st.statue and st.copies < most:
			st.copies = most
			st.next_copy = x.round_no + st.copy_rounds
