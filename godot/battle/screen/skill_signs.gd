class_name SkillSigns
extends RefCounted
## The signs of a skill, a mark or a passive (`BattleTerms.SIGNS`) as every screen shows them: in the battle, the tree, the setup, the
## Skill Kit and the overview. First the basic skill, then what it does besides; the one of an announced attack is red. Each says in its
## tooltip what it stands for.

## What is in force on a Copy and shown at its figure: the name and what it means, for the help.
const STATES := {
	&"cover": ["Cover", "the next skill that strikes it deals nothing"],
	&"thorns": ["Thorns", "hurts an enemy that comes beside it"],
	&"rooted": ["Rooted", "nothing moves it"],
	&"held": ["Held", "cannot step in its next turn, or in this one"],
}

## The colour of the pool a mark comes from: a Kin, an Element, everybody's, the own one of a species.
const SOURCES := {"kin": UiTheme.GOOD, "elem": Color(0.78, 0.69, 0.91), "general": UiTheme.TEXT, "own": UiTheme.ACCENT}


static func source_color(pool: StringName) -> Color:
	return SOURCES.get(String(pool).get_slice("_", 0), SOURCES.own)


## A card as `CardLines` has it, in BBCode: every mark with its sign, its name in the colour of its pool.
static func card_text(c: Dictionary) -> String:
	var lines: Array = [CardLines.facts(c)] + CardLines.base(c)
	for its: Dictionary in c.get("marked", []):
		lines.append("%s[color=#%s]%s[/color]: %s" % [text(its.cats.slice(0, 1), 18), source_color(its.pool).to_html(false), its.name, its.text])
	if int(c.get("speed", 0)) != 0:
		lines.append(BattleTerms.speed_text(c.speed))
	return "\n   + ".join(lines)


## Those of `STATES` that are in force on `u`.
static func states(b: NxBattle, u: NxUnit) -> Array[StringName]:
	var out: Array[StringName] = []
	if u.statue or not u.alive:
		return out
	var home := b.statue_at(u.pos)
	if u.ward:
		out.append(&"cover")
	if u.bristling > 0:
		out.append(&"thorns")
	if u.guard == 2 or (u.fast or u.traits.has(&"deepsoil") and home != null and home.index == u.copy_of) and not b.unrooted(u):
		out.append(&"rooted")
	if u.held in [1, 2]:
		out.append(&"held")
	return out


## The sign of a state in a text with BBCode, on its own or in front of what it means.
static func state_picture(state: StringName, size := 20) -> String:
	return "[img width=%d height=%d color=#%s]%s[/img]" % [size, size, (UiTheme.WARN if state == &"held" else UiTheme.ACCENT).to_html(false), UiTheme.ICONS % ("state_%s" % state)]


## The signs of `categories` side by side, `size` pixels each.
static func row(categories: Array, size := 24, ink := UiTheme.ACCENT, announced := UiTheme.WARN) -> HBoxContainer:
	var out := HBoxContainer.new()
	out.add_theme_constant_override("separation", 5)
	out.mouse_filter = Control.MOUSE_FILTER_IGNORE
	for c: StringName in categories:
		out.add_child(icon(BattleTerms.sign_of(c), size, ink, announced))
	return out


static func icon(sign: StringName, size := 24, ink := UiTheme.ACCENT, announced := UiTheme.WARN) -> TextureRect:
	var r := UiTheme.icon_rect(BattleTerms.sign_icon(sign), size, announced if sign == &"surge" else ink)
	r.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	r.mouse_filter = Control.MOUSE_FILTER_PASS      # a press goes on to the button it lies on
	r.tooltip_text = BattleTerms.sign_text(sign)
	return r


## The same for a text with BBCode.
static func text(categories: Array, size := 20) -> String:
	return "".join(categories.map(func(c: StringName) -> String: return picture(BattleTerms.sign_of(c), size) + " "))


static func picture(sign: StringName, size := 20) -> String:
	return "[img width=%d height=%d color=#%s tooltip=\"%s\"]%s[/img]" % [size, size, (UiTheme.WARN if sign == &"surge" else UiTheme.ACCENT).to_html(false),
			BattleTerms.sign_text(sign), UiTheme.ICONS % BattleTerms.sign_icon(sign)]


## What each sign stands for, small, in as many rows as the width asks for. `speed`: a number in front of the signs is explained too.
static func legend(speed := false, size := 20) -> HFlowContainer:
	var flow := HFlowContainer.new()
	flow.add_theme_constant_override("h_separation", 16)
	flow.add_theme_constant_override("v_separation", 2)
	for sign: StringName in BattleTerms.SIGNS:
		var one := HBoxContainer.new()
		one.add_theme_constant_override("separation", 6)
		one.tooltip_text = BattleTerms.sign_text(sign)
		one.add_child(icon(sign, size))
		one.add_child(UiTheme.label(BattleTerms.SIGNS[sign][0], UiTheme.SMALL, UiTheme.DIM))
		flow.add_child(one)
	if speed:
		flow.add_child(UiTheme.label("+2  Speed", UiTheme.SMALL, UiTheme.DIM))
	return flow
