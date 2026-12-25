class_name UiTheme
extends RefCounted
## The look of every screen: dark lacquer framed in bronze (`FretBox`), silk for what is written, gold for headings and
## prices, jade for what is learned and good, the red of a seal for what is closed, lost or a warning.
## Fonts: a serif with brush endings for titles, a plain sans for everything that is read (ui/fonts, SIL Open
## Font License). What is drawn on a board or a map has the palette of the painted world below.

const LACQUER := Color(0.105, 0.12, 0.108)
const LACQUER_LIGHT := Color(0.17, 0.19, 0.165)
const BRONZE := Color(0.67, 0.55, 0.33)
const JADE_DEEP := Color(0.17, 0.34, 0.27)

const TEXT := Color(0.91, 0.87, 0.77)
const DIM := Color(0.66, 0.63, 0.54)
const ACCENT := Color(0.88, 0.76, 0.48)
const WARN := Color(0.90, 0.47, 0.38)
const GOOD := Color(0.55, 0.78, 0.63)
## The two sides of a battle and what belongs to none, as text on lacquer.
const SIDE_TEXT := [Color(0.55, 0.74, 0.95), Color(0.93, 0.70, 0.33), Color(0.70, 0.76, 0.55)]

const TEXT_SIZE := 22
const SMALL := 18
const TITLE := 36

## The palette of what is drawn on the ground of a world, a board or a plate: ink, paper and the colours of seals.
const PAPER := Color(0.937, 0.902, 0.824)
const PAPER_LIGHT := Color(0.968, 0.945, 0.886)
const PAPER_SHADE := Color(0.893, 0.851, 0.757)
const INK := Color(0.122, 0.11, 0.098)
const INK_SOFT := Color(0.40, 0.365, 0.32)
const CINNABAR := Color(0.706, 0.208, 0.169)
const JADE := Color(0.20, 0.50, 0.42)
const OCHRE := Color(0.56, 0.39, 0.10)
## The two sides of a battle: ink blue for the player, amber for the opponent; then moss for what belongs to no
## side. Cinnabar is no side: it is damage.
const SIDE := [Color(0.20, 0.36, 0.56), Color(0.72, 0.50, 0.12), Color(0.36, 0.42, 0.24)]

const TITLE_FONT := "res://look/ui/fonts/ShipporiMincho-Bold-Latin.ttf"
const TEXT_FONT := "res://look/ui/fonts/SourceSans3.ttf"
const PAPER_SHADER := "res://look/ui/paper.gdshader"
const ICONS := "res://look/ui/icons/%s.svg"

static var _title: Font = null
static var _text: Font = null
static var _paper: ShaderMaterial = null
static var _lacquer: ShaderMaterial = null


## A frame of lacquer with a double line of bronze and a fret in each corner.
static func board(margin := 20.0) -> FretBox:
	return FretBox.make(LACQUER, BRONZE, margin)


## A flat tile with a line round it.
static func tile(fill: Color, line := Color.TRANSPARENT, margin := 12.0, width := 2) -> StyleBoxFlat:
	var b := StyleBoxFlat.new()
	b.bg_color = fill
	b.border_color = line
	b.set_border_width_all(width)
	b.set_content_margin_all(margin)
	return b


## The font of titles; null while the font files are not imported (the engine font is used then).
static func title_font() -> Font:
	if _title == null and ResourceLoader.exists(TITLE_FONT):
		_title = load(TITLE_FONT)
	return _title


static func text_font(weight := 500) -> Font:
	if _text == null and ResourceLoader.exists(TEXT_FONT):
		var v := FontVariation.new()
		v.base_font = load(TEXT_FONT)
		v.variation_opentype = {TextServerManager.get_primary_interface().name_to_tag("wght"): weight}
		_text = v
	return _text


## The ground of a screen, dark lacquer with a faint grain, as a ColorRect that fills its parent.
static func ground_rect() -> ColorRect:
	if _lacquer == null and ResourceLoader.exists(PAPER_SHADER):
		_lacquer = ShaderMaterial.new()
		_lacquer.shader = load(PAPER_SHADER)
		_lacquer.set_shader_parameter("paper", Color(0.20, 0.225, 0.20))
		_lacquer.set_shader_parameter("shade", Color(0.085, 0.10, 0.09))
		_lacquer.set_shader_parameter("grain", 0.012)
	var bg := paper_rect()
	bg.color = LACQUER_LIGHT
	bg.material = _lacquer
	return bg


## Whether `node` is the ground of a screen or a world (`ground_rect`, `paper_rect`).
static func is_ground(node: Node) -> bool:
	return node is ColorRect and node.material is ShaderMaterial and node.material.shader != null and node.material.shader.resource_path == PAPER_SHADER


## The paper ground of a screen as a material for a ColorRect that fills it.
static func paper_material() -> ShaderMaterial:
	if _paper == null and ResourceLoader.exists(PAPER_SHADER):
		_paper = ShaderMaterial.new()
		_paper.shader = load(PAPER_SHADER)
	return _paper


## A ColorRect that fills its parent with the paper ground, the void round a world.
static func paper_rect() -> ColorRect:
	var bg := ColorRect.new()
	bg.color = PAPER
	bg.material = paper_material()
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return bg


## An icon of the set (ui/icons), drawn in white so it takes any ink through `modulate`; null if it is missing.
static func icon(name: String) -> Texture2D:
	var path := ICONS % name
	return load(path) if ResourceLoader.exists(path) else null


## An icon as a control of `size` pixels in the given ink.
static func icon_rect(name: String, size := 48, ink := TEXT) -> TextureRect:
	var r := TextureRect.new()
	r.texture = icon(name)
	r.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	r.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	r.custom_minimum_size = Vector2(size, size)
	r.modulate = ink
	r.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return r


## A phone or tablet: no window to size, and controls are pressed with a finger.
static func handheld() -> bool:
	return OS.has_feature("mobile")


static func create() -> Theme:
	var t := Theme.new()
	t.default_font_size = TEXT_SIZE
	if text_font() != null:
		t.default_font = text_font()
	var none := StyleBoxEmpty.new()

	t.set_color("font_color", "Label", TEXT)
	t.set_color("default_color", "RichTextLabel", TEXT)
	for kind: String in ["PanelContainer", "Panel", "AcceptDialog", "PopupPanel", "PopupMenu"]:
		t.set_stylebox("panel", kind, board(18.0))
	var window := tile(LACQUER, BRONZE, 18.0, 3)
	window.expand_margin_top = 44.0
	t.set_stylebox("embedded_border", "Window", window)
	t.set_color("title_color", "Window", ACCENT)
	t.set_font_size("title_font_size", "Window", 24)
	t.set_constant("title_height", "Window", 44)

	# a button is a tile of lacquer; pressed or chosen it is bronze through
	for kind: String in ["Button", "OptionButton", "MenuButton"]:
		t.set_stylebox("normal", kind, tile(LACQUER_LIGHT, Color(BRONZE, 0.7)))
		t.set_stylebox("hover", kind, tile(LACQUER_LIGHT.lightened(0.12), ACCENT))
		t.set_stylebox("pressed", kind, tile(BRONZE, ACCENT))
		t.set_stylebox("hover_pressed", kind, tile(BRONZE.lightened(0.12), ACCENT))
		t.set_stylebox("disabled", kind, tile(Color(LACQUER_LIGHT, 0.5), Color(BRONZE, 0.25)))
		t.set_stylebox("focus", kind, none)
		for state: String in ["font_color", "font_hover_color", "font_focus_color", "icon_normal_color", "icon_hover_color"]:
			t.set_color(state, kind, TEXT)
		for state: String in ["font_pressed_color", "font_hover_pressed_color", "icon_pressed_color"]:
			t.set_color(state, kind, LACQUER)
		for state: String in ["font_disabled_color", "icon_disabled_color"]:
			t.set_color(state, kind, Color(DIM, 0.55))
		t.set_font_size("font_size", kind, TEXT_SIZE)
	t.set_constant("modulate_arrow", "OptionButton", 1)

	t.set_color("font_color", "PopupMenu", TEXT)
	t.set_color("font_hover_color", "PopupMenu", LACQUER)
	t.set_color("font_disabled_color", "PopupMenu", Color(DIM, 0.55))
	t.set_color("font_separator_color", "PopupMenu", ACCENT)
	t.set_font_size("font_size", "PopupMenu", TEXT_SIZE)
	t.set_font_size("font_separator_size", "PopupMenu", TEXT_SIZE)
	t.set_constant("v_separation", "PopupMenu", 10)
	t.set_stylebox("hover", "PopupMenu", tile(BRONZE, BRONZE, 4.0, 0))

	for kind: String in ["CheckButton", "CheckBox"]:
		for state: String in ["font_color", "font_hover_color", "font_pressed_color", "font_hover_pressed_color", "font_focus_color"]:
			t.set_color(state, kind, TEXT)
		t.set_font_size("font_size", kind, TEXT_SIZE)
		t.set_stylebox("focus", kind, none)
		t.set_stylebox("normal", kind, tile(LACQUER_LIGHT, Color(BRONZE, 0.4), 10.0))
		t.set_stylebox("pressed", kind, tile(JADE_DEEP, Color(GOOD, 0.6), 10.0))
		t.set_stylebox("hover", kind, tile(LACQUER_LIGHT.lightened(0.12), ACCENT, 10.0))
		t.set_stylebox("hover_pressed", kind, tile(JADE_DEEP.lightened(0.1), ACCENT, 10.0))
		for state: String in ["checkbox_checked_color", "checkbox_unchecked_color", "button_checked_color", "button_unchecked_color"]:
			t.set_color(state, kind, TEXT)
	# the marks of check boxes and switches (ui/icons)
	if icon("check_on") != null:
		for state: String in ["checked", "checked_disabled"]:
			t.set_icon(state, "CheckBox", icon("check_on"))
			t.set_icon(state, "CheckButton", icon("toggle_on"))
		for state: String in ["unchecked", "unchecked_disabled"]:
			t.set_icon(state, "CheckBox", icon("check_off"))
			t.set_icon(state, "CheckButton", icon("toggle_off"))
		t.set_constant("icon_max_width", "CheckBox", 26)
		t.set_constant("icon_max_width", "CheckButton", 48)

	for kind: String in ["LineEdit", "TextEdit"]:
		t.set_stylebox("normal", kind, tile(LACQUER, Color(BRONZE, 0.6), 10.0))
		t.set_stylebox("focus", kind, tile(LACQUER, ACCENT, 10.0))
		t.set_stylebox("read_only", kind, tile(LACQUER, Color(BRONZE, 0.25), 10.0))
		t.set_color("font_color", kind, TEXT)
		t.set_color("font_readonly_color", kind, DIM)
		t.set_color("font_uneditable_color", kind, DIM)
		t.set_color("font_placeholder_color", kind, Color(DIM, 0.7))
		t.set_color("caret_color", kind, ACCENT)
		t.set_color("selection_color", kind, Color(BRONZE, 0.45))
	for part: String in ["up_icon_modulate", "down_icon_modulate", "up_hover_icon_modulate", "down_hover_icon_modulate", "up_pressed_icon_modulate", "down_pressed_icon_modulate"]:
		t.set_color(part, "SpinBox", TEXT)

	for kind: String in ["TabContainer", "TabBar"]:
		t.set_stylebox("tab_selected", kind, tile(BRONZE, ACCENT))
		t.set_stylebox("tab_unselected", kind, tile(LACQUER_LIGHT, Color(BRONZE, 0.5)))
		t.set_stylebox("tab_hovered", kind, tile(LACQUER_LIGHT.lightened(0.12), ACCENT))
		t.set_stylebox("tab_focus", kind, none)
		t.set_color("font_selected_color", kind, LACQUER)
		t.set_color("font_unselected_color", kind, TEXT)
		t.set_color("font_hovered_color", kind, TEXT)
		t.set_font_size("font_size", kind, TEXT_SIZE)
	t.set_stylebox("panel", "TooltipPanel", tile(LACQUER, BRONZE))
	t.set_color("font_color", "TooltipLabel", TEXT)
	t.set_font_size("font_size", "TooltipLabel", SMALL)

	var parting := StyleBoxLine.new()
	parting.color = Color(BRONZE, 0.7)
	parting.thickness = 2
	t.set_stylebox("separator", "HSeparator", parting)
	t.set_constant("separation", "HSeparator", 14)

	t.set_stylebox("slider", "HSlider", tile(Color(TEXT, 0.15), Color.TRANSPARENT, 4.0, 0))
	t.set_stylebox("grabber_area", "HSlider", tile(BRONZE, Color.TRANSPARENT, 4.0, 0))
	t.set_stylebox("grabber_area_highlight", "HSlider", tile(ACCENT, Color.TRANSPARENT, 4.0, 0))
	for bar: String in ["VScrollBar", "HScrollBar"]:
		t.set_stylebox("scroll", bar, tile(Color(TEXT, 0.06), Color.TRANSPARENT, 5.0, 0))
		t.set_stylebox("grabber", bar, tile(Color(BRONZE, 0.7), Color.TRANSPARENT, 5.0, 0))
		t.set_stylebox("grabber_highlight", bar, tile(BRONZE, Color.TRANSPARENT, 5.0, 0))
		t.set_stylebox("grabber_pressed", bar, tile(ACCENT, Color.TRANSPARENT, 5.0, 0))
	return t


## A heading in the brush serif.
static func title(text: String, size := TITLE) -> Label:
	var l := label(text, size, ACCENT)
	if title_font() != null:
		l.add_theme_font_override("font", title_font())
	return l


static func label(text: String, size := TEXT_SIZE, color := TEXT, wrap := false) -> Label:
	var l := Label.new()
	l.text = text
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", color)
	if wrap:
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	return l


## The same line inside a text in BBCode, on a line of its own.
static func parting() -> String:
	return "[hr width=100%% height=2 color=#%s]" % Color(BRONZE, 0.7).to_html()


## A picture mounted on silk as an album leaf, `size` pixels wide; the silk has the colour of the pictures' own paper.
static func leaf(picture: Texture2D, size: float) -> PanelContainer:
	var p := PanelContainer.new()
	p.add_theme_stylebox_override("panel", tile(PAPER, BRONZE, 5.0, 3))
	p.custom_minimum_size = Vector2(size, size)
	p.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	p.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	p.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var r := TextureRect.new()
	r.texture = picture
	r.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	r.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	r.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	r.mouse_filter = Control.MOUSE_FILTER_IGNORE
	p.add_child(r)
	return p


## The first key or button bound to an input action, as text for a hint or a button ("Space", "G"). Keys are
## never written into code or texts: they live in the Input Map (Project Settings) and are read from there.
static func key_text(action: StringName) -> String:
	if not InputMap.has_action(action):
		return "?"
	for e in InputMap.action_get_events(action):
		var text := event_text(e)
		if text != "":
			return text
	return "?"


## A key or mouse button as text; "" for any other event.
static func event_text(e: InputEvent) -> String:
	if e is InputEventKey:
		var key := e as InputEventKey
		var code: Key = key.get_physical_keycode_with_modifiers() if key.physical_keycode != KEY_NONE else key.get_keycode_with_modifiers()
		return OS.get_keycode_string(code)        # the key of the US layout for a physical key: the same on every display server
	if e is InputEventMouseButton:
		return {MOUSE_BUTTON_LEFT: "Left click", MOUSE_BUTTON_RIGHT: "Right click", MOUSE_BUTTON_MIDDLE: "Middle button",
			MOUSE_BUTTON_WHEEL_UP: "Wheel up", MOUSE_BUTTON_WHEEL_DOWN: "Wheel down"}.get(e.button_index, "Mouse %d" % e.button_index)
	return ""
