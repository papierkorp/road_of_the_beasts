class_name SkillSigns
extends RefCounted
## The signs of a skill, an upgrade or a passive (`BattleTerms.SIGNS`) as every screen shows them: in the battle, the tree, the setup, the
## Skill Kit and the overview. First the basic skill, then what it does besides; the one of an announced attack is red. Each says in its
## tooltip what it stands for.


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
