class_name WorldTheme
extends RefCounted
## The look of the screens in the world of cultivators, tried out in the inner world and on the card of one who grows:
## dark lacquer framed in bronze (`FretBox`), silk for what is written, jade for what is learned and good, the red of a
## seal for what is closed or lost. The battle keeps the ink on paper of `UiTheme`, from which this theme starts.
## Everything is a step larger, so that it can be read in a window too.

const LACQUER := Color(0.105, 0.12, 0.108)
const LACQUER_LIGHT := Color(0.17, 0.19, 0.165)
const BRONZE := Color(0.67, 0.55, 0.33)
const GOLD := Color(0.88, 0.76, 0.48)
const SILK := Color(0.91, 0.87, 0.77)
const PAPER := Color("efe6d2")
const SILK_DIM := Color(0.66, 0.63, 0.54)
const JADE := Color(0.55, 0.78, 0.63)
const JADE_DEEP := Color(0.17, 0.34, 0.27)
const SEAL := Color(0.84, 0.42, 0.33)

const TEXT_SIZE := 22
const SMALL := 18
const TITLE := 36


static func board(margin := 20.0) -> FretBox:
	return FretBox.make(LACQUER, BRONZE, margin)


## A flat tile with a line of bronze.
static func tile(fill: Color, line: Color, margin := 12.0, width := 2) -> StyleBoxFlat:
	var b := StyleBoxFlat.new()
	b.bg_color = fill
	b.border_color = line
	b.set_border_width_all(width)
	b.set_content_margin_all(margin)
	return b


static func create() -> Theme:
	var t := UiTheme.create()
	t.default_font_size = TEXT_SIZE
	t.set_color("font_color", "Label", SILK)
	t.set_color("default_color", "RichTextLabel", SILK)
	for kind: String in ["PanelContainer", "Panel", "AcceptDialog", "PopupPanel", "PopupMenu"]:
		t.set_stylebox("panel", kind, board(18.0))
	var window := tile(LACQUER, BRONZE, 18.0, 3)
	window.expand_margin_top = 44.0
	t.set_stylebox("embedded_border", "Window", window)
	t.set_color("title_color", "Window", GOLD)
	t.set_font_size("title_font_size", "Window", 24)
	t.set_constant("title_height", "Window", 44)
	for kind: String in ["Button", "OptionButton", "MenuButton"]:
		t.set_stylebox("normal", kind, tile(LACQUER_LIGHT, Color(BRONZE, 0.7)))
		t.set_stylebox("hover", kind, tile(LACQUER_LIGHT.lightened(0.12), GOLD))
		t.set_stylebox("pressed", kind, tile(BRONZE, GOLD))
		t.set_stylebox("hover_pressed", kind, tile(BRONZE.lightened(0.12), GOLD))
		t.set_stylebox("disabled", kind, tile(Color(LACQUER_LIGHT, 0.5), Color(BRONZE, 0.25)))
		for state: String in ["font_color", "font_hover_color", "font_focus_color"]:
			t.set_color(state, kind, SILK)
		for state: String in ["font_pressed_color", "font_hover_pressed_color"]:
			t.set_color(state, kind, LACQUER)
		t.set_color("font_disabled_color", kind, Color(SILK_DIM, 0.55))
		t.set_font_size("font_size", kind, TEXT_SIZE)
	for state: String in ["font_color", "font_hover_color"]:
		t.set_color(state, "PopupMenu", SILK if state == "font_color" else LACQUER)
	t.set_color("font_disabled_color", "PopupMenu", Color(SILK_DIM, 0.55))
	t.set_color("font_separator_color", "PopupMenu", GOLD)
	t.set_font_size("font_size", "PopupMenu", TEXT_SIZE)
	t.set_font_size("font_separator_size", "PopupMenu", TEXT_SIZE)
	t.set_constant("v_separation", "PopupMenu", 10)
	t.set_stylebox("hover", "PopupMenu", tile(BRONZE, BRONZE, 4.0, 0))
	t.set_stylebox("panel", "TooltipPanel", tile(LACQUER, BRONZE))
	t.set_color("font_color", "TooltipLabel", SILK)
	t.set_font_size("font_size", "TooltipLabel", SMALL)
	for bar: String in ["VScrollBar", "HScrollBar"]:
		t.set_stylebox("scroll", bar, tile(Color(SILK, 0.06), Color.TRANSPARENT, 5.0, 0))
		t.set_stylebox("grabber", bar, tile(Color(BRONZE, 0.7), Color.TRANSPARENT, 5.0, 0))
		t.set_stylebox("grabber_highlight", bar, tile(BRONZE, Color.TRANSPARENT, 5.0, 0))
		t.set_stylebox("grabber_pressed", bar, tile(GOLD, Color.TRANSPARENT, 5.0, 0))
	return t


## A heading in the brush serif.
static func title(text: String, size := TITLE) -> Label:
	var l := label(text, size, GOLD)
	if UiTheme.title_font() != null:
		l.add_theme_font_override("font", UiTheme.title_font())
	return l


static func label(text: String, size := TEXT_SIZE, color := SILK, wrap := false) -> Label:
	var l := Label.new()
	l.text = text
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", color)
	if wrap:
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	return l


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
	r.mouse_filter = Control.MOUSE_FILTER_IGNORE
	p.add_child(r)
	return p
