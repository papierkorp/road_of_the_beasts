class_name InnerWorld
extends Control
## The tamer's inner world, a second build (docs/inner_world/inner_world.md): land grown by pieces, grounds, arrays
## that lay zones, homes of 8 squares or more with a monster for every 8, landmarks and buildings laid from blueprints
## with wishes of their own (`InnerFengShui`). Everything is laid for free, to try it. The home opens pools, steers
## offers and adds trainings (`Growth`, `_fits_for`). `inner_talk` beside a monster opens its card
## (`GrowthCard`), beside the Heart the list of all. A change that rests a pool is asked about first (`_save`). Reached with `inner_world` (or the pause menu) from the map and from
## a house and left the same way, back to where the tamer was.
## The land the world starts with is the child `Map` of `inner_world.tscn`, laid out in the editor: its `Ground`
## (`inner_tiles.tres`, a tile per ground of `GROUNDS`) says which squares are land, `Start` the tamer's square.
## What the tamer changes is kept in `SAVE` and laid over it. The bar at the bottom chooses what is laid;
## `inner_place` lays it, `inner_remove` takes away what is under the pointer, `inner_rotate` turns a piece of land.
## It has two views, switched with `inner_view`: in the walk view, entered first, the tamer walks as outside
## (`Walker`) and the camera follows; in the build view the land is seen whole, the tools lie at the bottom and the
## walk keys or `camera_drag` move the view. Both zoom with `camera_zoom_in` and `camera_zoom_out`. Nobody else
## comes here.

const SAVE := "user://inner_world_paths.cfg"
## The worlds kept in older forms, the newest first: read while there is no newer one, and never written.
const SAVE_STEPS := "user://inner_world_steps.cfg"
const SAVE_TRAINING := "user://inner_world_training.cfg"
const SAVE_SLOTS := "user://inner_world_slots.cfg"
const SAVE_BEFORE := "user://inner_world.cfg"
## The versions of what is kept that can be read; the last one is written.
const SAVE_VERSIONS: Array[int] = [2, 3, 4, 5, 6]
const PERSON_MODEL := "res://overworld/player/tamer.glb"
## Pixels of a square of the tiles in `inner_tiles.tres` and of the positions in the scene `Map`.
const TILE := 64.0
## One turn of the wheel zooms by so much.
const ZOOM_STEP := 1.15
## The walk view, as a share of its size on entering (`WorldMeasure.ROWS_SEEN` rows, as outside).
const WALK_ZOOM := Vector2(0.5, 2.0)
## The most the build view zooms in, as a share of the walk view's size on entering.
const BUILD_ZOOM_MOST := 1.5
## Pixels of the screen a second the walk keys move the build view.
const PAN_SPEED := 900.0
## Room kept free for the bar at the top and the one at the bottom, in pixels.
const BARS := 230.0
## Squares round the land kept in view, so that a piece can be laid beside it.
const MARGIN := 5
## The grounds, by the column of their tile in `Ground`: four plain ones, then one for each Kin.
const GROUNDS: Array[Dictionary] = [
	{id = "garden", name = "Garden grass", kin = &""},
	{id = "path", name = "Path", kin = &""},
	{id = "paving", name = "Paving", kin = &""},
	{id = "gravel", name = "Gravel", kin = &""},
	{id = "water", name = "Water", kin = &"kin_aquatic"},
	{id = "cliff", name = "Cliff rock", kin = &"kin_winged"},
	{id = "scree", name = "Scree", kin = &"kin_stone"},
	{id = "soil", name = "Flower soil", kin = &"kin_flora"},
	{id = "heath", name = "Heath in bloom", kin = &"kin_swarm"},
	{id = "forest", name = "Forest floor", kin = &"kin_beast"},
	{id = "sand", name = "Warm sand", kin = &"kin_scaled"},
	{id = "moss", name = "Mist moss", kin = &"kin_spirit"},
]
## The pictures of the grounds, laid as on the map: three are those of the map, the others `inner_<id>.png`. A ground, a
## building, a landmark, a decoration or the anchor without its picture shows a `Placeholder`; a picture put into the
## folder takes its place.
const PICTURES := "res://overworld/inner_world/pictures/"
const MEADOW := "res://overworld/map/pictures/"
const MAP_GROUNDS := {"garden": MEADOW + "ground_grass.png", "path": MEADOW + "ground_path.png",
		"water": MEADOW + "ground_water.png"}
## The colours of the grounds without a picture.
const GROUND_COLORS := {"cliff": Color(0.56, 0.62, 0.68), "scree": Color(0.45, 0.43, 0.42), "soil": Color(0.42, 0.29, 0.2),
		"heath": Color(0.55, 0.44, 0.6), "forest": Color(0.38, 0.4, 0.22), "sand": Color(0.78, 0.65, 0.42),
		"moss": Color(0.38, 0.62, 0.55), "paving": Color(0.68, 0.66, 0.6), "gravel": Color(0.55, 0.54, 0.5)}
## How high the placeholder of a landmark, a building, a decoration and an anchor stands, in squares, if it names no `high`.
const HIGH := {"landmark": 1.6, "building": 1.4, "deco": 0.8, "anchor": 0.5}
## On which side of the uneven line between two grounds each lies; no two are equal.
const PRIORITY := {"water": 0, "cliff": 1, "scree": 2, "sand": 3, "gravel": 4, "paving": 5, "path": 6, "forest": 7,
		"moss": 8, "soil": 9, "heath": 10, "garden": 11}
## The column of water in `GROUNDS`: nobody walks on it, nothing stands on it.
const WATER := 4
## The zones an array can lay: the eight Elements and two other kinds; their tint over the land.
const ZONES: Array[Dictionary] = [
	{id = "fire", name = "Fire", element = &"elem_fire", color = Color(0.95, 0.35, 0.15)},
	{id = "water", name = "Water", element = &"elem_water", color = Color(0.2, 0.45, 0.95)},
	{id = "wood", name = "Wood", element = &"elem_wood", color = Color(0.25, 0.75, 0.25)},
	{id = "earth", name = "Earth", element = &"elem_earth", color = Color(0.75, 0.55, 0.25)},
	{id = "metal", name = "Metal", element = &"elem_metal", color = Color(0.85, 0.88, 0.95)},
	{id = "wind", name = "Wind", element = &"elem_wind", color = Color(0.55, 0.9, 0.8)},
	{id = "thunder", name = "Thunder", element = &"elem_thunder", color = Color(0.75, 0.45, 0.95)},
	{id = "shadow", name = "Shadow", element = &"elem_shadow", color = Color(0.15, 0.1, 0.3)},
	{id = "time", name = "Time", element = &"", color = Color(0.95, 0.85, 0.35)},
	{id = "seclusion", name = "Seclusion", element = &"", color = Color(0.95, 0.7, 0.85)},
]
## The sides of an array's rectangle, in squares, drafts.
const ARRAY_MIN := 3
const ARRAY_MAX := 8
## What stops the feet of a thing: its base is this share of the depth of its footprint, at most BASE_MOST squares
## deep, and BASE_INSET narrower on each side; an anchor's base in squares.
const BASE_DEPTH := 0.55
const BASE_MOST := 1.6
const BASE_INSET := 0.15
const ANCHOR_BASE := Vector2(0.4, 0.3)
## The squares wide the picture of an anchor stands, and how much of its zone's colour it takes.
const ANCHOR_WIDE := 0.55
const ANCHOR_TINT := 0.5
## Ids of the home's list from here on send a monster to the pasture, or bring one from there.
const SEND_AWAY := 1000
const FROM_PASTURE := 2000
const FROM_HOME := 3000
const LARGER := 4000
const CATCH_UP := 4001
## The grades of an array, and the one from which its zone allows a second build.
const GRADES := 4
const HIGH_GRADE := 2
## The blueprints offered of a kind of building, and the most kept of it.
const HAND := 3
const HAND_MOST := 6
## How near the tamer has to be to speak to a monster or to the Heart, in squares.
const TALK := 1.3
## The least squares of a home, and the squares each of its monsters needs.
const HOME_SIZE := 8
## The landmark of each Kin, 2 x 2.
const LANDMARKS: Array[Dictionary] = [
	{id = "kin_flora", name = "Ancient Spirit Tree", color = Color(0.3, 0.55, 0.25)},
	{id = "kin_winged", name = "Cliff Aerie", color = Color(0.6, 0.65, 0.75)},
	{id = "kin_stone", name = "Rock Arch", color = Color(0.5, 0.45, 0.4)},
	{id = "kin_aquatic", name = "Spring Basin", color = Color(0.3, 0.5, 0.75)},
	{id = "kin_swarm", name = "Hive Mound", color = Color(0.8, 0.65, 0.3)},
	{id = "kin_beast", name = "Den under Roots", color = Color(0.45, 0.32, 0.2)},
	{id = "kin_spirit", name = "Stone Gate Shrine", color = Color(0.7, 0.75, 0.85)},
	{id = "kin_scaled", name = "Sunning Stones", color = Color(0.8, 0.6, 0.4)},
]
## The buildings, any number of each but the Heart; one without a picture in `PICTURES` is a `Placeholder`. `zone`: the
## one every blueprint of it likes (else each likes one of its own). A Lotus Pool gives
## foreign entries, the Pavilion the tamer a rise; any of them with good feng shui helps the monsters it touches.
const BUILDINGS: Array[Dictionary] = [
	{id = "heart", name = "Heart of the World", size = Vector2i(3, 3), color = Color(0.85, 0.75, 0.45)},
	{id = "pavilion", name = "Meditation Pavilion", size = Vector2i(2, 2), zone = "shadow", color = Color(0.45, 0.35, 0.65)},
	{id = "training_ground", name = "Training Ground", size = Vector2i(3, 2), high = 0.5, color = Color(0.72, 0.6, 0.42)},
	{id = "lotus_pool", name = "Lotus Pool", size = Vector2i(2, 2), high = 0.2, color = Color(0.4, 0.65, 0.8)},
	{id = "cauldron", name = "Alchemy Cauldron", size = Vector2i(2, 2), zone = "fire", color = Color(0.66, 0.36, 0.27)},
	{id = "forge", name = "Forging Furnace", size = Vector2i(2, 2), zone = "metal", color = Color(0.45, 0.48, 0.55)},
	{id = "array_workshop", name = "Array Workshop", size = Vector2i(2, 2), zone = "metal", color = Color(0.4, 0.45, 0.6)},
	{id = "spirit_field", name = "Spirit Field", size = Vector2i(2, 2), high = 0.2, zone = "wood", color = Color(0.4, 0.6, 0.3)},
	{id = "wind_gate", name = "Wind Gate", size = Vector2i(2, 1), zone = "wind", color = Color(0.8, 0.8, 0.75)},
	{id = "pagoda", name = "Incubation Pagoda", size = Vector2i(2, 2), zone = "fire", color = Color(0.8, 0.45, 0.25)},
	{id = "legacy_hall", name = "Hall of the Legacy", size = Vector2i(4, 3), zone = "earth", color = Color(0.35, 0.25, 0.2)},
]
## Decoration, any number of each. `wide` is how many squares wide its picture stands (else as its footprint); `turn`
## is the id it becomes when turned (`inner_rotate`), a turned one is not in the menu. One with `edge` takes no square:
## it stands on the line between two (`_lay_fence`).
const DECO: Array[Dictionary] = [
	{id = "lantern", name = "Stone Lantern", size = Vector2i(1, 1), wide = 0.55, color = Color(0.6, 0.6, 0.55)},
	{id = "dummy", name = "Training Dummy", size = Vector2i(1, 1), wide = 0.56, color = Color(0.55, 0.35, 0.2)},
	{id = "bench", name = "Stone Bench", size = Vector2i(2, 1), wide = 1.5, high = 0.4, color = Color(0.85, 0.8, 0.7), turn = "bench_side"},
	{id = "bench_side", name = "Stone Bench", size = Vector2i(1, 2), wide = 0.75, high = 0.4, color = Color(0.85, 0.8, 0.7),
			turn = "bench", turned = true},
	{id = "incense", name = "Incense Burner", size = Vector2i(1, 1), wide = 0.52, color = Color(0.65, 0.5, 0.2)},
	{id = "table", name = "Stone Table", size = Vector2i(2, 2), high = 0.45, color = Color(0.8, 0.7, 0.55)},
	{id = "rock", name = "Scholar's Rock", size = Vector2i(1, 1), wide = 0.58, color = Color(0.6, 0.65, 0.7)},
	{id = "bamboo", name = "Bamboo Clump", size = Vector2i(1, 1), high = 2.0, wide = 2.06, color = Color(0.3, 0.6, 0.25)},
	{id = "plum_tree", name = "Plum Tree", size = Vector2i(2, 2), high = 1.2, color = Color(0.85, 0.5, 0.6)},
	{id = "bonsai", name = "Potted Pine", size = Vector2i(1, 1), wide = 0.41, color = Color(0.25, 0.5, 0.3)},
	{id = "jar", name = "Flower Jar", size = Vector2i(1, 1), wide = 0.43, color = Color(0.5, 0.6, 0.8)},
	{id = "stele", name = "Stele", size = Vector2i(1, 1), wide = 0.64, color = Color(0.55, 0.55, 0.5)},
	{id = "fence", name = "Bamboo Fence", size = Vector2i(1, 1), color = Color(0.6, 0.65, 0.25), edge = true},
]
## The squares wide a fence's pictures stand: the middles of its two posts are one square apart, so that fences in a
## row and at a corner share a post. The picture of a line down is put together from the parts of `deco_fence.png`.
const FENCE_WIDE := 589.0 / 521.0
## The half depth of a fence's base, in squares.
const FENCE_HALF := 0.08
## The soft shadow under a building or decoration (working values, to look at): its darkest alpha, the height of its
## round part as a share of its width, how far up from the foot its middle lies as a share of that height, and the
## width of its round part as a share of the width of the picture.
const SHADOW_ALPHA := 0.38
const SHADOW_FLAT := 0.40
const SHADOW_LIFT := 0.25
const SHADOW_WIDE := 0.92
## The sun that casts the shadows (working values): the screen direction they fall to (the light comes from the upper
## left, so to the right and a little down), how far they reach beyond their round part as a share of the picture's
## width (long at dawn and dusk, short at noon), and how dark they are (1 by day, less at night). `_set_sun` moves
## every shadow, so that the clock of day and night can drive it.
const SUN_DIR := Vector2(0.94, 0.34)
const SUN_REACH := 0.30
const SUN_DARK := 1.0
## The dark line round every placed building, landmark and decoration, in screen pixels (`thing_outline.gdshader`; a working
## value, to look at).
const OUTLINE_WIDTH := 1.5
## Motion of a thing's picture, by its id: `kind` of an effect of `Effects` and the uniforms of its shader. A thing with
## motion draws its own rim line (the effect does), so it does not use the shared outline material.
const MOTION := {
	"jar": {kind = "wind", strength = 0.03, speed = 1.1, stiff = 0.38},
	"bamboo": {kind = "wind", strength = 0.03, speed = 1.3, stiff = 0.95},
	"plum_tree": {kind = "wind", strength = 0.014, speed = 0.9, stiff = 0.8},
	"bonsai": {kind = "wind", strength = 0.02, speed = 1.0, stiff = 0.8},
	"lantern": {kind = "flicker", amount = 0.9, speed = 5.0},
	"forge": {kind = "flicker", amount = 0.5, speed = 4.0},
	"cauldron": {kind = "flicker", amount = 0.5, speed = 3.5},
}
## The margin a picture with the effect `wind` gets at each side, a share of its width.
const WIND_PAD := 0.08
## A piece of land: cells of CELL x CELL squares, between these many.
const PIECE_CELLS := Vector2i(4, 8)
const CELL := 2

## The scene left for the inner world, entered again when it is left.
static var back := "res://overworld/world/world_demo.tscn"
## Not 0: the world is a random one (`InnerWorldGenerator`) of this seed, to look at; it is not read and not kept.
static var random_seed := 0

## Pixels of a square in the world, so that the walk view shows the figures sharp.
var _t := TILE
## The one picture of the soft shadow under things, made when the first is put.
var _shadow_texture: GradientTexture2D = null
## The sun, see `SUN_DIR`: a unit vector, the reach and the darkness.
var _sun_dir := SUN_DIR.normalized()
var _sun_reach := SUN_REACH
var _sun_dark := SUN_DARK
## The one material of the line round things, made when the first is put.
var _outline_material: ShaderMaterial = null
var _building := false
var _walk_zoom := 1.0
var _glide := Glide.new()
## The build view: its scale, and the point of the world in the middle of the window.
var _build_scale := 1.0
var _build_mid := Vector2.ZERO
var _bottom: HBoxContainer
var _top: HBoxContainer
var _view_button: Button
var _ground_layer: TileMapLayer
var _world: Node2D
var _ground: InnerGround
var _overlay: Node2D
var _stage: Node2D
var _cursor: Node2D
var _player: Node2D
## The pictures a figure behind them shows through, each {sprite, foot}; the outlines, over everything.
var _covers: Array[Dictionary] = []
var _ghosts: Node2D
var _ghost_of := {}
var _ghost_shader: Shader
var _walker: Walker
var _pause: PauseMenu
var _note: Label
var _info: Label
var _tool_label: Label
## The buttons of the bar below by the kind of tool they choose ("": the pointer).
var _tool_buttons := {}
var _offers_box: HBoxContainer
var _species_menu: PopupMenu
var _note_serial := 0
var _rng := RandomNumberGenerator.new()
## What is chosen: {kind: "" (walk) | "land" | "ground" | "array" | "home" | "landmark" | "building" | "deco" | "move", id}.
var _tool := {kind = "", id = ""}
var _painting := false
## What is being moved, a thing of `_buildings` or of `_landmarks` (which has a `kin`), or {}.
var _held := {}
## The one the Heart was asked to show: marked in the build view until a tool is chosen or the view changes.
var _shown := {}
## An array begun: its first corner, or (-1, -1).
var _array_from := Vector2i(-1, -1)
## The three pieces offered, each an Array of cells (Vector2i); the one chosen, and how often it is turned.
var _offers: Array = []
var _offer := -1
var _turns := 0
## Each {id, at: Vector2i (its upper left square), node, wishes (`InnerFengShui`; none for the Heart and decoration)}.
var _buildings: Array[Dictionary] = []
## The fences, each {at, flat, node}: `flat` on the upper line of the square `at`, else on its left line.
var _fences: Array[Dictionary] = []
## Each {zone: id of ZONES, grade, rect: Rect2i, nodes: its four anchors}.
var _arrays: Array[Dictionary] = []
## Each {squares: Array[Vector2i], monsters: Array of {own: one who grows (`Growth`), node, roam: Dictionary (Roamer state) or {}}}.
var _homes: Array[Dictionary] = []
## Each {kin, at: Vector2i (upper left), node}.
var _landmarks: Array[Dictionary] = []
## The home whose monsters are being chosen.
var _choosing := -1
## The monsters without a home, each one who grows; the tamer as one.
var _pasture: Array[Dictionary] = []
var _tamer := Growth.fresh_tamer()
## The blueprints at hand, kind of building → Array of wishes; the one chosen of the kind being laid.
var _hand := {}
var _blueprint := 0
var _card: GrowthCard
var _hint: Label
## The world as it was last kept, to go back to when a change is not wanted.
var _kept := {}


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	theme = UiTheme.create()
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_rng.randomize()
	_t = floorf(get_viewport_rect().size.y / WorldMeasure.ROWS_SEEN)
	var paper := CanvasLayer.new()
	paper.layer = -1
	paper.add_child(UiTheme.paper_rect())
	add_child(paper)
	_world = Node2D.new()
	add_child(_world)
	var map: Node2D = $Map
	_ground_layer = map.get_node("Ground")
	map.reparent(_world, false)
	map.scale = Vector2.ONE * (_t / TILE)
	_ground_layer.visible = false
	_ground = InnerGround.new()
	_ground.setup(GROUNDS.map(func(g: Dictionary) -> Dictionary: return {id = g.id, image = _ground_image(g.id),
			priority = PRIORITY[g.id], water = g.id == "water"}), _t, WorldMap.GROUND_SPAN)
	_world.add_child(_ground)
	_overlay = Node2D.new()
	_overlay.draw.connect(_draw_overlay)
	_world.add_child(_overlay)
	_stage = Node2D.new()
	_stage.y_sort_enabled = true
	_world.add_child(_stage)
	_ghosts = Node2D.new()
	_ghosts.z_index = 4
	_world.add_child(_ghosts)
	_cursor = Node2D.new()
	_cursor.z_index = 5
	_cursor.draw.connect(_draw_cursor)
	_world.add_child(_cursor)
	_player = BodyFigure.of_model(load(PERSON_MODEL), _t * WorldMeasure.PERSON_SIZE, WorldMeasure.VIEW_PITCH, WorldMeasure.VIEW_YAW, true)
	_stage.add_child(_player)
	if random_seed == InnerWorldGenerator.SHOWCASE:
		InnerWorldGenerator.showcase(self)
	elif random_seed != 0:
		InnerWorldGenerator.fill(self, random_seed)
	else:
		_load()
	var start: Node2D = map.get_node_or_null("Start")
	var at := Vector2i((start.position / TILE).floor()) if start != null else Vector2i.ZERO
	_ensure_heart(at)
	_broken(true)
	_ground.refresh(_ground_layer)
	_walker = Walker.new(_player, _fits)
	_walker.pos = Walker.feet_of(_free_square(at))
	_player.position = Glide.on_pixels(_walker.pos * _t * _walk_zoom, get_viewport()) / _walk_zoom
	_pause = PauseMenu.new()
	add_child(_pause)
	_pause.add_entry("Build / walk around", func() -> void: _show_view(not _building))
	_pause.add_entry("Leave the inner world", _leave)
	for i in 3:
		_offers.append(_new_piece())
	_card = GrowthCard.new()
	if random_seed == 0:
		_card.spar = func(team: Array) -> void:
			if _broken().is_empty():
				_keep()
				NxSession.spar(get_tree(), team, _tamer, scene_file_path)
	_card.fits_of = _fits_for
	_card.place_of = _place_of
	_card.at_heart = func() -> Dictionary:
		var bound := _growing().filter(func(g: Dictionary) -> bool: return g.get("heart", false))
		return {} if bound.is_empty() else bound[0]
	var lives := func(g: Dictionary) -> bool: return not _figure_of(g).is_empty()
	_card.visits.assign([{text = "Show", act = _show_who, able = lives}, {text = "Go there", act = _go_to, able = lives}])
	_card.changed.connect(_save)
	add_child(_card)
	_pause.busy = func() -> bool: return _card.visible or _tool.kind != ""
	_kept = _state()
	_build_ui()
	_show_view(false)
	_build_cheats()
	if random_seed == InnerWorldGenerator.SHOWCASE:
		_say("Everything once, without monsters, not kept.")
	elif random_seed != 0:
		_say("A random inner world (%d), not kept." % random_seed)


func _build_ui() -> void:
	var ui := CanvasLayer.new()
	add_child(ui)
	_top = HBoxContainer.new()
	var top := _top
	top.theme = theme
	top.set_anchors_and_offsets_preset(Control.PRESET_TOP_WIDE)
	top.offset_left = 14
	top.offset_right = -14
	top.offset_top = 12
	top.mouse_filter = Control.MOUSE_FILTER_IGNORE
	top.add_theme_constant_override("separation", 12)
	ui.add_child(top)
	var leave := Button.new()
	leave.text = "Leave (%s)" % UiTheme.key_text(&"inner_world")
	leave.custom_minimum_size = Vector2(178, 62)
	leave.pressed.connect(_leave)
	top.add_child(leave)
	var menu := Button.new()
	menu.text = "Menu (%s)" % UiTheme.key_text(&"pause")
	menu.custom_minimum_size = Vector2(178, 62)
	menu.pressed.connect(_pause.open)
	top.add_child(menu)
	_view_button = Button.new()
	_view_button.custom_minimum_size = Vector2(178, 62)
	_view_button.focus_mode = Control.FOCUS_NONE
	_view_button.pressed.connect(func() -> void: _show_view(not _building))
	top.add_child(_view_button)
	for b: Button in top.get_children():
		b.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	_tool_label = _plate(top)
	_tool_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_tool_label.get_parent_control().size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_info = _plate(ui)
	_info.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	var beside := _info.get_parent_control()
	beside.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT)
	beside.offset_left = -660
	beside.offset_right = -14
	beside.offset_top = 124
	beside.offset_bottom = 124
	var bottom := HBoxContainer.new()
	bottom.theme = theme
	bottom.add_theme_constant_override("separation", 10)
	bottom.alignment = BoxContainer.ALIGNMENT_CENTER
	bottom.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
	bottom.offset_top = -78
	bottom.offset_bottom = -14
	bottom.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ui.add_child(bottom)
	_bottom = bottom
	_tool_button(bottom, "Pointer (%s)" % UiTheme.key_text(&"pause"), "", "")
	_tool_button(bottom, "Land", "land", "")
	_tool_menu(bottom, "Grounds", "ground", GROUNDS.map(func(g: Dictionary) -> Array:
		return [g.id, g.name + ("" if g.kin == &"" else "  (%s)" % _kin_name(g.kin))]))
	_tool_menu(bottom, "Arrays", "array", ZONES.map(func(z: Dictionary) -> Array: return [z.id, z.name]))
	_tool_button(bottom, "Home", "home", "")
	_tool_menu(bottom, "Landmarks", "landmark", LANDMARKS.map(func(l: Dictionary) -> Array:
		return [l.id, "%s  (%s)" % [l.name, _kin_name(l.id)]]))
	_tool_menu(bottom, "Buildings", "building", BUILDINGS.map(func(b: Dictionary) -> Array: return [b.id, b.name]))
	_tool_menu(bottom, "Decoration", "deco", DECO.filter(func(b: Dictionary) -> bool: return not b.get("turned", false)).map(
			func(b: Dictionary) -> Array: return [b.id, b.name]))
	_offers_box = HBoxContainer.new()
	_offers_box.theme = theme
	_offers_box.add_theme_constant_override("separation", 12)
	_offers_box.alignment = BoxContainer.ALIGNMENT_CENTER
	_offers_box.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
	_offers_box.offset_top = -220
	_offers_box.offset_bottom = -94
	_offers_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_offers_box.grow_vertical = Control.GROW_DIRECTION_BEGIN
	ui.add_child(_offers_box)
	_note = _plate(ui)
	_note.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	var above := _note.get_parent_control()
	above.set_anchors_and_offsets_preset(Control.PRESET_CENTER_TOP)
	above.grow_horizontal = Control.GROW_DIRECTION_BOTH
	above.offset_top = 124
	above.offset_bottom = 124
	above.visible = false
	_hint = _plate(ui)
	var below := _hint.get_parent_control()
	below.set_anchors_and_offsets_preset(Control.PRESET_CENTER_BOTTOM)
	below.grow_horizontal = Control.GROW_DIRECTION_BOTH
	below.grow_vertical = Control.GROW_DIRECTION_BEGIN
	below.offset_top = -40
	below.offset_bottom = -40
	_species_menu = PopupMenu.new()
	_species_menu.theme = theme
	_species_menu.max_size = Vector2i(1100, 800)
	_species_menu.id_pressed.connect(_species_chosen)
	ui.add_child(_species_menu)


func _tool_button(parent: Control, text: String, kind: String, id: String) -> void:
	var b := Button.new()
	b.text = text
	b.custom_minimum_size = Vector2(178, 62)
	b.focus_mode = Control.FOCUS_NONE
	b.pressed.connect(func() -> void: _choose(kind, id))
	parent.add_child(b)
	_tool_buttons[kind] = b


## A button that opens a list; each entry [id, text] chooses that tool.
func _tool_menu(parent: Control, text: String, kind: String, entries: Array) -> void:
	var b := MenuButton.new()
	b.text = text + " ▾"
	b.flat = false
	b.custom_minimum_size = Vector2(178, 62)
	b.focus_mode = Control.FOCUS_NONE
	var pop := b.get_popup()
	pop.theme = theme
	for i in entries.size():
		pop.add_item(entries[i][1], i)
	pop.id_pressed.connect(func(i: int) -> void: _choose(kind, entries[i][0]))
	parent.add_child(b)
	_tool_buttons[kind] = b


func _choose(kind: String, id: String) -> void:
	_tool = {kind = kind, id = id}
	_held = {}
	_shown = {}
	_blueprint = 0
	if _has_blueprints(kind, id):
		_fill_hand(id)
	_array_from = Vector2i(-1, -1)
	_painting = false
	if kind == "land" and _offer < 0:
		_offer = 0
	_sync_tool()


## The label of the chosen tool and the pieces offered.
func _sync_tool() -> void:
	var keys := "%s %s %s %s" % [UiTheme.key_text(&"world_north"), UiTheme.key_text(&"world_west"),
			UiTheme.key_text(&"world_south"), UiTheme.key_text(&"world_east")]
	var zoom := "%s / %s zoom." % [UiTheme.key_text(&"camera_zoom_in"), UiTheme.key_text(&"camera_zoom_out")]
	var text := "Build: choose below, or %s on a home speaks to its monster, on a building or a landmark moves it. %s or %s moves the view, %s" % [UiTheme.key_text(&"inner_place"), keys, UiTheme.key_text(&"camera_drag"), zoom]
	var place := UiTheme.key_text(&"inner_place")
	match _tool.kind:
		"land":
			text = "Land: choose a piece below; %s lays it touching the land, %s turns it." % [place, UiTheme.key_text(&"inner_rotate")]
		"ground":
			text = "Ground: %s, held, paints %s." % [place, _ground_def(_tool.id).name]
		"array":
			text = "Array of %s: %s on one corner, then on the opposite one (%d to %d squares a side); on an anchor it raises the grade." % [
					_zone_def(_tool.id).name, place, ARRAY_MIN, ARRAY_MAX]
			if _zone_def(_tool.id).element != &"":
				text += " Grade %d focuses matching Element offers." % HIGH_GRADE
		"home":
			text = "Home: %s on 8 or more connected Kin or Element squares. On a home, choose residents, catch up or expand." % place
		"landmark":
			text = "Landmark: %s lays the %s on a home without one. A matching Kin focuses the monster's own offers." % [place, _landmark_def(_tool.id).name]
		"building":
			text = "Building: choose a blueprint below; %s lays the %s and uses it up." % [place, _building_def(_tool.id).name]
			if _tool.id == "heart":
				text = "Building: %s moves the Heart of the World." % place
			elif _tool.id == "training_ground":
				text = "%s lays the Training Ground beside a home. +1 training at Foundation, another at Core with harmony. Matching ground focuses Kin offers." % place
			elif _tool.id == "lotus_pool":
				text = "%s lays the Lotus Pool beside a home in an Element zone. It focuses foreign offers and teaches skills from the pool's zone." % place
		"move":
			text = "Move: %s sets the %s down in its new place; its bonds stay where it still fits." % [place, _thing_def(_held).name]
		"deco":
			var turn := ", %s turns it" % UiTheme.key_text(&"inner_rotate") if _building_def(_tool.id).has("turn") else ""
			text = "Decoration: %s lays the %s%s." % [place, _building_def(_tool.id).name, turn]
			if _building_def(_tool.id).has("edge"):
				text = "Decoration: %s near a line between two squares sets the %s on it." % [place, _building_def(_tool.id).name]
	if _tool.kind == "move":
		text += "  %s or %s leaves it where it is." % [UiTheme.key_text(&"inner_remove"), UiTheme.key_text(&"pause")]
	elif _tool.kind != "":
		text += "  %s takes away; into the empty, or %s: the pointer again." % [UiTheme.key_text(&"inner_remove"), UiTheme.key_text(&"pause")]
	for kind: String in _tool_buttons:
		if kind == _tool.kind:
			_tool_buttons[kind].add_theme_stylebox_override("normal", UiTheme.tile(UiTheme.JADE_DEEP, UiTheme.ACCENT, 12.0, 3))
		else:
			_tool_buttons[kind].remove_theme_stylebox_override("normal")
	_tool_label.text = text if _building else "%s or a click walks, %s" % [keys, zoom]
	for c in _offers_box.get_children():
		c.queue_free()
	_offers_box.visible = _tool.kind == "land" or _has_blueprints(_tool.kind, _tool.id)
	if _has_blueprints(_tool.kind, _tool.id):
		for i in _hand[_tool.id].size():
			_offers_box.add_child(_blueprint_button(i))
		var others := Button.new()
		others.text = "Others\n(test)"
		others.focus_mode = Control.FOCUS_NONE
		others.pressed.connect(func() -> void:
			_hand.erase(_tool.id)
			_choose(_tool.kind, _tool.id))
		_offers_box.add_child(others)
	if _tool.kind == "land":
		for i in _offers.size():
			_offers_box.add_child(_offer_button(i))
	_cursor.queue_redraw()


## A button showing piece `i` of the offer.
func _offer_button(i: int) -> Button:
	var b := Button.new()
	b.custom_minimum_size = Vector2(150, 124)
	b.focus_mode = Control.FOCUS_NONE
	b.toggle_mode = true
	b.button_pressed = i == _offer
	b.pressed.connect(func() -> void:
		_offer = i
		_turns = 0
		_sync_tool())
	var cells: Array = _offers[i]
	b.draw.connect(func() -> void:
		var r := _cells_rect(cells)
		var u := minf(minf(120.0 / r.size.x, 100.0 / r.size.y), 26.0)
		var o := (b.size - Vector2(r.size) * u) / 2.0
		for c: Vector2i in cells:
			var box := Rect2(o + Vector2(c - r.position) * u, Vector2(u, u))
			b.draw_rect(box, Color(0.55, 0.72, 0.40))
			b.draw_rect(box, UiTheme.LACQUER, false, 2.0))
	return b


## A blueprint at hand as a card: its wishes.
func _blueprint_button(i: int) -> Button:
	var b := Button.new()
	b.focus_mode = Control.FOCUS_NONE
	b.custom_minimum_size.x = 330
	b.toggle_mode = true
	b.button_pressed = i == _blueprint
	b.alignment = HORIZONTAL_ALIGNMENT_LEFT
	b.text = "\n".join(_hand[_tool.id][i].map(func(w: Dictionary) -> String: return InnerFengShui.text(self, w)))
	b.pressed.connect(func() -> void:
		_blueprint = i
		_sync_tool())
	return b


## Whether the tool lays a building from a blueprint: every one but the Heart.
func _has_blueprints(kind: String, id: String) -> bool:
	return kind == "building" and id != "heart"


## Draws blueprints of building `id` until HAND are there; in the game they are found, won or bought.
func _fill_hand(id: String) -> void:
	var hand: Array = _hand.get_or_add(id, [])
	while hand.size() < HAND:
		hand.append(InnerFengShui.roll(_building_def(id), _rng))


## A label on a plate of its own; the plate is its parent.
func _plate(parent: Node) -> Label:
	var p := PanelContainer.new()
	p.theme = theme
	p.mouse_filter = Control.MOUSE_FILTER_IGNORE
	p.add_theme_stylebox_override("panel", FretBox.make(Color(UiTheme.LACQUER, 0.92), UiTheme.BRONZE, 14.0, 0))
	parent.add_child(p)
	var l := Label.new()
	p.add_child(l)
	return l


func _leave() -> void:
	if _broken().is_empty():
		_keep()
	random_seed = 0
	get_tree().change_scene_to_file(back)


## Debug aids in the cheat menu: a random world to look at, and one's own again.
func _build_cheats() -> void:
	var cheats := CheatMenu.new()
	add_child(cheats)
	cheats.add_button("Random inner world", _random_world)
	cheats.add_button("Inner world with everything", _random_world.bind(InnerWorldGenerator.SHOWCASE))
	cheats.add_button("My inner world", _random_world.bind(0))
	_pause.add_entry("Random inner world", _random_world)
	_pause.add_entry("Inner world with everything", _random_world.bind(InnerWorldGenerator.SHOWCASE))


## Opens a random world (`seed_value` -1: one drawn), or one's own with 0.
func _random_world(seed_value := -1) -> void:
	random_seed = _rng.randi_range(1, 999999) if seed_value < 0 else seed_value
	get_tree().reload_current_scene()


func _say(text: String) -> void:
	_note.text = text
	_note.get_parent_control().visible = true
	_note_serial += 1
	var serial := _note_serial
	get_tree().create_timer(2.4).timeout.connect(func() -> void:
		if serial == _note_serial:
			_note.get_parent_control().visible = false)


# ---------------------------------------------------------------- views

## Switches between the walk view and the build view, which opens on the whole land.
func _show_view(build: bool) -> void:
	_building = build
	_choose("", "")
	_view_button.text = "%s (%s)" % ["Walk around" if build else "Build", UiTheme.key_text(&"inner_view")]
	_bottom.visible = build
	_top.visible = build
	if build:
		_fit_view()
	else:
		_place_camera()
	_overlay.queue_redraw()


## The land with room round it, in pixels of the world.
func _land_rect() -> Rect2:
	var r := _ground_layer.get_used_rect().grow(MARGIN)
	return Rect2(Vector2(r.position) * _t, Vector2(r.size) * _t)


## The scale at which the whole land lies between the bars.
func _fit_scale() -> float:
	var r := _land_rect()
	var view := get_viewport_rect().size
	return minf(minf(view.x / r.size.x, (view.y - BARS) / r.size.y), BUILD_ZOOM_MOST)


func _fit_view() -> void:
	_build_scale = _fit_scale()
	_build_mid = _land_rect().get_center()
	_place_camera()


## Puts the view where it belongs; while walking, `delta` seconds after the last time, it glides there (0: at once).
func _place_camera(delta := 0.0) -> void:
	var view := get_viewport_rect().size
	if _building:
		var r := _land_rect()
		_build_mid = _build_mid.clamp(r.position, r.end)
		_world.scale = Vector2.ONE * _build_scale
		_world.position = view / 2.0 + Vector2(0, 8) - _build_mid * _build_scale
	else:
		_world.scale = Vector2.ONE * _walk_zoom
		var shown := view / 2.0 - _player.position * _walk_zoom
		if delta > 0.0:
			_world.position = _glide.follow(view / 2.0 - _walker.pos * _t * _walk_zoom, shown, delta, get_viewport())
		else:
			_glide.rest()
			_world.position = Glide.on_pixels(shown, get_viewport())


## Zooms by `factor`: the build view round the pointer, the walk view round the tamer.
func _zoom(factor: float) -> void:
	if not _building:
		_walk_zoom = clampf(_walk_zoom * factor, WALK_ZOOM.x, WALK_ZOOM.y)
		_place_camera()
		return
	var at := _world.get_local_mouse_position()
	var from_middle := at * _build_scale + _world.position - (get_viewport_rect().size / 2.0 + Vector2(0, 8))
	_build_scale = clampf(_build_scale * factor, minf(_fit_scale(), _build_scale), BUILD_ZOOM_MOST)
	_build_mid = at - from_middle / _build_scale
	_place_camera()


# ---------------------------------------------------------------- input

func _process(delta: float) -> void:
	_cursor.queue_redraw()
	_show_ghosts()
	_info.text = _info_at(_hovered()) if _building and not _over_ui() else ""
	_info.get_parent_control().visible = _info.text != ""
	var near := {} if _building or _card.visible else _talk_to()
	_hint.get_parent_control().visible = not near.is_empty()
	if not near.is_empty():
		_hint.text = "%s: %s" % [UiTheme.key_text(&"inner_talk"), "the Heart of the World" if near.has("heart") else "speak to %s" % Growth.name_of(near.own)]
	if _card.visible:
		return
	if _painting:
		_lay_ground(_hovered())
	if _building:
		var pan := Input.get_vector(&"world_west", &"world_east", &"world_north", &"world_south")
		_build_mid += pan * PAN_SPEED * delta / _build_scale
		_place_camera()
	else:
		var dir := _walker.wanted()
		if dir != Vector2.ZERO and _walker.walk(dir, delta):
			_player.position = Glide.on_pixels(_walker.pos * _t * _walk_zoom, get_viewport()) / _walk_zoom
		_place_camera(delta)
	for h in _homes:
		for m: Dictionary in h.monsters:
			if not m.roam.is_empty():
				Roamer.roam(m.roam, delta, _rng, _t, func(p: Vector2, _w: Dictionary) -> bool: return _roomy(h, p))


func _unhandled_input(event: InputEvent) -> void:
	if _card.visible:
		return
	if event.is_action_pressed(&"inner_world"):
		get_viewport().set_input_as_handled()
		_leave()
		return
	elif event.is_action_pressed(&"pause") and _tool.kind != "":
		_drop_tool()
	elif event.is_action_pressed(&"inner_talk") and not _building:
		var near := _talk_to()
		if near.is_empty():
			return
		if near.has("heart"):
			_open_heart()
		else:
			_card.open(near.own)
	elif event.is_action_pressed(&"inner_view"):
		_show_view(not _building)
	elif event.is_action_pressed(&"camera_zoom_in"):
		_zoom(ZOOM_STEP)
	elif event.is_action_pressed(&"camera_zoom_out"):
		_zoom(1.0 / ZOOM_STEP)
	elif _building and event is InputEventMouseMotion and Input.is_action_pressed(&"camera_drag"):
		_build_mid -= (event as InputEventMouseMotion).relative / _build_scale
		_place_camera()
	elif event.is_action_pressed(&"inner_rotate") and _tool.kind == "deco" and _building_def(_tool.id).has("turn"):
		_tool.id = _building_def(_tool.id).turn
		_cursor.queue_redraw()
	elif event.is_action_pressed(&"inner_rotate") and _tool.kind == "land":
		_turns = (_turns + 1) % 4
	elif event.is_action_pressed(&"inner_place") and _tool.kind != "":
		_place(_hovered())
	elif event.is_action_pressed(&"inner_place") and _building:
		_speak_at(_hovered())
	elif event.is_action_released(&"inner_place"):
		_painting = false
	elif event.is_action_pressed(&"inner_remove") and _building:
		if _array_from.x >= 0 or not _held.is_empty() or not _remove(_hovered()):
			_drop_tool()
	else:
		return
	get_viewport().set_input_as_handled()


## Back to the pointer; an array begun is dropped first.
func _drop_tool() -> void:
	if _array_from.x >= 0:
		_array_from = Vector2i(-1, -1)
	elif _tool.kind != "":
		_choose("", "")


## Whether the pointer is over a button or a list, where nothing is laid.
func _over_ui() -> bool:
	return get_viewport().gui_get_hovered_control() != null


## The square under the pointer.
func _hovered() -> Vector2i:
	return Vector2i((_world.get_local_mouse_position() / _t).floor())


func _place(c: Vector2i) -> void:
	match _tool.kind:
		"land":
			_lay_piece(c)
		"ground":
			_painting = true
		"array":
			var old := _anchor_at(c)
			if _array_from.x < 0 and old >= 0:
				_arrays[old].grade = mini(_arrays[old].grade + 1, GRADES)
				_say("%s array of grade %d." % [_zone_def(_arrays[old].zone).name, _arrays[old].grade])
				_save()
			elif _array_from.x < 0 or _array_from == c:
				if _is_land(c):
					_array_from = c
			else:
				_lay_array(_tool.id, _span(_array_from, c), false)
				_array_from = Vector2i(-1, -1)
		"home":
			var at := _home_at(c)
			if at >= 0:
				_open_species(at)
			else:
				_lay_home(c)
		"landmark":
			_lay_landmark(_tool.id, c, false)
		"deco" when _building_def(_tool.id).has("edge"):
			var e := _hovered_edge()
			_lay_fence(e.at, e.flat, false)
		"building", "deco":
			_place_building(_tool.id, _corner(_tool.id, c))
		"move":
			_set_down(_place_for(_held, c))


## Takes away what is under `c`: a building, a landmark, an array by an anchor, a home.
func _remove(c: Vector2i) -> bool:
	var e := _hovered_edge()
	var f := _fence_at(e.at, e.flat)
	if f >= 0 and e.near:
		_fences[f].node.queue_free()
		_fences.remove_at(f)
		_save()
		return true
	var b := _building_at(c)
	if b != {}:
		if b.id == "heart":
			_say("The Heart always stands; choose it below to move it.")
			return true
		b.node.queue_free()
		_buildings.erase(b)
		if not b.wishes.is_empty():               # its blueprint comes back, with the same wishes
			var hand: Array = _hand.get_or_add(b.id, [])
			hand.push_front(b.wishes)
			hand.resize(mini(hand.size(), HAND_MOST))
			_sync_tool()
	elif _landmark_at(c) >= 0:
		var i := _landmark_at(c)
		_landmarks[i].node.queue_free()
		_landmarks.remove_at(i)
	elif _anchor_at(c) >= 0:
		var i := _anchor_at(c)
		for n: Node in _arrays[i].nodes:
			n.queue_free()
		_arrays[i].sky.queue_free()
		_arrays.remove_at(i)
	elif _home_at(c) >= 0:
		var i := _home_at(c)
		var landmark := _landmark_of(i)
		if landmark >= 0:
			_landmarks[landmark].node.queue_free()
			_landmarks.remove_at(landmark)
		while not _homes[i].monsters.is_empty():
			_send_away(_homes[i], 0)
		_homes.remove_at(i)
	else:
		return false
	_overlay.queue_redraw()
	_save()
	return true


# ---------------------------------------------------------------- fences

## The line between two squares nearest to the pointer: {at, flat} as a fence is kept, `near` whether the pointer is
## close to it.
func _hovered_edge() -> Dictionary:
	var p := _world.get_local_mouse_position() / _t
	var c := Vector2i(p.floor())
	var f := p - Vector2(c)
	var sides := [[f.y, c, true], [1.0 - f.y, c + Vector2i.DOWN, true], [f.x, c, false], [1.0 - f.x, c + Vector2i.RIGHT, false]]
	var best: Array = sides[0]
	for side: Array in sides:
		if side[0] < best[0]:
			best = side
	return {at = best[1], flat = best[2], near = best[0] < 0.3}


func _fence_at(at: Vector2i, flat: bool) -> int:
	for i in _fences.size():
		if _fences[i].at == at and _fences[i].flat == flat:
			return i
	return -1


## The base of a fence on that line, in squares.
func _fence_base(at: Vector2i, flat: bool) -> Rect2:
	if flat:
		return Rect2(at.x, at.y - FENCE_HALF, 1.0, 2.0 * FENCE_HALF)
	return Rect2(at.x - FENCE_HALF, at.y, 2.0 * FENCE_HALF, 1.0)


## Whether a fence may stand there: beside land that is no water, not there already, not through a building or the
## tamer.
func _fits_fence(at: Vector2i, flat: bool) -> bool:
	var other := at - (Vector2i.DOWN if flat else Vector2i.RIGHT)
	var on_land := func(c: Vector2i) -> bool: return _is_land(c) and _ground_index(c) != WATER
	if not on_land.call(at) and not on_land.call(other):
		return false
	var building := _building_at(at)
	if building != {} and building == _building_at(other):
		return false
	return _fence_at(at, flat) < 0 and not _tamer_on_base(_fence_base(at, flat))


func _lay_fence(at: Vector2i, flat: bool, quiet: bool) -> void:
	if not _fits_fence(at, flat):
		if not quiet:
			_say("A fence does not fit there.")
		return
	var node: Node2D
	if flat:
		node = _picture_node(Vector2i.ONE, _picture("deco_fence", Vector2(FENCE_WIDE, 0.1), 0.7, _building_def("fence").color), at + Vector2i.UP, FENCE_WIDE)
	else:
		node = _picture_node(Vector2i.ONE, _picture("deco_fence_side", Vector2(0.1, 1.0), 0.7, _building_def("fence").color), at,
				FENCE_WIDE if _has_picture("deco_fence_side") else 0.1)
		node.position.x -= _t / 2.0
		# Sorted by its upper end, so that the post of a line across lies over it at a corner.
		node.position.y -= _t - 1.0
		(node.get_child(0) as Sprite2D).position.y += _t - 1.0
	_fences.append({at = at, flat = flat, node = node})
	_stage.add_child(node)
	if not quiet:
		_save()


func _tamer_on_base(r: Rect2) -> bool:
	return _walker != null and r.intersects(Walker.box(_walker.pos))


## The rectangle of squares from `a` to `b`, both in it.
func _span(a: Vector2i, b: Vector2i) -> Rect2i:
	return Rect2i(a, Vector2i.ONE).merge(Rect2i(b, Vector2i.ONE))


# ---------------------------------------------------------------- land

## A piece of PIECE_CELLS cells grown at random, its cells from (0, 0).
func _new_piece() -> Array:
	var n := _rng.randi_range(PIECE_CELLS.x, PIECE_CELLS.y)
	var cells: Array[Vector2i] = [Vector2i.ZERO]
	while cells.size() < n:
		var from: Vector2i = cells[_rng.randi() % cells.size()]
		var to: Vector2i = from + Walker.DIRS[_rng.randi() % 4]
		if not cells.has(to):
			cells.append(to)
	var r := _cells_rect(cells)
	return cells.map(func(c: Vector2i) -> Vector2i: return c - r.position)


func _cells_rect(cells: Array) -> Rect2i:
	var r := Rect2i(cells[0], Vector2i.ONE)
	for c: Vector2i in cells:
		r = r.merge(Rect2i(c, Vector2i.ONE))
	return r


## The squares the chosen piece, turned, would cover with its middle under square `c`; cells lie on a grid of CELL.
func _piece_squares(c: Vector2i) -> Array[Vector2i]:
	var out: Array[Vector2i] = []
	if _offer < 0:
		return out
	var cells: Array = _offers[_offer]
	var turned: Array = cells.map(func(p: Vector2i) -> Vector2i:
		var q := p
		for t in _turns:
			q = Vector2i(-q.y, q.x)
		return q)
	var r := _cells_rect(turned)
	var at := Vector2i(floori(c.x / float(CELL)), floori(c.y / float(CELL))) - r.position - r.size / 2
	for p: Vector2i in turned:
		var base: Vector2i = (p + at) * CELL
		for dy in CELL:
			for dx in CELL:
				out.append(base + Vector2i(dx, dy))
	return out


## Whether the squares may become land: none is land yet, and one touches the land by an edge.
func _piece_fits(squares: Array[Vector2i]) -> bool:
	var touches := false
	for s in squares:
		if _is_land(s):
			return false
		for d in Walker.DIRS:
			if _is_land(s + d):
				touches = true
	return touches


func _lay_piece(c: Vector2i) -> void:
	var squares := _piece_squares(c)
	if not _piece_fits(squares):
		_say("A piece must touch the land and lie on none of it.")
		return
	for s in squares:
		_ground_layer.set_cell(s, 0, Vector2i(0, 0))
	_ground.refresh(_ground_layer)
	_overlay.queue_redraw()
	_offers[_offer] = _new_piece()
	_turns = 0
	_sync_tool()
	_save()


func _is_land(c: Vector2i) -> bool:
	return _ground_layer.get_cell_source_id(c) != -1


## The index of the ground on `c` in GROUNDS, -1 where there is no land.
func _ground_index(c: Vector2i) -> int:
	return _ground_layer.get_cell_atlas_coords(c).x if _is_land(c) else -1


## The Kin whose ground lies on `c`, or empty.
func _kin_on(c: Vector2i) -> StringName:
	var g := _ground_index(c)
	return GROUNDS[g].kin if g >= 0 else &""


## Lays the chosen ground on `c`: not under a home, nor water under what stands or the tamer.
func _lay_ground(c: Vector2i) -> void:
	var g := _ground_def(_tool.id)
	if g == {} or not _is_land(c) or _ground_index(c) == GROUNDS.find(g) or _home_at(c) >= 0:
		return
	if GROUNDS.find(g) == WATER and (_blocked(c) or _tamer_on(Rect2i(c, Vector2i.ONE))):
		return
	_ground_layer.set_cell(c, 0, Vector2i(GROUNDS.find(g), 0))
	_ground.set_ground(c, GROUNDS.find(g))
	_save()


# ---------------------------------------------------------------- arrays and zones

## The frame of a zone over `r` in pixels: it runs through the bases of its four anchors, so that it starts at them.
func _zone_box(r: Rect2i) -> Rect2:
	var from := Vector2(r.position.x + 0.5, r.position.y + 0.9 - ANCHOR_BASE.y / 2.0) * _t
	var to := Vector2(r.end.x - 0.5, r.end.y - 1.0 + 0.9 - ANCHOR_BASE.y / 2.0) * _t
	return Rect2(from, to - from)


## Lays an array of `zone` over `r`, its anchors on the four corners.
func _lay_array(zone: String, r: Rect2i, quiet: bool, grade := 1) -> void:
	var why := _array_fault(r)
	if why != "":
		if not quiet:
			_say(why)
		return
	var a := {zone = zone, grade = grade, rect = r, nodes = [], sky = InnerSky.make(zone, _zone_def(zone).color, _zone_box(r), _t)}
	_stage.add_child(a.sky)
	for c in _corners(r):
		var n := _picture_node(Vector2i.ONE, _picture("array_anchor", Vector2(ANCHOR_WIDE, ANCHOR_WIDE), HIGH.anchor, Color(0.7, 0.7, 0.68)), c, ANCHOR_WIDE)
		n.modulate = Color.WHITE.lerp(_zone_def(zone).color, ANCHOR_TINT)
		a.nodes.append(n)
		_stage.add_child(n)
	_arrays.append(a)
	_overlay.queue_redraw()
	if not quiet:
		_save()


## Why an array cannot lie over `r`, or "".
func _array_fault(r: Rect2i) -> String:
	if mini(r.size.x, r.size.y) < ARRAY_MIN or maxi(r.size.x, r.size.y) > ARRAY_MAX:
		return "An array spans %d to %d squares a side." % [ARRAY_MIN, ARRAY_MAX]
	for a in _arrays:
		if (a.rect as Rect2i).intersects(r):
			return "The zones of two arrays never overlap."
	for c in _corners(r):
		if not _is_land(c) or _blocked(c) or _home_at(c) >= 0 or _ground_index(c) == WATER or _tamer_on(Rect2i(c, Vector2i.ONE)):
			return "An anchor needs a free square of land, outside a home and the water."
	return ""


func _corners(r: Rect2i) -> Array[Vector2i]:
	return [r.position, Vector2i(r.end.x - 1, r.position.y), r.end - Vector2i.ONE, Vector2i(r.position.x, r.end.y - 1)]


## The id of the zone over `c`, or "".
func _zone_at(c: Vector2i) -> String:
	for a in _arrays:
		if (a.rect as Rect2i).has_point(c) and _is_land(c):
			return a.zone
	return ""


## The grade of the array over `c`, 0 where there is none.
func _grade_at(c: Vector2i) -> int:
	for a in _arrays:
		if (a.rect as Rect2i).has_point(c):
			return a.grade
	return 0


func _anchor_at(c: Vector2i) -> int:
	for i in _arrays.size():
		if _corners(_arrays[i].rect).has(c):
			return i
	return -1


# ---------------------------------------------------------------- homes

## The squares of the home that would be marked from `c`: all connected free squares of the ground of one Kin and
## the zone of one Element, if they are HOME_SIZE or more; else of the ground alone; else of the zone alone. Empty
## where none fits.
func _home_from(c: Vector2i) -> Array[Vector2i]:
	var none: Array[Vector2i] = []
	if not _is_land(c) or _blocked(c) or _home_at(c) >= 0:
		return none
	var kin := _kin_on(c)
	var zone := _zone_at(c)
	var element: StringName = _zone_def(zone).element if zone != "" else &""
	var tries: Array[Callable] = []
	if kin != &"" and element != &"":
		tries.append(func(s: Vector2i) -> bool: return _kin_on(s) == kin and _zone_at(s) == zone)
	if kin != &"":
		tries.append(func(s: Vector2i) -> bool: return _kin_on(s) == kin)
	if element != &"":
		tries.append(func(s: Vector2i) -> bool: return _zone_at(s) == zone)
	for ok in tries:
		var found := _gather([c], ok)
		if found.size() >= HOME_SIZE:
			return found
	return none


## The squares `from` and every free square from them outward, each touching one before it by an edge and passing `ok`.
func _gather(from: Array[Vector2i], ok: Callable) -> Array[Vector2i]:
	var out: Array[Vector2i] = from.duplicate()
	var seen := {}
	for s in from:
		seen[s] = true
	var head := 0
	while head < out.size():
		var s := out[head]
		head += 1
		for d in Walker.DIRS:
			var n := s + d
			if not seen.has(n) and _is_land(n) and not _blocked(n) and _home_at(n) < 0 and ok.call(n):
				seen[n] = true
				out.append(n)
	return out


func _lay_home(c: Vector2i, quiet := false) -> void:
	var squares := _home_from(c)
	if squares.is_empty():
		_say("A home needs 8 or more connected free squares of a Kin's ground or of an Element's zone.")
		return
	_homes.append({squares = squares, monsters = []})
	_overlay.queue_redraw()
	if not quiet:
		_save()
		_open_species(_homes.size() - 1)


## The squares home `h` would have if it took all free ones that join it and are as it is: of its Kin's ground, in its
## Element's zone.
func _larger(h: Dictionary) -> Array[Vector2i]:
	var kin := _home_kin(h)
	var zone := _home_zone(h)
	var squares: Array[Vector2i] = []
	squares.assign(h.squares)
	if kin == &"" and zone == "":
		return squares
	return _gather(squares, func(s: Vector2i) -> bool: return (kin == &"" or _kin_on(s) == kin) and (zone == "" or _zone_at(s) == zone))


func _home_at(c: Vector2i) -> int:
	for i in _homes.size():
		if (_homes[i].squares as Array).has(c):
			return i
	return -1


## The Kin of a home's ground, if all its squares lie on it; else empty.
func _home_kin(h: Dictionary) -> StringName:
	var kin := _kin_on(h.squares[0])
	for s: Vector2i in h.squares:
		if _kin_on(s) != kin:
			return &""
	return kin


## The Element zone of a home, if all its squares lie in it; else "".
func _home_zone(h: Dictionary) -> String:
	var zone := _zone_at(h.squares[0])
	for s: Vector2i in h.squares:
		if _zone_at(s) != zone:
			return ""
	return zone if zone != "" and _zone_def(zone).element != &"" else ""


## The landmark standing on home `i`, or -1.
func _landmark_of(i: int) -> int:
	for n in _landmarks.size():
		if _landmark_home(Rect2i(_landmarks[n].at, Vector2i(2, 2))) == i:
			return n
	return -1


## How many monsters home `h` holds: one for every HOME_SIZE squares.
func _room_of(h: Dictionary) -> int:
	return (h.squares as Array).size() / HOME_SIZE


## Who lives in another home than `i`: [home, which of its monsters] each.
func _elsewhere(i: int) -> Array:
	var out := []
	for n in _homes.size():
		if n != i:
			for k in _homes[n].monsters.size():
				out.append([n, k])
	return out


## Test hatch from a pair sharing a home. A neighbouring Pagoda reads its own decorations.
const HATCH := 5000
const HATCH_DECO := ["rock", "dummy", "incense", "stele"]


func _hatch_options(h: Dictionary) -> Dictionary:
	var out := {}
	if h.monsters.size() < 2:
		return out
	var has_aptitude: bool = h.monsters[0].own.species not in NxContent.TEST_SET or h.monsters[1].own.species not in NxContent.TEST_SET
	for b in _buildings:
		if b.id != "pagoda":
			continue
		var r := Rect2i(b.at, _building_def(b.id).size)
		if not _touches(r, h):
			continue
		out[-1] = 0
		if not has_aptitude:
			continue
		for c in InnerFengShui.ring(r):
			var deco := _building_at(c)
			var focus := HATCH_DECO.find(deco.get("id", ""))
			if focus >= 0:
				out[focus] = maxi(out.get(focus, 0), 75 if _harmonic(b) else 50)
	return out


func _hatch(h: Dictionary, focus: int) -> void:
	var options := _hatch_options(h)
	if not options.has(focus):
		return
	var parent: Dictionary = h.monsters[_rng.randi_range(0, 1)].own
	_pasture.append(Growth.fresh(parent.species, _rng, 0, focus, options[focus]))


## A fitting home brings its residents to the last step before their next breakthrough. The breakthrough and
## all the choices earned along the way are still the player's to make.
func _catch_up_rank(g: Dictionary) -> int:
	if Growth.drawn(g):
		return maxi(0, (Growth.stage_of(_tamer) - 1) * 3 - 1)
	return maxi(0, (Growth.stage_of(_tamer) - 1) * NxContent.STEPS - 2)


func _catch_up_text(learners: Array[Dictionary]) -> String:
	var targets: Array[String] = []
	for g in learners:
		var title := Growth.rank_of(g.merged({rank = _catch_up_rank(g)}, true))
		if not targets.has(title):
			targets.append(title)
	return "Catch up to " + " / ".join(targets)


func _learners(h: Dictionary) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	var kin := _home_kin(h)
	var zone := _home_zone(h)
	for m: Dictionary in h.monsters:
		var sp := NxContent.species(m.own.species)
		if m.own.rank < _catch_up_rank(m.own) and (sp.kin == kin or zone != "" and sp.element == _zone_def(zone).element):
			out.append(m.own)
	return out


## Opens the list of home `i`: to make it larger; who lives there, to be sent to the pasture; who comes from there or
## from another home; and a new monster of every species, those it fits first.
func _open_species(i: int) -> void:
	_choosing = i
	var h := _homes[i]
	var kin := _home_kin(h)
	var zone := _home_zone(h)
	var element: StringName = _zone_def(zone).element if zone != "" else &""
	var rows: Array = []
	for id in NxContent.species_ids():
		var sp := NxContent.species(id)
		rows.append([int(sp.kin == kin) + int(element != &"" and sp.element == element), sp.display_name, sp])
	rows.sort_custom(func(a: Array, b: Array) -> bool: return a[0] > b[0] or (a[0] == b[0] and a[1] < b[1]))
	_species_menu.clear()
	var room := _room_of(h)
	_species_menu.add_separator("%d squares, %d of %d monsters" % [h.squares.size(), h.monsters.size(), room])
	var more := _larger(h).size()
	if more > h.squares.size():
		_species_menu.add_item("Make it larger: %d squares" % more, LARGER)
	var learners := _learners(h)
	if not learners.is_empty():
		_species_menu.add_item("%s · %d eligible" % [_catch_up_text(learners), learners.size()], CATCH_UP)
	for k in h.monsters.size():
		_species_menu.add_item("To the pasture: %s" % Growth.name_of(h.monsters[k].own), SEND_AWAY + k)
	var hatch := _hatch_options(h)
	for focus: int in hatch:
		var label := "natural odds" if focus < 0 else "%s %d%% (only if born with aptitude)" % [Training.NAMES[focus], hatch[focus]]
		_species_menu.add_item("Hatch to pasture (test) · " + label, HATCH + focus + 1)
	_species_menu.add_separator("From the pasture")
	# a home for one swaps its monster; a full larger one first sends one away
	var full: bool = room > 1 and h.monsters.size() >= room
	for k in _pasture.size():
		var g := _pasture[k]
		var gift: String = NxContent.TALENT_NAMES[g.talent - 1] if Growth.drawn(g) else Training.NAMES[g.get("profile", 0)]
		_species_menu.add_item("%s  (%s, %s, %d choices left)" % [Growth.name_of(g), gift, Growth.rank_of(g), maxi(0, Growth.left(g))], FROM_PASTURE + k)
		_species_menu.set_item_disabled(_species_menu.item_count - 1, full)
	var others := _elsewhere(i)
	if not others.is_empty():
		_species_menu.add_separator("From another home" + ("" if room > 1 or h.monsters.is_empty() else ": the two change places"))
	for k in others.size():
		var g: Dictionary = _homes[others[k][0]].monsters[others[k][1]].own
		_species_menu.add_item("%s  (%s)" % [Growth.name_of(g), _place_of(g).trim_prefix("Home: ")], FROM_HOME + k)
		_species_menu.set_item_disabled(_species_menu.item_count - 1, full)
	_species_menu.add_separator("A new monster (test)")
	for n in rows.size():
		var sp: NxMonster = rows[n][2]
		var marks := ("Kin ✓  " if sp.kin == kin else "") + ("Element ✓" if element != &"" and sp.element == element else "")
		_species_menu.add_item("%s  (%s, %s)  %s" % [sp.display_name, _kin_name(sp.kin), _kin_name(sp.element) if sp.element != &"" else "no Element", marks], n)
		var at := _species_menu.item_count - 1
		_species_menu.set_item_metadata(at, sp.id)
		_species_menu.set_item_disabled(at, full)
	_species_menu.position = Vector2i(get_viewport().get_mouse_position()) + Vector2i(12, 12)
	_species_menu.reset_size()
	_species_menu.popup()


func _species_chosen(id: int) -> void:
	if _choosing < 0 or _choosing >= _homes.size():
		return
	var h := _homes[_choosing]
	if id >= HATCH:
		_hatch(h, id - HATCH - 1)
	elif id == CATCH_UP:
		for g in _learners(h):
			g.rank = _catch_up_rank(g)
	elif id == LARGER:
		h.squares = _larger(h)
		_overlay.queue_redraw()
	elif id >= FROM_HOME:
		var from: Array = _elsewhere(_choosing)[id - FROM_HOME]
		_move_home(_homes[from[0]], from[1], h)
	elif id >= SEND_AWAY and id < FROM_PASTURE:
		_send_away(h, id - SEND_AWAY)
	else:
		var who: Dictionary
		if id >= FROM_PASTURE:
			who = _pasture.pop_at(id - FROM_PASTURE)
		else:
			who = Growth.fresh(_species_menu.get_item_metadata(_species_menu.get_item_index(id)), _rng)
		if _room_of(h) == 1 and not h.monsters.is_empty():
			_send_away(h, 0)
		_add_monster(h, who)
	_save()


## Monster `k` of home `from` moves into home `to`; where there is room for one alone, the two change places.
func _move_home(from: Dictionary, k: int, to: Dictionary) -> void:
	var who: Dictionary = from.monsters[k].own
	_free_monster(from.monsters[k])
	from.monsters.remove_at(k)
	if _room_of(to) == 1 and not to.monsters.is_empty():
		var other: Dictionary = to.monsters[0].own
		_free_monster(to.monsters[0])
		to.monsters.clear()
		_add_monster(from, other)
	_add_monster(to, who)


## Monster `k` of home `h` goes to the pasture.
func _send_away(h: Dictionary, k: int) -> void:
	_free_monster(h.monsters[k])
	_pasture.append(h.monsters[k].own)
	h.monsters.remove_at(k)


## Takes the figure of a monster off the land, with the outline that shows it behind things.
func _free_monster(m: Dictionary) -> void:
	if _ghost_of.has(m.node):
		_ghost_of[m.node].queue_free()
		_ghost_of.erase(m.node)
	m.node.queue_free()


## Lets the monster `who` (`Growth`) live in home `h`, on one of its free squares.
func _add_monster(h: Dictionary, who: Dictionary) -> void:
	if h.monsters.size() >= _room_of(h):
		return
	var species: StringName = who.species
	var f: Node2D
	var size: float = WorldMeasure.SIZES[WorldMeasure.SPECIES_SIZE.get(species, "medium")]
	if BodyFigure.has_model(species):
		f = BodyFigure.create(NxContent.look(species), _t * WorldMeasure.MONSTER_SIZE * size, WorldMeasure.VIEW_PITCH, WorldMeasure.VIEW_YAW, true)
	elif ResourceLoader.exists(SheetFigure.PAPERS % String(species)):
		f = SheetFigure.of_picture(load(SheetFigure.PAPERS % String(species)), true, _t * 1.15)
	else:
		f = _picture_node(Vector2i.ONE, Placeholder.thing(Vector2(0.6, 0.4), 0.8, Color(0.9, 0.85, 0.7)), Vector2i.ZERO, 0.6)
		Placeholder.name_it(f, f.get_child(0), NxContent.species(species).display_name, _t)
		for part: Node in f.get_children():            # a figure stands on its middle, a block on its corner
			part.position.x -= _t / 2.0
	_stage.add_child(f)
	var free := _home_free(h)
	# spread over the home, each in its own part
	var spot: int = (2 * h.monsters.size() + 1) * free.size() / (2 * _room_of(h))
	var square: Vector2i = free[spot] if not free.is_empty() else h.squares[0]
	f.position = Walker.feet_of(square) * _t
	if f.has_method("face"):
		f.face(Vector2(0, 1), true)
	var m := {own = who, node = f, roam = {}}
	if f is BodyFigure:
		m.roam = Roamer.fresh(_rng)
		m.roam.node = f
	h.monsters.append(m)


## The squares of a home not under a landmark.
func _home_free(h: Dictionary) -> Array[Vector2i]:
	var out: Array[Vector2i] = []
	for s: Vector2i in h.squares:
		if _landmark_at(s) < 0:
			out.append(s)
	return out


## Whether a monster of home `h` may stand at the point `p` (pixels): on a free square of its home.
func _roomy(h: Dictionary, p: Vector2) -> bool:
	var c := Vector2i((p / _t).floor())
	return (h.squares as Array).has(c) and _landmark_at(c) < 0


# ---------------------------------------------------------------- growing

## What opens the branches of `g` now: branch → the keys of `Growth.HELP` and `Growth.TWO_BUILDS` that are met; `special`: the
## Element of the zone its Lotus Pool stands in; `harmony`: the slot of very good feng shui, for enough buildings with good
## feng shui that touch its home. The tamer has a rise by a Pavilion that stands, and another if it has good feng shui.
func _fits_for(g: Dictionary) -> Dictionary:
	if Growth.is_tamer(g):
		return {harmony = _helped_by("pavilion", {}).size()}
	if g.get("heart", false):
		return Growth.all_helps()
	var i := _home_of(g)
	if i < 0:
		return {own = [], kin = [], element = [], stats = [], special = [], harmony = 0, training_extra = 0, focus = []}
	var h := _homes[i]
	var pool := _pool_of(g, h)
	var sp := NxContent.species(g.species)
	var out := {own = ["home"], kin = [], element = [], stats = ["home"], training_extra = _helped_by("training_ground", h).size(), focus = [],
			special = [], harmony = int(_good_beside(h).size() >= Growth.HARMONY_NEEDS)}
	if pool != {}:
		out.special.append(_pool_element(pool))
	if _home_kin(h) == sp.kin:
		out.kin.append("ground")
		if out.training_extra > 0:
			out.focus.append("kin")
	var l := _landmark_of(i)
	if l >= 0 and StringName(_landmarks[l].kin) == sp.kin:
		out.kin.append("landmark")
		out.focus.append("own")
	var zone := _home_zone(h)
	if zone != "" and _zone_def(zone).element == sp.element:
		out.element.append("zone")
		if h.squares.all(func(c: Vector2i) -> bool: return _grade_at(c) >= HIGH_GRADE):
			out.element.append("grade")
			out.focus.append("element")
	if not out.special.is_empty():
		out.focus.append("special")
	return out


## The active build gets first choice, then the other build. A pool in a different zone may teach
## a fresh entry, but resting entries never claim it.
func _lotus_elements(g: Dictionary) -> Array:
	return g.bonds.get("special", []) + g.get("other", {}).get("bonds", {}).get("special", [])


func _pool_element(b: Dictionary) -> StringName:
	var zone := _zone_at(b.at)
	return _zone_def(zone).element if zone != "" else &""


## A Lotus Pool serves one monster. Within the right zone prefer the one it has, then good feng shui.
func _pool_of(g: Dictionary, h: Dictionary) -> Dictionary:
	var taken := _growing().filter(func(o: Dictionary) -> bool: return not is_same(o, g) and o.has("pool")).map(
			func(o: Dictionary) -> Vector2i: return o.pool)
	var free := _buildings.filter(func(b: Dictionary) -> bool:
		return b.id == "lotus_pool" and not taken.has(b.at) and _touches(Rect2i(b.at, _building_def(b.id).size), h))
	var elements := _lotus_elements(g)
	var best := {}
	var best_score := -1
	for b: Dictionary in free:
		var element := _pool_element(b)
		if element == &"":
			continue
		var preference := elements.find(element)
		var score := 4 * (elements.size() - preference) if preference >= 0 else 0
		score += 2 * int(b.at == g.get("pool")) + int(_harmonic(b))
		if score > best_score:
			best = b
			best_score = score
	return best


## Every monster that has learned a foreign entry by a pool holds it; one without lets it go.
func _claim_pools() -> void:
	# Release first so a returning resident can reclaim a pool vacated in the same move.
	var residents: Array[Dictionary] = []
	for g: Dictionary in _growing():
		if Growth.is_tamer(g):
			continue
		var i := _home_of(g)
		var elements := _lotus_elements(g)
		if i < 0 or g.get("heart", false) or elements.is_empty():
			g.erase("pool")
			continue
		residents.append(g)
		if g.has("pool"):
			var b := _building_at(g.pool)
			if b.get("id") != "lotus_pool" or not _touches(Rect2i(b.at, _building_def(b.id).size), _homes[i]) or not elements.has(_pool_element(b)):
				g.erase("pool")
	for g in residents:
		var pool := _pool_of(g, _homes[_home_of(g)])
		if pool != {} and _lotus_elements(g).has(_pool_element(pool)):
			g.pool = pool.at


func _harmonic(b: Dictionary) -> bool:
	return InnerFengShui.is_good(self, b.wishes, Rect2i(b.at, _building_def(b.id).size))


## The buildings with good feng shui that touch home `h`.
func _good_beside(h: Dictionary) -> Array:
	return _buildings.filter(func(b: Dictionary) -> bool:
		return _touches(Rect2i(b.at, _building_def(b.id).size), h) and _harmonic(b))


## The helps of the buildings `id` that touch home `h` (any that stands with {}): "touch", and "harmony" if one of them
## has good feng shui.
func _helped_by(id: String, h: Dictionary) -> Array:
	var out := []
	for b in _buildings:
		var r := Rect2i(b.at, _building_def(b.id).size)
		if b.id != id or (not h.is_empty() and not _touches(r, h)):
			continue
		if not out.has("touch"):
			out.append("touch")
		if not out.has("harmony") and _harmonic(b):
			out.append("harmony")
	return out


func _touches(r: Rect2i, h: Dictionary) -> bool:
	return InnerFengShui.ring(r).any(func(c: Vector2i) -> bool: return h.squares.has(c))


func _home_of(g: Dictionary) -> int:
	for i in _homes.size():
		for m: Dictionary in _homes[i].monsters:
			if is_same(m.own, g):
				return i
	return -1


## The one with a home as it stands there ({own, node, roam}), or {}.
func _figure_of(g: Dictionary) -> Dictionary:
	var i := _home_of(g)
	return {} if i < 0 else _homes[i].monsters.filter(func(m: Dictionary) -> bool: return is_same(m.own, g))[0]


## Shows in the build view where `g` lives.
func _show_who(g: Dictionary) -> void:
	_show_view(true)
	_shown = _figure_of(g)
	_build_mid = _shown.node.position
	_build_scale = maxf(_fit_scale(), BUILD_ZOOM_MOST * 0.5)
	_place_camera()
	_say("%s lives here." % Growth.name_of(g))


## Puts the tamer beside `g`.
func _go_to(g: Dictionary) -> void:
	var at := Vector2i((_figure_of(g).node.position / _t).floor())
	_walker.pos = Walker.feet_of(_free_square(at + Vector2i.DOWN))
	_player.position = Glide.on_pixels(_walker.pos * _t * _walk_zoom, get_viewport()) / _walk_zoom
	_show_view(false)


func _place_of(g: Dictionary) -> String:
	if Growth.is_tamer(g):
		return "The tamer of this world"
	if g.get("heart", false):
		return "Bound to the Heart of the World"
	var i := _home_of(g)
	if i < 0:
		return "On the pasture, without a home"
	var kin := _home_kin(_homes[i])
	var zone := _home_zone(_homes[i])
	return "Home: %s, %s, %d squares" % ["%s ground" % _kin_name(kin) if kin != &"" else "no Kin's ground",
			"%s zone" % _zone_def(zone).name if zone != "" else "no Element's zone", _homes[i].squares.size()]


## Everyone who grows: the tamer, the monsters with a home, those on the pasture.
func _growing() -> Array:
	var out: Array = [_tamer]
	for h in _homes:
		for m: Dictionary in h.monsters:
			out.append(m.own)
	return out + _pasture


## Whom the tamer can speak to where it stands: {own} the nearest monster, {heart}, or {}.
func _talk_to() -> Dictionary:
	var best := {}
	var near := TALK
	for h in _homes:
		for m: Dictionary in h.monsters:
			var d: float = (m.node.position / _t).distance_to(_walker.pos)
			if d < near:
				near = d
				best = {own = m.own}
	var heart := _standing("heart")
	if best.is_empty() and heart != {} and Rect2(heart.at, _building_def("heart").size).grow(TALK / 2.0).has_point(_walker.pos):
		return {heart = true}
	return best


func _open_heart() -> void:
	_card.open_list("The Heart of the World", _growing())


## In the build view, without a tool: a click on a home opens the card of its monster, on the Heart the list of all, on
## another building, a decoration or a landmark takes it up to move it.
func _speak_at(c: Vector2i) -> void:
	var i := _home_at(c)
	var thing := _building_at(c)
	if thing == {} and _landmark_at(c) >= 0:
		thing = _landmarks[_landmark_at(c)]
	if thing.get("id", "") == "heart":
		_open_heart()
	elif thing != {}:
		_take_up(thing)
	elif i >= 0 and _homes[i].monsters.size() == 1:
		_card.open(_homes[i].monsters[0].own)
	elif i >= 0 and _homes[i].monsters.size() > 1:
		_card.open_list("A home", _homes[i].monsters.map(func(m: Dictionary) -> Dictionary: return m.own))


## Preview changes before applying any of them, including the inactive build. A confirmed move or a load
## may apply everything at once. The Pavilion can take back rises already spent.
func _broken(confirmed := false) -> Array:
	_claim_pools()
	var out := []
	var all := _growing()
	var homes := []
	for g: Dictionary in all:
		var fits := _fits_for(g)
		homes.append(fits)
		if confirmed:
			continue
		if Growth.is_tamer(g):
			var lost := -Growth.left(g, fits)
			if lost > 0:
				out.append([g, Growth.TAMER_BRANCH, lost])
		else:
			for branch in Growth.broken(g, fits):
				out.append([g, branch])
	if out.is_empty():
		for i in all.size():
			Growth.at_home(all[i], homes[i])
	return out


## Resting entries return when the home fits again. Undo restores the whole previous layout.
func _ask(broken: Array) -> void:
	_painting = false
	var text := "This change affects your training. Resting choices return when the home fits again.\n"
	for x: Array in broken:
		if Growth.is_tamer(x[0]):
			text += "\nTamer loses %d spent Pavilion rise(s)." % x[2]
		else:
			text += "\n%s · %s rests" % [Growth.name_of(x[0]), Growth.branch_name(x[0], x[1])]
	var ask := ConfirmationDialog.new()
	ask.theme = theme
	ask.title = "Change the home?"
	ask.dialog_text = text
	ask.ok_button_text = "Go on"
	ask.cancel_button_text = "Undo"
	ask.confirmed.connect(func() -> void:
		_broken(true)
		_card.close()
		_keep()
		ask.queue_free())
	ask.canceled.connect(func() -> void:
		_card.close()
		_lay_state(_kept)
		ask.queue_free())
	add_child(ask)
	ask.popup_centered()


## The Heart stands from the start: where it is missing it is laid on the nearest squares with room.
func _ensure_heart(near: Vector2i) -> void:
	if _standing("heart") != {}:
		return
	var best := Vector2i.ZERO
	var dist := INF
	for c in _ground_layer.get_used_cells():
		if Vector2(c - near).length() < dist and _fits_building("heart", c):
			dist = Vector2(c - near).length()
			best = c
	if dist < INF:
		_place_building("heart", best, true)


# ---------------------------------------------------------------- landmarks

## Lays the landmark of `kin` with its upper left square at `at`: on squares of exactly one home without one.
func _lay_landmark(kin: String, at: Vector2i, quiet: bool) -> void:
	if not _landmark_ok(at):
		if not quiet:
			_say("A landmark stands on one home without one, on free squares.")
		return
	var home := _landmark_home(Rect2i(at, Vector2i(2, 2)))
	var def := _landmark_def(kin)
	var picture := "landmark_%s" % kin.trim_prefix("kin_")
	var node := _picture_node(Vector2i(2, 2), _picture(picture, Vector2(2, 2), HIGH.landmark, def.color), at, 0.0, true)
	if not _has_picture(picture):
		Placeholder.name_it(node, node.get_child(0), def.name, _t)
	_put_shadow(node, _t, 2.0 * _t)
	_stage.add_child(node)
	_landmarks.append({kin = kin, at = at, node = node})
	var h: Dictionary = _homes[home]
	var free := _home_free(h)
	for m: Dictionary in h.monsters:
		if not _roomy(h, m.node.position) and not free.is_empty():
			m.node.position = Walker.feet_of(free[_rng.randi() % free.size()]) * _t
	if not quiet:
		_save()


func _landmark_ok(at: Vector2i) -> bool:
	var r := Rect2i(at, Vector2i(2, 2))
	var home := _landmark_home(r)
	if home < 0 or _landmark_of(home) >= 0:
		return false
	for y in range(r.position.y, r.end.y):
		for x in range(r.position.x, r.end.x):
			var c := Vector2i(x, y)
			if not _is_land(c) or _blocked(c) or (_home_at(c) >= 0 and _home_at(c) != home) or _tamer_on(Rect2i(c, Vector2i.ONE)):
				return false
	return true


## The one home whose squares rectangle `r` covers, -1 if none or more than one.
func _landmark_home(r: Rect2i) -> int:
	var found := -1
	for y in range(r.position.y, r.end.y):
		for x in range(r.position.x, r.end.x):
			var i := _home_at(Vector2i(x, y))
			if i >= 0:
				if found >= 0 and found != i:
					return -1
				found = i
	return found


func _landmark_at(c: Vector2i) -> int:
	for i in _landmarks.size():
		if Rect2i(_landmarks[i].at, Vector2i(2, 2)).has_point(c):
			return i
	return -1


# ---------------------------------------------------------------- buildings

## The upper left square of building `id` with its middle under `c`.
func _corner(id: String, c: Vector2i) -> Vector2i:
	var s: Vector2i = _building_def(id).size
	return c - Vector2i((s.x - 1) / 2, s.y - 1)


## Whether building `id` may stand with its upper left square at `at`: on land, on no water, no home, nothing else and
## not on the tamer. The Heart, which stands once, may be moved onto its own squares.
func _fits_building(id: String, at: Vector2i) -> bool:
	var old := _standing(id) if id == "heart" else {}
	_buildings.erase(old)
	var ok := _finds_room(id, at)
	if old != {}:
		_buildings.append(old)
	return ok


func _finds_room(id: String, at: Vector2i) -> bool:
	var r := Rect2i(at, _building_def(id).size)
	if _tamer_on(r):
		return false
	for f in _fences:
		# a fence inside the footprint, not one along its edge
		if r.has_point(f.at) and (f.at.y > r.position.y if f.flat else f.at.x > r.position.x):
			return false
	for y in range(r.position.y, r.end.y):
		for x in range(r.position.x, r.end.x):
			var c := Vector2i(x, y)
			if not _is_land(c) or _ground_index(c) == WATER or _blocked(c) or _home_at(c) >= 0:
				return false
	return true


## Lays building or decoration `id`. Laid by the player a building takes the chosen blueprint; laid quietly, `wishes`,
## or new ones.
func _place_building(id: String, at: Vector2i, quiet := false, wishes: Array = []) -> void:
	if not _fits_building(id, at):
		if not quiet:
			_say("It does not fit there.")
		return
	var def := _building_def(id)
	var kind := "deco" if DECO.has(def) else "building"
	var picture := "%s_%s" % [kind, "furnace" if id == "forge" else id]
	var wide: float = def.get("wide", float(def.size.x))
	var made := _has_picture(picture)
	if not made:
		wide = minf(wide, def.size.x)
	var deep := minf(wide, def.size.y) if def.has("wide") else float(def.size.y)
	if id == "bench_side":
		deep = _building_def("bench").wide
	var node := _picture_node(def.size, _picture(picture, Vector2(wide, deep), def.get("high", HIGH[kind]), def.color), at, wide, true,
			MOTION.get(id, {}) if made else {})
	if not made:
		Placeholder.name_it(node, node.get_child(0), def.name, _t)
	_put_shadow(node, def.size.x * _t / 2.0, wide * _t)
	if id == "heart" and _standing(id) != {}:
		_standing(id).node.queue_free()
		_buildings.erase(_standing(id))
	if _has_blueprints(kind, id) and wishes.is_empty():
		wishes = InnerFengShui.roll(def, _rng) if quiet else _hand[id].pop_at(_blueprint)
	var b := {id = id, at = at, node = node, wishes = wishes}
	_buildings.append(b)
	_stage.add_child(b.node)
	if _has_blueprints(kind, id) and not quiet:
		_fill_hand(id)
		_blueprint = 0
		_sync_tool()
	if not quiet:
		_save()


## A soft shadow under a picture node, `wide` pixels wide and with its middle `middle` pixels right of the node's
## origin, behind its picture, so that the thing stands on the ground instead of lying on it. The origin of the node
## is the left end of the lower edge of its footprint. It falls as the sun says (`_set_sun`).
func _put_shadow(holder: Node2D, middle: float, wide: float) -> void:
	if _shadow_texture == null:
		var gradient := Gradient.new()
		gradient.colors = PackedColorArray([Color(0, 0, 0, SHADOW_ALPHA), Color(0, 0, 0, 0)])
		gradient.offsets = PackedFloat32Array([0.0, 1.0])
		var texture := GradientTexture2D.new()
		texture.gradient = gradient
		texture.fill = GradientTexture2D.FILL_RADIAL
		texture.fill_from = Vector2(0.5, 0.5)
		texture.fill_to = Vector2(1.0, 0.5)
		texture.width = 128
		texture.height = 128
		_shadow_texture = texture
	var shadow := Sprite2D.new()
	shadow.name = "Shadow"
	shadow.texture = _shadow_texture
	shadow.set_meta("middle", middle)
	shadow.set_meta("wide", wide)
	holder.add_child(shadow)
	holder.move_child(shadow, 0)
	_cast(shadow)


## Sets the shadow of the sun on every building, landmark and decoration: `dir` the screen direction the shadows fall
## to, `reach` how far beyond their round part (a share of the picture's width), `dark` how dark (1 is by day).
func _set_sun(dir: Vector2, reach: float, dark: float) -> void:
	_sun_dir = dir.normalized()
	_sun_reach = reach
	_sun_dark = dark
	for b: Dictionary in _buildings:
		var shadow := (b.node as Node2D).get_node_or_null("Shadow") as Sprite2D
		if shadow != null:
			_cast(shadow)
	for l: Dictionary in _landmarks:
		var shadow := (l.node as Node2D).get_node_or_null("Shadow") as Sprite2D
		if shadow != null:
			_cast(shadow)


## Lays `shadow` as the sun says: a round part under the thing that is stretched along the direction of the light.
func _cast(shadow: Sprite2D) -> void:
	var wide: float = shadow.get_meta("wide")
	var round_wide := wide * SHADOW_WIDE
	var reach := wide * _sun_reach
	var size := Vector2(round_wide + reach, round_wide * SHADOW_FLAT)
	shadow.scale = size / 128.0
	shadow.rotation = _sun_dir.angle() if absf(_sun_dir.x) > 0.01 else 0.0
	shadow.rotation = clampf(wrapf(shadow.rotation, -PI / 2.0, PI / 2.0), -0.6, 0.6)
	var foot := Vector2(shadow.get_meta("middle"), -round_wide * SHADOW_FLAT * SHADOW_LIFT)
	shadow.position = foot + _sun_dir * reach * 0.5
	shadow.modulate.a = clampf(_sun_dark, 0.0, 1.0)


## A picture as wide as its `size` squares from `at` (or `wide` squares, in their middle), its foot on their lower edge; its origin there, so that it
## sorts with the figures.
func _picture_node(size: Vector2i, texture: Texture2D, at: Vector2i, wide := 0.0, covers := false, motion := {}) -> Node2D:
	var holder := Node2D.new()
	holder.position = Vector2(at.x, at.y + size.y) * _t
	var sprite := Sprite2D.new()
	var shown := wide if wide > 0.0 else float(size.x)
	texture = Pixels.small(texture, roundi(shown * _t / Pixels.BLOCK))
	if motion.get("kind", "") == "wind":
		var padded := Effects.padded(texture, WIND_PAD)
		shown *= float(padded.get_width()) / texture.get_width()
		texture = padded
	sprite.texture = texture
	sprite.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	sprite.material = Pixels.look()
	sprite.centered = false
	sprite.scale = Vector2.ONE * (shown * _t / texture.get_width())
	sprite.position = Vector2((size.x * _t - texture.get_width() * sprite.scale.x) / 2.0, -texture.get_height() * sprite.scale.y)
	if covers and not motion.is_empty():
		sprite.material = Effects.material(motion.kind, motion, OUTLINE_WIDTH)
	elif covers:
		if _outline_material == null:
			_outline_material = ShaderMaterial.new()
			_outline_material.shader = load("res://overworld/inner_world/thing_outline.gdshader")
			_outline_material.set_shader_parameter("width", OUTLINE_WIDTH)
		sprite.material = _outline_material
	holder.add_child(sprite)
	if covers:
		_covers.append({sprite = sprite, foot = holder.position.y})
	return holder


func _has_picture(picture: String) -> bool:
	return ResourceLoader.exists(PICTURES + picture + ".png")


## The picture `picture` of the folder, else a placeholder `size` squares wide and deep and `high` squares high.
func _picture(picture: String, size: Vector2, high: float, color: Color) -> Texture2D:
	return load(PICTURES + picture + ".png") if _has_picture(picture) else Placeholder.thing(size, high, color)


func _ground_image(id: String) -> Image:
	var picture: String = MAP_GROUNDS.get(id, PICTURES + "inner_%s.png" % id)
	return (load(picture) as Texture2D).get_image() if ResourceLoader.exists(picture) else Placeholder.ground(GROUND_COLORS[id])


func _thing_def(thing: Dictionary) -> Dictionary:
	return _landmark_def(thing.kin) if thing.has("kin") else _building_def(thing.id)


func _thing_size(thing: Dictionary) -> Vector2i:
	return Vector2i(2, 2) if thing.has("kin") else _building_def(thing.id).size


## The upper left square of a thing that is moved, with the pointer on `c`, as when it is laid.
func _place_for(thing: Dictionary, c: Vector2i) -> Vector2i:
	return c if thing.has("kin") else _corner(thing.id, c)


## Whether a building, a decoration or a landmark that stands may stand at `at` instead; its own squares are free for it.
func _can_move(thing: Dictionary, at: Vector2i) -> bool:
	var all := _landmarks if thing.has("kin") else _buildings
	var n := all.find_custom(func(x: Dictionary) -> bool: return is_same(x, thing))
	all.remove_at(n)
	var ok := _landmark_ok(at) if thing.has("kin") else _finds_room(thing.id, at)
	all.insert(n, thing)
	return ok


## Takes up a building, a decoration or a landmark; it stands where it is until it is set down.
func _take_up(thing: Dictionary) -> void:
	_choose("", "")
	_tool.kind = "move"
	_held = thing
	_sync_tool()


## Sets down what is held at `at`: one step, after which the bonds are looked at once. A Lotus Pool goes on serving its
## monster.
func _set_down(at: Vector2i) -> void:
	var thing := _held
	if not _can_move(thing, at):
		_say("It does not fit there.")
		return
	_choose("", "")
	var all := _landmarks if thing.has("kin") else _buildings
	all.remove_at(all.find_custom(func(x: Dictionary) -> bool: return is_same(x, thing)))
	thing.node.queue_free()
	if thing.has("kin"):
		_lay_landmark(thing.kin, at, true)
	else:
		_place_building(thing.id, at, true, thing.wishes)
		for g: Dictionary in _growing():
			if thing.id == "lotus_pool" and g.get("pool") == thing.at:
				g.pool = at
	_save()


func _standing(id: String) -> Dictionary:
	for b in _buildings:
		if b.id == id:
			return b
	return {}


func _building_at(c: Vector2i) -> Dictionary:
	for b in _buildings:
		if Rect2i(b.at, _building_def(b.id).size).has_point(c):
			return b
	return {}


## Whether something stands on `c`: a building, a landmark or an anchor.
func _blocked(c: Vector2i) -> bool:
	return _building_at(c) != {} or _landmark_at(c) >= 0 or _anchor_at(c) >= 0


# ---------------------------------------------------------------- drawing

## The zones, the homes and the edge of the land, over the grounds.
func _draw_overlay() -> void:
	for a in _arrays:
		var color: Color = _zone_def(a.zone).color
		var r: Rect2i = a.rect
		var w := _t / TILE
		if _building:
			for y in range(r.position.y, r.end.y):
				for x in range(r.position.x, r.end.x):
					if _is_land(Vector2i(x, y)):
						var tint := Rect2(Vector2(x, y) * _t, Vector2(_t, _t)).intersection(_zone_box(r))
						if tint.has_area():
							_overlay.draw_rect(tint, Color(color, 0.1))
		# Lines of light: a bright core with soft halos of falling strength towards the inside.
		var box := _zone_box(r)
		for k in 4:
			_overlay.draw_rect(box.grow(-float(k) * 3.0 * w), Color(color.lightened(0.3), 0.07 * (4 - k)), false, 3.0 * w)
		_overlay.draw_rect(box, Color(color.lightened(0.6), 0.85), false, 1.5 * w)
	if _building:
		for h in _homes:
			_draw_edge(_overlay, h.squares, Color(UiTheme.INK, 0.85), 5.0)
	if _building:
		_draw_edge(_overlay, _ground_layer.get_used_cells(), UiTheme.INK, 3.0)


## The outer edge of a set of squares, drawn on `on`.
func _draw_edge(on: Node2D, squares: Array, color: Color, width: float) -> void:
	var inside := {}
	for s: Vector2i in squares:
		inside[s] = true
	for s: Vector2i in squares:
		for d in Walker.DIRS:
			if not inside.has(s + d):
				var a := (Vector2(s) + Vector2(maxi(d.x, 0), maxi(d.y, 0))) * _t
				var b := a + (Vector2(0, _t) if d.x != 0 else Vector2(_t, 0))
				on.draw_line(a, b, color, width * _t / TILE)


## What would be laid under the pointer: light where it may lie, red where it may not.
func _draw_cursor() -> void:
	if not _shown.is_empty() and _building:
		var i := _home_of(_shown.own)
		if i >= 0:
			var beat := 0.5 + 0.5 * sin(Time.get_ticks_msec() / 220.0)
			_draw_edge(_cursor, _homes[i].squares, Color(UiTheme.ACCENT, 0.6 + 0.4 * beat), 7.0)
			_cursor.draw_arc(_shown.node.position - Vector2(0, _t * 0.4), _t * (0.8 + 0.15 * beat), 0.0, TAU, 48, UiTheme.ACCENT, _t * 0.07)
	if _over_ui():
		return
	var c := _hovered()
	var squares: Array[Vector2i] = []
	var ok := false
	match _tool.kind:
		"":
			return
		"land":
			squares = _piece_squares(c)
			ok = _piece_fits(squares)
		"ground":
			squares = [c]
			ok = _is_land(c) and _home_at(c) < 0
		"array":
			var r := Rect2i(c, Vector2i.ONE) if _array_from.x < 0 else _span(_array_from, c)
			for y in range(r.position.y, r.end.y):
				for x in range(r.position.x, r.end.x):
					squares.append(Vector2i(x, y))
			ok = _is_land(c) if _array_from.x < 0 else _array_fault(r) == ""
		"home":
			if _home_at(c) >= 0:
				squares.assign(_homes[_home_at(c)].squares)
				ok = true
			else:
				squares = _home_from(c)
				ok = not squares.is_empty()
				if squares.is_empty():
					squares = [c]
		"landmark":
			for y in 2:
				for x in 2:
					squares.append(c + Vector2i(x, y))
			ok = _landmark_ok(c)
		"deco" when _building_def(_tool.id).has("edge"):
			var e := _hovered_edge()
			var line := Color(1, 1, 0.85, 0.9) if _fits_fence(e.at, e.flat) else Color(0.85, 0.15, 0.1, 0.9)
			var end := Vector2(e.at) + (Vector2.RIGHT if e.flat else Vector2.DOWN)
			_cursor.draw_line(Vector2(e.at) * _t, end * _t, line, 8.0)
			return
		"building", "deco":
			var at := _corner(_tool.id, c)
			var size: Vector2i = _building_def(_tool.id).size
			for y in size.y:
				for x in size.x:
					squares.append(at + Vector2i(x, y))
			ok = _fits_building(_tool.id, at)
			if _has_blueprints(_tool.kind, _tool.id):
				_draw_wishes(_hand[_tool.id][_blueprint], Rect2i(at, size), _tool.id)
		"move":
			var at := _place_for(_held, c)
			var size := _thing_size(_held)
			for y in size.y:
				for x in size.x:
					squares.append(at + Vector2i(x, y))
			ok = _can_move(_held, at)
			if _held.has("wishes"):
				_draw_wishes(_held.wishes, Rect2i(at, size), _held.id)
	var color := Color(1, 1, 0.85, 0.9) if ok else Color(0.85, 0.15, 0.1, 0.9)
	for s in squares:
		_cursor.draw_rect(Rect2(Vector2(s) * _t, Vector2(_t, _t)), Color(color, 0.22))
	_draw_edge(_cursor, squares, color, 4.0)


## What a blueprint finds on `r`: an arrow to each neighbour a wish names, green for a liked one and red for the other,
## its zone framed, and the homes building `id` would touch.
func _draw_wishes(wishes: Array, r: Rect2i, id: String) -> void:
	for wish: Dictionary in wishes:
		var found := InnerFengShui.met(self, wish, r)
		var color := UiTheme.JADE if wish.good else UiTheme.CINNABAR
		if wish.kind == "zone" and not found.is_empty():
			_cursor.draw_rect(Rect2(Vector2(r.position) * _t, Vector2(r.size) * _t).grow(-_t * 0.12), color, false, 6.0)
		elif not found.is_empty():
			var to := (Vector2(found[0]) + Vector2(0.5, 0.5)) * _t
			var from := (Vector2(r.position) + Vector2(r.size) / 2.0) * _t
			var way := (to - from).normalized()
			_cursor.draw_line(from, to, color, 8.0)
			_cursor.draw_colored_polygon(PackedVector2Array([to + way * _t * 0.3, to + way.orthogonal() * _t * 0.22, to - way.orthogonal() * _t * 0.22]), color)
	if id in ["training_ground", "lotus_pool", "pagoda"]:
		for h in _homes:
			if _touches(r, h):
				_draw_edge(_cursor, h.squares, UiTheme.JADE, 7.0)


## What lies on `c`, in words: its ground, its zone, the building there or being laid with its wishes, and the home
## there with how its monsters fit and what the home offers.
func _info_at(c: Vector2i) -> String:
	if not _is_land(c):
		return ""
	if _has_blueprints(_tool.kind, _tool.id):
		return InnerFengShui.report(self, _hand[_tool.id][_blueprint], Rect2i(_corner(_tool.id, c), _building_def(_tool.id).size))
	if not _held.get("wishes", []).is_empty():
		return InnerFengShui.report(self, _held.wishes, Rect2i(_place_for(_held, c), _thing_size(_held)))
	var b := _building_at(c)
	if b != {} and not b.wishes.is_empty():
		return "%s\n%s" % [_building_def(b.id).name, InnerFengShui.report(self, b.wishes, Rect2i(b.at, _building_def(b.id).size))]
	var g: Dictionary = GROUNDS[_ground_index(c)]
	var text: String = g.name + ("" if g.kin == &"" else " (%s)" % _kin_name(g.kin))
	var zone := _zone_at(c)
	text += "  ·  " + ("%s zone, grade %d" % [_zone_def(zone).name, _grade_at(c)] if zone != "" else "no zone")
	var i := _home_at(c)
	if i < 0:
		return text
	var h := _homes[i]
	var kin := _home_kin(h)
	var hz := _home_zone(h)
	text += "\nA home: " + ("%s ground" % _kin_name(kin) if kin != &"" else "no Kin") + ", " + (
			"%s zone" % _zone_def(hz).name if hz != "" else "no Element")
	var l := _landmark_of(i)
	if l >= 0:
		text += "; %s%s" % [_landmark_def(_landmarks[l].kin).name, " ✓" if StringName(_landmarks[l].kin) == kin else ""]
	text += "\n%d squares, %d of %d monsters" % [h.squares.size(), h.monsters.size(), _room_of(h)]
	var element: StringName = _zone_def(hz).element if hz != "" else &""
	for m: Dictionary in h.monsters:
		var sp := NxContent.species(m.own.species)
		var fits := _fits_for(m.own)
		if Growth.drawn(m.own):
			text += "\n%s · Learning tree · %d choices left" % [sp.display_name, Growth.left(m.own, fits)]
			text += "\n⌂ Kin ground %s · Element zone %s" % ["✓" if fits.get("kin", []).has("ground") else "✗", "✓" if fits.get("element", []).has("zone") else "✗"]
			continue
		text += "\n%s (%s, %s): Kin %s, Element %s\n%d slots by good feng shui; pools: %s" % [sp.display_name, _kin_name(sp.kin), _kin_name(sp.element),
				"✓" if sp.kin == kin else "✗", "✓" if sp.element == element else "✗", fits.harmony,
				", ".join(Growth.BRANCHES.map(func(x: String) -> String: return "%s %s" % [x, "closed" if Growth.closed(x, fits) else "open"]))]
		var focus: Array = fits.focus.map(func(key: String) -> String: return Growth.branch_name(m.own, key))
		text += "\nExtra training capacity +%d · Focus %s" % [fits.training_extra, ", ".join(focus) if not focus.is_empty() else "—"]
	var learners := _learners(h)
	if not learners.is_empty():
		text += "\n%s in the home menu" % _catch_up_text(learners)
	return text


# ---------------------------------------------------------------- figures behind things

## Every figure with a model that stands behind a building or a landmark shows through it as an outline, as in the
## overworld (the shader and the look are those of `WorldDemo`).
func _show_ghosts() -> void:
	_covers = _covers.filter(func(c: Dictionary) -> bool: return is_instance_valid(c.sprite))
	var figures: Array[Node2D] = [_player]
	for h in _homes:
		for m: Dictionary in h.monsters:
			figures.append(m.node)
	for f in figures:
		if not f is BodyFigure or not is_instance_valid(f):
			continue
		var pic: Sprite2D = (f as BodyFigure)._sprite
		var box := pic.get_global_transform() * pic.get_rect()
		var covers: Array[Sprite2D] = []
		for c in _covers:
			if f.position.y + pic.position.y < c.foot and covers.size() < WorldDemo.GHOST_COVERS:
				var r: Rect2 = c.sprite.get_global_transform() * c.sprite.get_rect()
				if r.intersects(box):
					covers.append(c.sprite)
		if not _ghost_of.has(f):
			var g := Sprite2D.new()
			var mat := ShaderMaterial.new()
			if _ghost_shader == null:
				_ghost_shader = Shader.new()
				_ghost_shader.code = WorldDemo.GHOST_SHADER
			mat.shader = _ghost_shader
			mat.set_shader_parameter("tone", WorldDemo.GHOST)
			mat.set_shader_parameter("line", WorldDemo.GHOST_LINE)
			mat.set_shader_parameter("width", WorldDemo.GHOST_WIDTH)
			g.material = mat
			g.texture = pic.texture
			_ghosts.add_child(g)
			_ghost_of[f] = g
		var ghost: Sprite2D = _ghost_of[f]
		ghost.visible = not covers.is_empty()
		if not ghost.visible:
			continue
		ghost.global_transform = pic.get_global_transform()
		ghost.offset = pic.offset
		var mat := ghost.material as ShaderMaterial
		var to_x := PackedVector2Array()
		var to_y := PackedVector2Array()
		var to_o := PackedVector2Array()
		var rect_at := PackedVector2Array()
		var rect_size := PackedVector2Array()
		var flips := PackedFloat32Array()
		for k in WorldDemo.GHOST_COVERS:
			var cover: Sprite2D = covers[mini(k, covers.size() - 1)]
			var inv := cover.get_global_transform().affine_inverse()
			var rect := cover.get_rect()
			mat.set_shader_parameter("cover_%d" % k, cover.texture)
			to_x.append(inv.x)
			to_y.append(inv.y)
			to_o.append(inv.origin)
			rect_at.append(rect.position)
			rect_size.append(rect.size)
			flips.append(1.0 if cover.flip_h else 0.0)
		mat.set_shader_parameter("count", covers.size())
		mat.set_shader_parameter("to_x", to_x)
		mat.set_shader_parameter("to_y", to_y)
		mat.set_shader_parameter("to_o", to_o)
		mat.set_shader_parameter("rect_at", rect_at)
		mat.set_shader_parameter("rect_size", rect_size)
		mat.set_shader_parameter("flip", flips)


# ---------------------------------------------------------------- walking

## Whether the tamer may stand on square `c`: land, no water, its middle clear of what stands.
func _walkable(c: Vector2i) -> bool:
	return _is_land(c) and _ground_index(c) != WATER and _fits(Walker.feet_of(c))


## The bases of what stands, in squares: its feet stop at them, not at the whole footprint, so that one walks close
## round a thing and behind it.
func _solids() -> Array[Rect2]:
	var out: Array[Rect2] = []
	for b in _buildings:
		out.append(_base_of(Rect2i(b.at, _building_def(b.id).size)))
	for l in _landmarks:
		out.append(_base_of(Rect2i(l.at, Vector2i(2, 2))))
	for f in _fences:
		out.append(_fence_base(f.at, f.flat))
	for a in _arrays:
		for c in _corners(a.rect):
			out.append(Rect2(Vector2(c) + Vector2(0.5 - ANCHOR_BASE.x / 2.0, 0.9 - ANCHOR_BASE.y), ANCHOR_BASE))
	return out


## The base of a thing on the footprint `r`: its lower part, a little narrower.
func _base_of(r: Rect2i) -> Rect2:
	var depth := minf(r.size.y * BASE_DEPTH, BASE_MOST)
	return Rect2(Vector2(r.position.x + BASE_INSET, r.end.y - depth), Vector2(r.size.x - 2.0 * BASE_INSET, depth - 0.05))


## Whether the tamer's feet have room at `p`: on land that is no water, and clear of every base.
func _fits(p: Vector2) -> bool:
	var feet := Walker.box(p)
	for corner: Vector2 in [feet.position, Vector2(feet.end.x, feet.position.y), feet.end, Vector2(feet.position.x, feet.end.y)]:
		var c := Vector2i(corner.floor())
		if not _is_land(c) or _ground_index(c) == WATER:
			return false
	for base in _solids():
		if base.intersects(feet):
			return false
	return true


func _tamer_on(r: Rect2i) -> bool:
	if _walker == null:
		return false
	return Rect2(r).intersects(Walker.box(_walker.pos))


## `c` if the tamer may stand on it, else the nearest square it may.
func _free_square(c: Vector2i) -> Vector2i:
	var best := c
	var dist := INF
	for s in _ground_layer.get_used_cells():
		if _walkable(s) and Vector2(s - c).length() < dist:
			dist = Vector2(s - c).length()
			best = s
	return best


# ---------------------------------------------------------------- names

func _kin_name(id: StringName) -> String:
	var t := NxContent.tree(id)
	return t.display_name if t != null else String(id)


func _ground_def(id: String) -> Dictionary:
	for g in GROUNDS:
		if g.id == id:
			return g
	return {}


func _zone_def(id: String) -> Dictionary:
	for z in ZONES:
		if z.id == id:
			return z
	return {}


func _landmark_def(id: String) -> Dictionary:
	for l in LANDMARKS:
		if l.id == id:
			return l
	return {}


func _building_def(id: String) -> Dictionary:
	for b in BUILDINGS + DECO:
		if b.id == id:
			return b
	return {}


# ---------------------------------------------------------------- keeping

## Lays what was kept in the file over the land of the scene.
func _load() -> void:
	var cfg := ConfigFile.new()
	var source := SAVE
	for older: String in [SAVE_STEPS, SAVE_TRAINING, SAVE_SLOTS, SAVE_BEFORE]:
		if not FileAccess.file_exists(source):
			source = older
	if cfg.load(source) != OK or not SAVE_VERSIONS.has(cfg.get_value("land", "version", 0)):
		return
	var s := {}
	for key in cfg.get_section_keys("land"):
		s[key] = cfg.get_value("land", key)
	renew(s, source == SAVE_SLOTS, _rng)
	_lay_state(s)


## Version 5 counted five steps, earlier files four (two for slots). Only the old training entries
## are given back in both builds. A new training with the same id may have a different price.
static func renew(s: Dictionary, slots: bool, rng: RandomNumberGenerator) -> void:
	if int(s.version) >= SAVE_VERSIONS.back():
		return
	var all: Array = s.get("pasture", []) + [s.get("tamer", {})]
	for who: Variant in s.get("monsters", []):
		all.append_array(who if who is Array else [who])
	for g: Variant in all:
		if not (g is Dictionary and g.has("rank")):
			continue
		if slots:
			g.rank = [1, 2, 5, 6, 9, 10, 13, 15][clampi(int(g.rank), 0, 7)]
		if Growth.is_tamer(g):
			continue
		g.rank = Growth.rank_from_five(int(g.rank)) if int(s.version) == 5 else clampi(int(g.rank), 0, Growth.max_rank())
		g.erase("extra_training")
		for build: Dictionary in [g, g.get("other", {})]:
			for id: String in build.get("nodes", {}).keys():
				if Growth.is_stat(id):
					build.nodes.erase(id)
			if build.has("bonds"):
				build.bonds.erase("stats")
		if int(s.version) < 4:
			g.profile = Training.draw(NxContent.species(g.species), rng) if NxContent.species(g.species) != null else 0
			g.draw_seed = rng.randi()
	s.version = SAVE_VERSIONS.back()


## Lays the world `s` (`_state`) in place of the one that is there: the land and its grounds, the arrays, the homes, the
## landmarks, the monsters, the buildings, the fences.
func _lay_state(s: Dictionary) -> void:
	s = s.duplicate(true)
	for things: Array in [_buildings, _fences, _landmarks]:
		for x: Dictionary in things:
			x.node.queue_free()
		things.clear()
	for a in _arrays:
		a.sky.queue_free()
		for n: Node in a.nodes:
			n.queue_free()
	_arrays.clear()
	for h in _homes:
		for m: Dictionary in h.monsters:
			_free_monster(m)
	_homes.clear()
	var walker := _walker                         # the tamer may stand on the squares of a thing, beside its base
	_walker = null
	var grounds: Dictionary = s.get("grounds", {})
	if not grounds.is_empty():
		_ground_layer.clear()
	for c: Vector2i in grounds:
		var g := _ground_def(str(grounds[c]))
		if g != {}:
			_ground_layer.set_cell(c, 0, Vector2i(GROUNDS.find(g), 0))
	_ground.refresh(_ground_layer)
	for a: Dictionary in s.get("arrays", []):
		if _zone_def(str(a.get("zone", ""))) != {}:
			_lay_array(str(a.zone), a.get("rect", Rect2i()), true, a.get("grade", 1))
	for h: Dictionary in s.get("homes", []):
		var squares: Array[Vector2i] = []
		squares.assign(h.get("squares", []))
		if squares.size() >= HOME_SIZE:
			_homes.append({squares = squares, monsters = []})
	for l: Dictionary in s.get("landmarks", []):
		if _landmark_def(str(l.get("kin", ""))) != {}:
			_lay_landmark(str(l.kin), l.get("at", Vector2i.ZERO), true)
	var monsters: Array = s.get("monsters", [])
	for i in mini(monsters.size(), _homes.size()):
		# in version 2 a home kept the names of its species alone
		for who: Variant in (monsters[i] if monsters[i] is Array else [monsters[i]]):
			if not who is Dictionary:
				who = Growth.fresh(StringName(who), _rng) if NxContent.species(StringName(who)) != null else {}
			if who != {} and NxContent.species(who.species) != null:
				who.merge({carried = []})              # saves from before a monster kept what it carries
				Growth.trim(who)
				_add_monster(_homes[i], who)
	_pasture.assign(s.get("pasture", []).filter(func(g: Dictionary) -> bool: return NxContent.species(g.species) != null))
	_tamer = s.get("tamer", Growth.fresh_tamer())
	for g: Dictionary in _pasture + [_tamer]:
		g.merge({carried = []})
		Growth.trim(g)
	_hand = s.get("blueprints", {})
	for b: Dictionary in s.get("buildings", []):
		var def := _building_def(str(b.get("id", "")))
		if def != {} and not def.has("edge"):
			_place_building(str(b.id), b.get("at", Vector2i.ZERO), true, b.get("wishes", []))
	for f: Dictionary in s.get("fences", []):
		_lay_fence(f.get("at", Vector2i.ZERO), f.get("flat", true), true)
	_walker = walker
	_overlay.queue_redraw()
	if _offers_box != null:
		_choose("", "")


## The world as it is, to keep or to go back to (`_lay_state`).
func _state() -> Dictionary:
	var grounds := {}
	for c in _ground_layer.get_used_cells():
		grounds[c] = GROUNDS[_ground_index(c)].id
	return {
		version = SAVE_VERSIONS.back(),
		grounds = grounds,
		arrays = _arrays.map(func(a: Dictionary) -> Dictionary: return {zone = a.zone, rect = a.rect, grade = a.grade}),
		homes = _homes.map(func(h: Dictionary) -> Dictionary: return {squares = h.squares}),
		monsters = _homes.map(func(h: Dictionary) -> Array: return h.monsters.map(func(m: Dictionary) -> Dictionary: return m.own)),
		pasture = _pasture,
		tamer = _tamer,
		blueprints = _hand,
		landmarks = _landmarks.map(func(l: Dictionary) -> Dictionary: return {kin = l.kin, at = l.at}),
		buildings = _buildings.map(func(b: Dictionary) -> Dictionary: return {id = b.id, at = b.at, wishes = b.wishes}),
		fences = _fences.map(func(f: Dictionary) -> Dictionary: return {at = f.at, flat = f.flat}),
	}.duplicate(true)


## After every change: keeps the world, or asks first when the change breaks a bond.
func _save() -> void:
	var broken := _broken()
	if broken.is_empty():
		_keep()
	else:
		_ask(broken)


## Writes the world as it is; a random one is only remembered.
func _keep() -> void:
	_kept = _state()
	if random_seed != 0:
		return
	var cfg := ConfigFile.new()
	for key: String in _kept:
		cfg.set_value("land", key, _kept[key])
	cfg.save(SAVE)
