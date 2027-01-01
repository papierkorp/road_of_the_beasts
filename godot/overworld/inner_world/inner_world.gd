class_name InnerWorld
extends Control
## The tamer's inner world (docs/inner_world/inner_world.md): land grown by pieces, grounds for the look, a home for each
## monster, buildings laid from blueprints, and the qi vein that runs from the Heart and from springs past all of them.
## Homes and buildings have wishes (`InnerFengShui`, by the rules of the qi garden), which the Qi Relics of the Kins and the
## arrays help to meet; a positive home opens the ⌂ entries
## of its monster and a second build (`Growth`, `_fits_for`). Land, homes, buildings and decoration are free, to try it;
## what acts on the vein is counted (`_owned`, `_springs`). `inner_talk` beside a monster opens its card (`GrowthCard`),
## beside the Heart the list of all. Who loses its home or the Heart loses what it chose with it (`Growth.at_risk`): that
## counts when the build view is left, or at once outside of it, and is asked about first (`_count`). Reached with
## `inner_world` (or the pause menu) from the map and from a house and left the same way, back to where the tamer was.
## The land the world starts with is the child `Map` of `inner_world.tscn`, laid out in the editor: its `Ground`
## (`inner_tiles.tres`, a tile per ground of `GROUNDS`) says which squares are land, `Start` the tamer's square.
## What the tamer changes is kept in `SAVE` and laid over it. The bar at the bottom chooses what is laid;
## `inner_place` lays it or lifts what stands, `inner_remove` takes away what is under the pointer, `inner_rotate` turns.
## It has two views, switched with `inner_view`: in the walk view, entered first, the tamer walks as outside
## (`Walker`) and the camera follows; in the build view the land is seen whole, the tools lie at the bottom and the
## walk keys or `camera_drag` move the view. Both zoom with `camera_zoom_in` and `camera_zoom_out`. Nobody else
## comes here.

const SAVE := "user://inner_world_garden.cfg"
## The version of what is kept; a file of another one is not read. Raise it whenever what is kept changes its form.
const SAVE_VERSION := 4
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
const MARGIN := 2
## The grounds, by the column of their tile in `Ground`; they are for the look, only water does more.
const GROUNDS: Array[Dictionary] = [
	{id = "garden", name = "Garden grass"},
	{id = "path", name = "Path"},
	{id = "paving", name = "Paving"},
	{id = "gravel", name = "Gravel"},
	{id = "water", name = "Water"},
	{id = "cliff", name = "Cliff rock"},
	{id = "scree", name = "Scree"},
	{id = "soil", name = "Flower soil"},
	{id = "heath", name = "Heath in bloom"},
	{id = "forest", name = "Forest floor"},
	{id = "sand", name = "Warm sand"},
	{id = "moss", name = "Mist moss"},
]
## The pictures of the grounds, laid as on the map: three are those of the map, the others `inner_<id>.png`. A ground, a
## building, a Qi Relic or a decoration without its picture shows a `Placeholder`; a picture put into the
## folder takes its place.
const PICTURES := "res://overworld/inner_world/pictures/"
const MEADOW := "res://overworld/map/pictures/"
const MAP_GROUNDS := {"garden": MEADOW + "ground_grass.png", "path": MEADOW + "ground_path.png",
		"water": MEADOW + "ground_water.png"}
## The colours of the grounds without a picture.
const GROUND_COLORS := {"cliff": Color(0.56, 0.62, 0.68), "scree": Color(0.45, 0.43, 0.42), "soil": Color(0.42, 0.29, 0.2),
		"heath": Color(0.55, 0.44, 0.6), "forest": Color(0.38, 0.4, 0.22), "sand": Color(0.78, 0.65, 0.42),
		"moss": Color(0.38, 0.62, 0.55), "paving": Color(0.68, 0.66, 0.6), "gravel": Color(0.55, 0.54, 0.5)}
## How high the placeholder of a building and a decoration stands, in squares, if it names no `high`.
const HIGH := {"building": 1.4, "deco": 0.8}
## On which side of the uneven line between two grounds each lies; no two are equal.
const PRIORITY := {"water": 0, "cliff": 1, "scree": 2, "sand": 3, "gravel": 4, "paving": 5, "path": 6, "forest": 7,
		"moss": 8, "soil": 9, "heath": 10, "garden": 11}
## The column of water in `GROUNDS`: nobody walks on it, nothing stands on it.
const WATER := 4
## What stops the feet of a thing: its base is this share of the depth of its footprint, at most BASE_MOST squares
## deep, and BASE_INSET narrower on each side.
const BASE_DEPTH := 0.55
const BASE_MOST := 1.6
const BASE_INSET := 0.15
## Ids of the list of a home from here on, beside the new monsters.
const SEND_AWAY := 1000
const FROM_PASTURE := 2000
const FROM_HOME := 3000
const CATCH_UP := 4001
const HATCH := 5000
const OPEN_CARD := 5001
## The blueprints offered of a kind of building, and the most kept of it.
const HAND := 3
const HAND_MOST := 6
## How near the tamer has to be to speak to a monster or to the Heart, in squares.
const TALK := 1.3
## How far from its home a monster roams, in squares.
const ROAM := 2.0
## The Qi Relics, one for each Kin (`QiGardenRules.THINGS`): a monster wants that of its Kin beside its home. They are counted;
## their pictures are `landmark_<kin>.png`.
const RELICS: Array[Dictionary] = [
	{id = "kin_flora", name = "Ancient Spirit Tree", size = Vector2i(2, 2), color = Color(0.3, 0.55, 0.25)},
	{id = "kin_winged", name = "Cliff Aerie", size = Vector2i(2, 2), color = Color(0.6, 0.65, 0.75)},
	{id = "kin_stone", name = "Rock Arch", size = Vector2i(2, 2), color = Color(0.5, 0.45, 0.4)},
	{id = "kin_aquatic", name = "Spring Basin", size = Vector2i(2, 2), color = Color(0.3, 0.5, 0.75)},
	{id = "kin_swarm", name = "Hive Mound", size = Vector2i(2, 2), color = Color(0.8, 0.65, 0.3)},
	{id = "kin_beast", name = "Den under Roots", size = Vector2i(2, 2), color = Color(0.45, 0.32, 0.2)},
	{id = "kin_spirit", name = "Stone Gate Shrine", size = Vector2i(2, 2), color = Color(0.7, 0.75, 0.85)},
	{id = "kin_scaled", name = "Sunning Stones", size = Vector2i(2, 2), color = Color(0.8, 0.6, 0.4)},
]
## The buildings, any number of each but the Heart; one without a picture in `PICTURES` is a `Placeholder`. `element`:
## whose vein every blueprint of it wants (else each wants one of its own). The Pavilion gives the tamer a rise, a positive
## one another; those of `IDLE` give nothing yet.
const BUILDINGS: Array[Dictionary] = [
	{id = "heart", name = "Heart of the World", size = Vector2i(3, 3), color = Color(0.85, 0.75, 0.45)},
	{id = "pavilion", name = "Meditation Pavilion", size = Vector2i(2, 2), element = "shadow", color = Color(0.45, 0.35, 0.65)},
	{id = "training_ground", name = "Training Ground", size = Vector2i(3, 2), high = 0.5, color = Color(0.72, 0.6, 0.42)},
	{id = "lotus_pool", name = "Lotus Pool", size = Vector2i(2, 2), high = 0.2, color = Color(0.4, 0.65, 0.8)},
	{id = "cauldron", name = "Alchemy Cauldron", size = Vector2i(2, 2), element = "fire", color = Color(0.66, 0.36, 0.27)},
	{id = "forge", name = "Forging Furnace", size = Vector2i(2, 2), element = "metal", color = Color(0.45, 0.48, 0.55)},
	{id = "array_workshop", name = "Array Workshop", size = Vector2i(2, 2), element = "metal", color = Color(0.4, 0.45, 0.6)},
	{id = "spirit_field", name = "Spirit Field", size = Vector2i(2, 2), high = 0.2, element = "wood", color = Color(0.4, 0.6, 0.3)},
	{id = "wind_gate", name = "Wind Gate", size = Vector2i(2, 1), element = "wind", color = Color(0.8, 0.8, 0.75)},
	{id = "pagoda", name = "Incubation Pagoda", size = Vector2i(2, 2), element = "fire", color = Color(0.8, 0.45, 0.25)},
	{id = "legacy_hall", name = "Hall of the Legacy", size = Vector2i(4, 3), element = "earth", color = Color(0.35, 0.25, 0.2)},
]
## Buildings that give nothing yet, and say so.
const IDLE: Array[String] = ["training_ground", "lotus_pool"]
## What belongs to the qi vein: a home for one monster, a spring, a piece of the vein (Bend, Fork, Lantern), which lies
## flat: it stops neither the vein nor the feet; and an array, whose four anchors mark an area in which everything else
## may stand, but for the squares of the anchors.
const FLOWING: Array[Dictionary] = [
	{id = "home", name = "Home", size = Vector2i(2, 2), color = Color(0.62, 0.6, 0.55)},
	{id = "spring", name = "Spring", size = Vector2i(1, 1), wide = 0.8, high = 0.3, color = Color(0.7, 0.75, 0.8)},
	{id = "piece", name = "Piece of the vein", size = Vector2i(1, 1)},
	{id = "array", name = "Array", size = Vector2i(6, 6)},
]
## What lies flat.
const FLAT: Array[String] = ["piece", "array"]
## An array: the squares wide and high an anchor stands, its base, how much it takes of the colour of the Element, and the
## colour of the lines of one without an Element.
const ANCHOR_WIDE := 0.55
const ANCHOR_HIGH := 0.5
const ANCHOR_BASE := Vector2(0.4, 0.3)
const ANCHOR_TINT := 0.5
const UNLIT := Color(0.30, 0.31, 0.34)
## What is at hand in a new world: kind of a piece or id → number.
const STOCK := {QiVeinRules.BEND: 1, "array": 1}
## How much is seen of a thing where it stood while it is moved.
const HELD := 0.35
## The stone of the pieces of the vein.
const STONE := Color(0.56, 0.57, 0.52)
## Decoration, any number of each and for the look alone. `wide` is how many squares wide its picture stands (else as its footprint); `turn`
## is the id it becomes when turned (`inner_rotate`), a turned one is not in the menu. One with `edge` takes no square:
## it stands on the line between two (`_lay_fence`).
const DECO: Array[Dictionary] = [
	{id = "lantern", name = "Stone Lantern", size = Vector2i(1, 1), wide = 0.55, color = Color(0.6, 0.6, 0.55)},
	{id = "dummy", name = "Training Dummy", size = Vector2i(1, 1), wide = 0.56, color = Color(0.55, 0.35, 0.2)},
	{id = "bench", name = "Stone Bench", size = Vector2i(2, 1), wide = 1.5, high = 0.4, color = Color(0.85, 0.8, 0.7), turn = "bench_side"},
	{id = "bench_side", name = "Stone Bench", size = Vector2i(1, 2), wide = 0.75, high = 0.4, color = Color(0.85, 0.8, 0.7),
			turn = "bench", turned = true},
	{id = "table", name = "Stone Table", size = Vector2i(2, 2), high = 0.45, color = Color(0.8, 0.7, 0.55)},
	{id = "rock", name = "Scholar's Rock", size = Vector2i(1, 1), wide = 0.58, color = Color(0.6, 0.65, 0.7)},
	{id = "plum_tree", name = "Plum Tree", size = Vector2i(2, 2), high = 1.2, color = Color(0.85, 0.5, 0.6)},
	{id = "bonsai", name = "Potted Pine", size = Vector2i(1, 1), wide = 0.41, color = Color(0.25, 0.5, 0.3)},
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
## The dark line round every placed building, Qi Relic and decoration, in screen pixels (`thing_outline.gdshader`; a working
## value, to look at).
const OUTLINE_WIDTH := 1.5
## Motion of a thing's picture, by its id: `kind` of an effect of `Effects` and the uniforms of its shader. A thing with
## motion draws its own rim line (the effect does), so it does not use the shared outline material.
const MOTION := {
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
var _stream: InnerStream
var _overlay: Node2D
var _stage: Node2D
var _signs: Node2D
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
## What is chosen: {kind: "" (the pointer) | "land" | "ground" | "home" | "qi" | "building" | "deco" | "find" | "move", id}.
var _tool := {kind = "", id = ""}
var _painting := false
## What is being moved, one of `_things`, or {}.
var _held := {}
## The piece, Qi Relic or spring chosen in the tool "qi", as it would stand in `_things`.
var _qi_hand := {}
## The home the Heart was asked to show: marked in the build view until a tool is chosen or the view changes.
var _shown := {}
## The three pieces offered, each an Array of cells (Vector2i); the one chosen, and how often it is turned.
var _offers: Array = []
var _offer := -1
var _turns := 0
## Everything that stands or lies, each {id, at: Vector2i (its upper left square), node, wishes ([] for what has none), own (who
## lives in a home, one who grows (`Growth`), or {})}. The Heart and a spring also have {turn, strength}, a spring its
## `element` (an index of `QiVeinRules.ELEMENTS`), a piece of the vein {kind, turn} (`QiVeinRules`), an array `lit`, the Element
## it is shown in, a home with somebody the `figure` and its `roam` (`Roamer`, or {}).
var _things: Array[Dictionary] = []
## How many are owned, laid or not: the kind of a piece, the id of a Qi Relic or "array" → number; the springs not laid; the most
## homes there ever were; the finds offered.
var _owned := STOCK.duplicate()
var _springs: Array[Dictionary] = []
var _most_homes := 0
var _finds := []
## The last results of `_look_at`.
var _looks := {}
## The fences, each {at, flat, node}: `flat` on the upper line of the square `at`, else on its left line.
var _fences: Array[Dictionary] = []
## The home whose list is open.
var _choosing := {}
## The monsters without a home, each one who grows; the tamer as one.
var _pasture: Array[Dictionary] = []
var _tamer := Growth.fresh_tamer()
## The blueprints at hand, kind of building → Array of wishes; the one chosen of the kind being laid.
var _hand := {}
var _blueprint := 0
var _card: GrowthCard
var _hint: Label
## Says in the build view how many would lose something.
var _danger: Label
## The world as it last counted (`_count`), to go back to: while building that from before.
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
	_stream = InnerStream.new()
	_stream.setup(_t)
	_world.add_child(_stream)
	_overlay = Node2D.new()
	_overlay.draw.connect(_draw_overlay)
	_world.add_child(_overlay)
	_stage = Node2D.new()
	_stage.y_sort_enabled = true
	_world.add_child(_stage)
	_ghosts = Node2D.new()
	_ghosts.z_index = 4
	_world.add_child(_ghosts)
	_signs = Node2D.new()
	_signs.z_index = 4
	_signs.scale = Vector2.ONE * (_t / QiDrawing.CELL)
	_signs.draw.connect(_draw_signs)
	_world.add_child(_signs)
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
		_card.spar = func(team: Array) -> void: _count(func() -> void:
			NxSession.spar(get_tree(), team, _tamer, scene_file_path))
	_card.fits_of = _fits_for
	_card.place_of = _place_of
	_card.at_heart = func() -> Dictionary:
		var bound := _growing().filter(func(g: Dictionary) -> bool: return g.get("heart", false))
		return {} if bound.is_empty() else bound[0]
	var lives := func(g: Dictionary) -> bool: return not _home_of(g).is_empty()
	_card.visits.assign([{text = "Show", act = _show_who, able = lives}, {text = "Go there", act = _go_to, able = lives}])
	_card.changed.connect(_save)
	add_child(_card)
	_pause.busy = func() -> bool: return _card.visible or _tool.kind != ""
	var building := not _kept.is_empty()          # closed in the middle of it, with somebody about to lose
	if not building:
		_apply()
	_build_ui()
	_enter_view(building)
	_build_cheats()
	if building:
		_say("You were still building.")
	if random_seed == InnerWorldGenerator.SHOWCASE:
		_say("Everything once, not kept.")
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
	_danger = _plate(top)
	_danger.add_theme_color_override("font_color", UiTheme.WARN)
	_tool_label = _plate(top)
	_tool_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_tool_label.get_parent_control().size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_info = _plate(ui)
	_info.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	var beside := _info.get_parent_control()
	beside.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT)
	beside.offset_left = -540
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
	_tool_menu(bottom, "Grounds", "ground", GROUNDS.map(func(g: Dictionary) -> Array: return [g.id, g.name]))
	_tool_button(bottom, "Home", "home", "home")
	_tool_button(bottom, "Qi", "qi", "")
	_tool_menu(bottom, "Buildings", "building", BUILDINGS.slice(1).map(func(b: Dictionary) -> Array: return [b.id, b.name]))
	_tool_menu(bottom, "Decoration", "deco", DECO.filter(func(b: Dictionary) -> bool:
		return not b.get("turned", false)).map(func(b: Dictionary) -> Array: return [b.id, b.name]))
	_tool_button(bottom, "Find (trial)", "find", "")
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


## What the chosen tool would lay, as it would stand in `_things`; {} where nothing is chosen.
func _fresh_thing() -> Dictionary:
	match _tool.kind:
		"home", "building":
			return {id = _tool.id, wishes = _hand[_tool.id][_blueprint]}
		"deco":
			return {id = _tool.id}
		"qi":
			return _qi_hand
	return {}


## What the pointer carries: the thing being moved, or the one about to be laid.
func _carried() -> Dictionary:
	return _held if _tool.kind == "move" else _fresh_thing()


func _choose(kind: String, id: String) -> void:
	_tool = {kind = kind, id = id}
	if _held.has("node"):
		_held.node.modulate.a = 1.0
	_held = {}
	_shown = {}
	_blueprint = 0
	if _has_blueprints(kind):
		_fill_hand(id)
	if kind == "find" and _finds.is_empty():
		_finds = InnerFengShui.finds(_rng)
	_painting = false
	if kind == "land" and _offer < 0:
		_offer = 0
	_sync_tool()


## The label of the chosen tool and what it offers.
func _sync_tool() -> void:
	var keys := "%s %s %s %s" % [UiTheme.key_text(&"world_north"), UiTheme.key_text(&"world_west"),
			UiTheme.key_text(&"world_south"), UiTheme.key_text(&"world_east")]
	var zoom := "%s / %s zoom." % [UiTheme.key_text(&"camera_zoom_in"), UiTheme.key_text(&"camera_zoom_out")]
	var place := UiTheme.key_text(&"inner_place")
	var turn := UiTheme.key_text(&"inner_rotate")
	var text := "Build: %s lifts a thing, %s turns the Heart, a spring, a Bend or a Fork, %s on a home says who lives there. %s or %s moves the view, %s" % [
			place, turn, UiTheme.key_text(&"inner_talk"), keys, UiTheme.key_text(&"camera_drag"), zoom]
	match _tool.kind:
		"land":
			text = "Land: choose a piece below; %s lays it touching the land, %s turns it." % [place, turn]
		"ground":
			text = "Ground: %s, held, paints %s." % [place, _ground_def(_tool.id).name]
		"home":
			text = "Home: %s lays one for one monster, or on a home says who lives there." % place
		"qi":
			text = "Qi: choose below; %s lays it, %s turns it. Bends, Forks and Lanterns lie on the vein, a %s stands beside homes, an array gives all in it the Element of its vein." % [place, turn, QiGardenRules.THING_WORD]
		"find":
			text = "Find: three things the overworld might give. Take one." if _tool.id == "" else "Which source becomes stronger?"
		"building":
			text = "Building: choose a blueprint below; %s lays the %s and uses it up." % [place, def_of(_tool.id).name]
			if _tool.id in IDLE:
				text += " It gives a monster nothing yet."
		"move":
			text = "Move: %s sets the %s down%s." % [place, _name_of(_held), ", on another home the two change places" if _held.id == "home" else ""]
		"deco":
			text = "Decoration: %s lays the %s%s." % [place, def_of(_tool.id).name, ", %s turns it" % turn if def_of(_tool.id).has("turn") else ""]
			if def_of(_tool.id).has("edge"):
				text = "Decoration: %s near a line between two squares sets the %s on it." % [place, def_of(_tool.id).name]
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
	_offers_box.visible = _tool.kind in ["land", "qi", "find"] or _has_blueprints(_tool.kind)
	match _tool.kind:
		"home", "building":
			for i in _hand[_tool.id].size():
				_offer_text(InnerFengShui.wishes_text({id = _tool.id, wishes = _hand[_tool.id][i], own = {}}), i == _blueprint, func() -> void:
					_blueprint = i
					_sync_tool())
			if _tool.kind == "building":
				_offer_text("Others\n(test)", false, func() -> void:
					_hand.erase(_tool.id)
					_choose(_tool.kind, _tool.id))
		"land":
			for i in _offers.size():
				_offers_box.add_child(_offer_button(i))
		"qi":
			_offer_qi()
		"find":
			_offer_finds()
	_cursor.queue_redraw()


## A button with words among what the tool offers.
func _offer_text(text: String, chosen: bool, act: Callable) -> Button:
	var b := Button.new()
	b.focus_mode = Control.FOCUS_NONE
	b.toggle_mode = true
	b.button_pressed = chosen
	b.alignment = HORIZONTAL_ALIGNMENT_LEFT if text.begins_with("+ ") else HORIZONTAL_ALIGNMENT_CENTER
	b.text = text
	b.pressed.connect(act)
	_offers_box.add_child(b)
	return b


## The pieces of the vein, the Qi Relics and the springs at hand.
func _offer_qi() -> void:
	var ways: Array[Dictionary] = []
	for key: Variant in _owned:
		ways.append({thing = {id = "piece", kind = key, turn = 0} if key is int else {id = key}, left = _left(key)})
	for spring in _springs:
		ways.append({thing = spring, left = 1})
	for way in ways:
		var b := _offer_text("%s\n%d left" % [_name_of(way.thing), way.left], is_same(way.thing, _qi_hand) or _key_of(way.thing) != null and str(_key_of(way.thing)) == str(_key_of(_qi_hand)), func() -> void:
			_qi_hand = way.thing
			_sync_tool())
		b.disabled = way.left < 1


func _offer_finds() -> void:
	if _tool.id == "":
		for find: Dictionary in _finds:
			_offer_text(InnerFengShui.find_text(find), false, _take_find.bind(find)).custom_minimum_size.x = 300
		return
	for source in _things.filter(func(t: Dictionary) -> bool: return t.has("strength")) + _springs:
		_offer_text("%s\n%d → %d" % [_name_of(source), source.strength, source.strength + InnerFengShui.MORE], false, func() -> void:
			source.strength += InnerFengShui.MORE
			_found("The %s is stronger." % _name_of(source)))


func _take_find(find: Dictionary) -> void:
	match find.kind:
		"strength":
			_choose("find", "strength")
			return
		"spring":
			_springs.append(_new_spring(find.n))
		"piece":
			_gain(find.n)
		"relic":
			_gain(find.id)
		"array":
			_gain("array")
	_found("Found: " + InnerFengShui.find_text(find).replace("\n", ", "))


func _found(text: String) -> void:
	_finds = []
	_choose("", "")
	_say(text)
	_save()


func _new_spring(element: int, turn := 0) -> Dictionary:
	return {id = "spring", element = element, strength = InnerFengShui.SPRING, turn = turn}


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


## Whether the tool lays from a blueprint: a home and every building.
func _has_blueprints(kind: String) -> bool:
	return kind in ["home", "building"]


# ---------------------------------------------------------------- what is at hand

## What a thing of limited number is counted by in `_owned`: the kind of a piece, the id of a Qi Relic or an array; else null.
static func _key_of(thing: Dictionary) -> Variant:
	if thing.get("id", "") == "piece":
		return thing.kind
	return thing.id if QiGardenRules.THINGS.has(thing.get("id", "")) or thing.get("id", "") == "array" else null


func _gain(key: Variant) -> void:
	_owned[key] = _owned.get(key, 0) + 1


## How many of those owned are not laid.
func _left(key: Variant) -> int:
	return _owned.get(key, 0) - _things.filter(func(t: Dictionary) -> bool: return str(_key_of(t)) == str(key)).size()


## What a home laid brings: from the second on a Fork or a Bend by turns, if there were never so many before.
func _home_brings() -> void:
	var homes := _homes().size()
	if homes > _most_homes:
		_most_homes = homes
		if homes > 1:
			_gain(QiVeinRules.FORK if homes % 2 == 0 else QiVeinRules.BEND)


## Draws blueprints of building `id` until HAND are there, in the game found, won or bought; of a home one.
func _fill_hand(id: String) -> void:
	var hand: Array = _hand.get_or_add(id, [])
	while hand.size() < (1 if id == "home" else HAND):
		hand.append(InnerFengShui.roll(def_of(id), _rng))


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
	_count(func() -> void:
		random_seed = 0
		get_tree().change_scene_to_file(back))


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

## Switches between the walk view and the build view. What was built counts when that is left.
func _show_view(build: bool) -> void:
	if _building and not build:
		_count(_enter_view.bind(false))
	else:
		_enter_view(build)


## The build view opens on the whole land.
func _enter_view(build: bool) -> void:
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
	_stream.visible = not build
	_stream.show_vein(_look().vein)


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
	_signs.queue_redraw()
	_show_ghosts()
	_info.text = _info_at(_hovered()) if _building and not _over_ui() else ""
	_info.get_parent_control().visible = _info.text != ""
	var risks := _risks(_seen()).size() if _building else 0
	_danger.text = "In danger: %d" % risks
	_danger.get_parent_control().visible = risks > 0
	_light_arrays()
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
	for h in _homes():
		if not h.own.is_empty() and not h.roam.is_empty():
			Roamer.roam(h.roam, delta, _rng, _t, func(p: Vector2, _w: Dictionary) -> bool: return _roomy(h, p))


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
	elif event.is_action_pressed(&"inner_talk"):
		var there := _thing_at(_hovered())
		if there.get("id", "") == "heart":
			_open_heart()
		elif there.get("id", "") == "home":
			_open_residents(there)
	elif event.is_action_pressed(&"inner_rotate") and _tool.kind == "deco" and def_of(_tool.id).has("turn"):
		_tool.id = def_of(_tool.id).turn
		_cursor.queue_redraw()
	elif event.is_action_pressed(&"inner_rotate") and _tool.kind == "land":
		_turns = (_turns + 1) % 4
	elif event.is_action_pressed(&"inner_rotate") and _building:
		var turned := _thing_at(_hovered()) if _tool.kind != "move" else _held
		if not turned.has("turn"):
			turned = _carried()
		if turned.has("turn"):
			_turn(turned)
	elif event.is_action_pressed(&"inner_place") and _tool.kind != "":
		_place(_hovered())
	elif event.is_action_pressed(&"inner_place") and _building:
		if not _thing_at(_hovered()).is_empty():
			_take_up(_thing_at(_hovered()))
	elif event.is_action_released(&"inner_place"):
		_painting = false
	elif event.is_action_pressed(&"inner_remove") and _building:
		if not _held.is_empty() or not _remove(_hovered()):
			_drop_tool()
	else:
		return
	get_viewport().set_input_as_handled()


## Back to the pointer.
func _drop_tool() -> void:
	if _tool.kind != "":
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
		"home" when _thing_at(c).get("id", "") == "home":
			_open_residents(_thing_at(c))
		"deco" when def_of(_tool.id).has("edge"):
			var e := _hovered_edge()
			_lay_fence(e.at, e.flat, false)
		"home", "building", "deco", "qi":
			_lay(c)
		"move":
			_set_down(c)


## Takes away what is under `c`: a fence or a thing. What is counted or a blueprint is at hand again.
func _remove(c: Vector2i) -> bool:
	var e := _hovered_edge()
	var f := _fence_at(e.at, e.flat)
	if f >= 0 and e.near:
		_fences[f].node.queue_free()
		_fences.remove_at(f)
		_save()
		return true
	var t := _thing_at(c)
	if t.is_empty():
		return false
	if t.id == "heart":
		_say("The Heart always stands; it can only be moved.")
		return true
	if t.id == "home":
		_send_away(t)
	_drop(t)
	if t.id == "spring":
		_springs.append(_bare(t))
	elif not t.wishes.is_empty():                # its blueprint comes back, with the same wishes
		var hand: Array = _hand.get_or_add(t.id, [])
		hand.push_front(t.wishes)
		if t.id != "home":
			hand.resize(mini(hand.size(), HAND_MOST))
	_sync_tool()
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
	var building := _thing_at(at)
	if building != {} and building == _thing_at(other):
		return false
	return _fence_at(at, flat) < 0 and not _tamer_on_base(_fence_base(at, flat))


func _lay_fence(at: Vector2i, flat: bool, quiet: bool) -> void:
	if not _fits_fence(at, flat):
		if not quiet:
			_say("A fence does not fit there.")
		return
	var node: Node2D
	if flat:
		node = _picture_node(Vector2i.ONE, _picture("deco_fence", Vector2(FENCE_WIDE, 0.1), 0.7, def_of("fence").color), at + Vector2i.UP, FENCE_WIDE)
	else:
		node = _picture_node(Vector2i.ONE, _picture("deco_fence_side", Vector2(0.1, 1.0), 0.7, def_of("fence").color), at,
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


## Lays the chosen ground on `c`: no water under what stands or the tamer.
func _lay_ground(c: Vector2i) -> void:
	var g := _ground_def(_tool.id)
	if g == {} or not _is_land(c) or _ground_index(c) == GROUNDS.find(g):
		return
	if GROUNDS.find(g) == WATER and (_thing_at(c).get("id", "piece") != "piece" or _tamer_on(Rect2i(c, Vector2i.ONE))):
		return
	_ground_layer.set_cell(c, 0, Vector2i(GROUNDS.find(g), 0))
	_ground.set_ground(c, GROUNDS.find(g))
	_save()


# ---------------------------------------------------------------- homes

## Whether two can hatch here: a Pagoda touches this home and another, and somebody lives in both.
func _can_hatch(home: Dictionary) -> bool:
	return _partner(home) != {}


## Who lives in the other home at a Pagoda beside `home`, or {}.
func _partner(home: Dictionary) -> Dictionary:
	if home.own.is_empty():
		return {}
	for pagoda in _things.filter(func(t: Dictionary) -> bool: return t.id == "pagoda"):
		var around := _homes().filter(func(h: Dictionary) -> bool: return not h.own.is_empty() and _touch(pagoda, h))
		if around.any(func(h: Dictionary) -> bool: return is_same(h, home)) and around.size() > 1:
			return around.filter(func(h: Dictionary) -> bool: return not is_same(h, home))[0].own
	return {}


func _touch(a: Dictionary, b: Dictionary) -> bool:
	var r := _rect_of(b)
	return QiVeinRules.ring({at = a.at, size = def_of(a.id).size}).any(func(c: Vector2i) -> bool: return r.has_point(c))


func _hatch(home: Dictionary) -> void:
	_pasture.append(Growth.fresh([home.own, _partner(home)][_rng.randi_range(0, 1)].species, _rng))


## A positive home brings its monster to the last step before its next breakthrough. The breakthrough and all the choices
## earned along the way are still the player's to make.
func _catch_up_rank() -> int:
	return maxi(0, (Growth.stage_of(_tamer) - 1) * NxContent.STEPS - 1)


func _catch_up_text() -> String:
	return "Catch up to " + Growth.rank_of({rank = _catch_up_rank()})


## Whether who lives in `home` can catch up: the home is positive and it is behind.
func _learns(home: Dictionary) -> bool:
	return not home.own.is_empty() and home.own.rank < _catch_up_rank() and _is_positive(home)


## Opens the list of a home: who lives there, to speak to or to be sent to the pasture; who comes from there or from
## another home; and a new monster of every species, those first for whom the vein and the Qi Relic are there.
func _open_residents(home: Dictionary) -> void:
	_choosing = home
	var menu := _species_menu
	menu.clear()
	if not home.own.is_empty():
		menu.add_separator(Growth.name_of(home.own))
		menu.add_item("Its tree", OPEN_CARD)
		if _learns(home):
			menu.add_item(_catch_up_text(), CATCH_UP)
		if _can_hatch(home):
			menu.add_item("Hatch to pasture (test)", HATCH)
		menu.add_item("To the pasture", SEND_AWAY)
	menu.add_separator("From the pasture")
	for k in _pasture.size():
		var g := _pasture[k]
		menu.add_item("%s  (%s, %s, %s, %d choices left)" % [Growth.name_of(g), _element_name(g.species), NxContent.TALENT_NAMES[g.talent - 1], Growth.rank_of(g), Growth.left(g)], FROM_PASTURE + k)
	var others := _elsewhere(home)
	if not others.is_empty():
		menu.add_separator("From another home" + ("" if home.own.is_empty() else ": the two change places"))
	for k in others.size():
		menu.add_item("%s  (%s)" % [Growth.name_of(others[k].own), _place_of(others[k].own).trim_prefix("Home: ")], FROM_HOME + k)
	var beside := {}                              # the Elements and the Qi Relics that are there already
	var stand := _stand_of(home, _look())
	if stand.home.under >= 0:
		beside[stand.home.under] = true
	for c in QiVeinRules.ring(stand.home):
		if _look().vein.cells.has(c):
			beside[_look().vein.cells[c].element] = true
		beside[_look().board.things.get(c, "")] = true
	var rows: Array = []
	for id in NxContent.species_ids():
		var sp := NxContent.species(id)
		var vein := beside.has(InnerFengShui.element_of({id = "home", own = {species = id}}))
		var relic := beside.has(InnerFengShui.wishes_of({id = "home", wishes = home.wishes, own = {species = id}})[1].id)
		rows.append([-int(vein) - int(relic), sp.display_name, sp, "  its vein ✓" if vein else "", "  its %s ✓" % QiGardenRules.THING_WORD if relic else ""])
	rows.sort_custom(func(a: Array, b: Array) -> bool: return a[0] < b[0] or (a[0] == b[0] and a[1] < b[1]))
	menu.add_separator("A new monster (test)")
	for n in rows.size():
		var sp: NxMonster = rows[n][2]
		menu.add_item("%s  (%s, %s)%s%s" % [sp.display_name, _kin_name(sp.kin), _element_name(sp.id), rows[n][3], rows[n][4]], n)
		menu.set_item_metadata(menu.item_count - 1, sp.id)
	menu.position = Vector2i(get_viewport().get_mouse_position()) + Vector2i(12, 12)
	menu.reset_size()
	menu.popup()


func _species_chosen(id: int) -> void:
	var home := _choosing
	if id == OPEN_CARD:
		_card.open(home.own)
		return
	elif id == HATCH:
		_hatch(home)
	elif id == CATCH_UP:
		if _learns(home):
			home.own.rank = _catch_up_rank()
	elif id == SEND_AWAY:
		_send_away(home)
	elif id >= FROM_HOME:
		var from: Dictionary = _elsewhere(home)[id - FROM_HOME]
		var other: Dictionary = home.own
		_settle(home, from.own)
		_settle(from, other)
	else:
		var who: Dictionary
		if id >= FROM_PASTURE:
			who = _pasture.pop_at(id - FROM_PASTURE)
		else:
			who = Growth.fresh(_species_menu.get_item_metadata(_species_menu.get_item_index(id)), _rng)
		_send_away(home)
		_settle(home, who)
	_save()


## Who lives in `home` goes to the pasture.
func _send_away(home: Dictionary) -> void:
	if not home.own.is_empty():
		_pasture.append(home.own)
		_settle(home, {})


## Lets `who` (`Growth`) live in `home`, in place of the one there; with {} nobody. The first of its Element brings its
## Lantern, the first of its Kin its Qi Relic (one of the Void the one it likes).
func _settle(home: Dictionary, who: Dictionary) -> void:
	home.own = who
	_looks.clear()                                # they know who lives where
	var element := InnerFengShui.element_of(home)
	if element >= 0 and not _owned.has(QiVeinRules.LANTERN + element):
		_gain(QiVeinRules.LANTERN + element)
	var relic: String = InnerFengShui.wishes_of(home)[1].id
	if relic != "" and not _owned.has(relic):
		_gain(relic)
	_show_thing(home)


## Takes the figure of a monster off the land, with the outline that shows it behind things.
func _free_figure(home: Dictionary) -> void:
	var node: Node2D = home.get("figure")
	if node == null:
		return
	if _ghost_of.has(node):
		_ghost_of[node].queue_free()
		_ghost_of.erase(node)
	node.queue_free()
	home.figure = null


## Puts the figure of who lives in `home` beside it.
func _show_figure(home: Dictionary) -> void:
	_free_figure(home)
	if home.own.is_empty():
		return
	var species: StringName = home.own.species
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
	home.figure = f
	f.position = (Vector2(home.at) + Vector2(1.0, 2.35)) * _t          # before its door, where nothing else has room
	var spots := QiVeinRules.ring({at = home.at, size = def_of("home").size}).map(func(c: Vector2i) -> Vector2: return Walker.feet_of(c) * _t)
	spots.sort_custom(func(a: Vector2, b: Vector2) -> bool: return a.distance_to(f.position) < b.distance_to(f.position))
	for spot: Vector2 in spots:
		if _roomy(home, spot):
			f.position = spot
			break
	if f.has_method("face"):
		f.face(Vector2(0, 1), true)
	home.roam = {}
	if f is BodyFigure:
		home.roam = Roamer.fresh(_rng)
		home.roam.node = f


## Whether who lives in `home` may stand at the point `p` (pixels): on land near its home, clear of what stands; on
## water only one of the Aquatic Kin.
func _roomy(home: Dictionary, p: Vector2) -> bool:
	var at := p / _t
	var c := Vector2i(at.floor())
	if not Rect2(_rect_of(home)).grow(ROAM).has_point(at) or not _is_land(c):
		return false
	if _ground_index(c) == WATER and NxContent.species(home.own.species).kin != &"kin_aquatic":
		return false
	return not _solids().any(func(base: Rect2) -> bool: return base.grow(0.15).has_point(at))


# ---------------------------------------------------------------- growing

## What helps `g` (`fits` of `Growth`) as everything stands in `look`. The tamer has a rise by a Pavilion that stands, and
## another if one is positive.
func _fits_for(g: Dictionary, look := _look()) -> Dictionary:
	if Growth.is_tamer(g):
		var pavilions: Array = look.stand.filter(func(s: Dictionary) -> bool: return s.thing.id == "pavilion")
		return {harmony = int(not pavilions.is_empty()) + int(pavilions.any(func(s: Dictionary) -> bool: return s.state.mood > 0))}
	if g.get("heart", false):
		return Growth.HEART_FITS
	return {home = look.stand.any(func(s: Dictionary) -> bool: return is_same(s.thing.get("own"), g) and s.state.mood > 0)}


## Who would lose something if all stayed as in `look`: {who, n (`Growth.at_risk`)}.
func _risks(look := _look()) -> Array:
	return _growing().map(func(g: Dictionary) -> Dictionary: return {who = g, n = Growth.at_risk(g, _fits_for(g, look))}).filter(
			func(r: Dictionary) -> bool: return r.n > 0)


## The world counts as it stands, and then `then` is done. Asks first if somebody loses something by it.
func _count(then := Callable()) -> void:
	var risks := _risks()
	if not risks.is_empty():
		_ask(risks, then)
		return
	_apply()
	_keep()
	if then.is_valid():
		then.call()


## What helps everyone now is what it has: who is at risk loses it.
func _apply() -> void:
	for g: Dictionary in _growing():
		Growth.at_home(g, _fits_for(g))
	_kept = _state()


## Names who loses what: go on, go back to the world as it last counted, or, in the build view, build on.
func _ask(risks: Array, then: Callable) -> void:
	_painting = false
	var lines: Array[String] = []
	var who := risks.filter(func(r: Dictionary) -> bool: return not Growth.is_tamer(r.who)).map(func(r: Dictionary) -> String:
		return "%s (%d)" % [Growth.name_of(r.who), r.n])
	if not who.is_empty():
		lines.append("Without a positive home or the Heart, all choices are lost and made anew:\n" + ", ".join(who))
	if Growth.is_tamer(risks[0].who):
		lines.append("Without its Pavilion the tamer loses %d %s, the last learned first." % [risks[0].n, "rise" if risks[0].n == 1 else "rises"])
	var ask := ConfirmationDialog.new()
	ask.theme = theme
	ask.title = "Lose what was learned?"
	ask.dialog_text = "\n\n".join(lines)
	ask.dialog_autowrap = true
	ask.min_size = Vector2i(860, 0)
	ask.ok_button_text = "Go on"
	ask.confirmed.connect(func() -> void:
		ask.queue_free()
		_card.close()
		_apply()
		_keep()
		if then.is_valid():
			then.call())
	var undo := func() -> void:
		ask.queue_free()
		_card.close()
		_lay_state(_kept)
		_keep()
		_enter_view(false)
	if _building:
		ask.cancel_button_text = "Keep building"
		ask.canceled.connect(ask.queue_free)
		ask.add_button("Take all changes back", true).pressed.connect(undo)
	else:
		ask.cancel_button_text = "Undo"
		ask.canceled.connect(undo)
	add_child(ask)
	ask.popup_centered()
	ask.get_cancel_button().grab_focus()          # the key that confirms loses nothing


# ---------------------------------------------------------------- feng shui

## How everything stands (`InnerFengShui.look`).
func _look() -> Dictionary:
	return _look_at(_things, [])


## The same with other things, or with more land; worked out once for each.
func _look_at(things: Array, more: Array) -> Dictionary:
	var land := _ground_layer.get_used_cells()
	var key := hash([land.size(), more, things.map(func(t: Dictionary) -> Array:
		return [t.id, t.at, t.wishes, t.get("turn", 0), t.get("strength", 0), t.get("element", 0), t.get("kind", 0), t.get("own", {}).get("species", "")])])
	if not _looks.has(key):
		if _looks.size() > 30:
			_looks.clear()
		_looks[key] = InnerFengShui.look(things, land + more)
	return _looks[key]


## How everything would stand if what the pointer carries were set down under it; as it is where it has no room there.
func _seen() -> Dictionary:
	if not _building or _over_ui():
		return _look()
	var c := _hovered()
	if _tool.kind == "land":
		var squares := _piece_squares(c)
		return _look_at(_things, squares if _piece_fits(squares) else [])
	var thing := _carried()
	if thing.is_empty() or def_of(thing.id).has("edge") or not _can_drop(thing, c):
		return _look()
	var other := _swap_with(thing, c)
	var things := _things.filter(func(t: Dictionary) -> bool: return not is_same(t, thing) and (other.is_empty() or not is_same(t, other)))
	if not other.is_empty():
		things.append(_at(other, thing.at))
	things.append(_at(thing, _drop_square(thing, c)))
	return _look_at(things, [])


## A thing as it would be at another place.
func _at(thing: Dictionary, at: Vector2i) -> Dictionary:
	var out := {wishes = [], own = {}}
	out.merge(thing, true)
	out.at = at
	return out


func _stand_of(thing: Dictionary, look: Dictionary) -> Dictionary:
	for s: Dictionary in look.stand:                     # the thing there may be a copy: no two are at one place
		if s.thing.id == thing.get("id") and s.thing.at == thing.get("at"):
			return s
	return {}


func _is_positive(thing: Dictionary) -> bool:
	return _stand_of(thing, _look()).state.mood > 0


# ---------------------------------------------------------------- who lives where


## The home `g` lives in, or {}.
func _home_of(g: Dictionary) -> Dictionary:
	for h in _homes():
		if is_same(h.own, g):
			return h
	return {}


func _homes() -> Array[Dictionary]:
	return _things.filter(func(t: Dictionary) -> bool: return t.id == "home")


## The other homes where somebody lives.
func _elsewhere(home: Dictionary) -> Array[Dictionary]:
	return _homes().filter(func(h: Dictionary) -> bool: return not is_same(h, home) and not h.own.is_empty())


## Shows in the build view where `g` lives.
func _show_who(g: Dictionary) -> void:
	_show_view(true)
	_shown = _home_of(g)
	_build_mid = Vector2(_rect_of(_shown).get_center()) * _t
	_build_scale = maxf(_fit_scale(), BUILD_ZOOM_MOST * 0.5)
	_place_camera()
	_say("%s lives here." % Growth.name_of(g))


## Puts the tamer beside `g`.
func _go_to(g: Dictionary) -> void:
	_count(func() -> void:
		var at := Vector2i((_home_of(g).figure.position / _t).floor())
		_walker.pos = Walker.feet_of(_free_square(at + Vector2i.DOWN))
		_player.position = Glide.on_pixels(_walker.pos * _t * _walk_zoom, get_viewport()) / _walk_zoom
		_enter_view(false))


func _place_of(g: Dictionary) -> String:
	if Growth.is_tamer(g):
		return "The tamer of this world"
	if g.get("heart", false):
		return "Bound to the Heart of the World"
	var home := _home_of(g)
	if home.is_empty():
		return "On the pasture, without a home"
	return "Home: %s, harmony %d" % [QiVeinRules.MOODS[_stand_of(home, _look()).state.mood + 1], _stand_of(home, _look()).state.harmony]


## Everyone who grows: the tamer, the monsters with a home, those on the pasture.
func _growing() -> Array:
	return [_tamer] + _homes().map(func(h: Dictionary) -> Dictionary: return h.own).filter(func(g: Dictionary) -> bool: return not g.is_empty()) + _pasture


## Whom the tamer can speak to where it stands: {own} the nearest monster, {heart}, or {}.
func _talk_to() -> Dictionary:
	var best := {}
	var near := TALK
	for h in _homes():
		if h.own.is_empty():
			continue
		var d: float = (h.figure.position / _t).distance_to(_walker.pos)
		if d < near:
			near = d
			best = {own = h.own}
	if best.is_empty() and Rect2(_rect_of(_heart())).grow(TALK / 2.0).has_point(_walker.pos):
		return {heart = true}
	return best


func _open_heart() -> void:
	_card.open_list("The Heart of the World", _growing())


## The Heart stands from the start: where it is missing it is laid on the nearest squares with room.
func _ensure_heart(near: Vector2i) -> void:
	if not _heart().is_empty():
		return
	var best := Vector2i.ZERO
	var dist := INF
	for c in _ground_layer.get_used_cells():
		if Vector2(c - near).length() < dist and _finds_room("heart", c):
			dist = Vector2(c - near).length()
			best = c
	if dist < INF:
		_put({id = "heart"}, best)
		_turn_to_room()


## Turns a Heart laid without the player to where its vein runs longest.
func _turn_to_room() -> void:
	var turns := range(4).map(func(turn: int) -> Array:
		_heart().turn = turn
		return [-_look().vein.cells.size(), turn])
	_heart().turn = turns.min()[1]


func _heart() -> Dictionary:
	for t in _things:
		if t.id == "heart":
			return t
	return {}


# ---------------------------------------------------------------- what stands


## The upper left square of thing `id` with its middle under `c`.
func _corner(id: String, c: Vector2i) -> Vector2i:
	var s: Vector2i = def_of(id).size
	if id == "array":
		return c - s / 2
	return c - Vector2i((s.x - 1) / 2, s.y - 1)


## Whether thing `id` may stand with its upper left square at `at`: on land, on no water, on nothing else but `mine` and
## not on the tamer. A piece of the vein is flat: it may lie in water and under the tamer. An array needs that for its
## four anchors alone, and overlaps no other.
func _finds_room(id: String, at: Vector2i, mine := {}) -> bool:
	var r := Rect2i(at, def_of(id).size)
	if id == "array":
		return _anchors(r).all(func(c: Vector2i) -> bool:
			return _is_land(c) and _ground_index(c) != WATER and (_thing_at(c).is_empty() or is_same(_thing_at(c), mine))) and not _things.any(
			func(t: Dictionary) -> bool: return t.id == "array" and not is_same(t, mine) and _rect_of(t).intersects(r))
	var flat := id == "piece"
	if not flat and _tamer_on(r):
		return false
	for f in _fences:
		# a fence inside the footprint, not one along its edge
		if r.has_point(f.at) and (f.at.y > r.position.y if f.flat else f.at.x > r.position.x):
			return false
	for y in range(r.position.y, r.end.y):
		for x in range(r.position.x, r.end.x):
			var c := Vector2i(x, y)
			if not _is_land(c) or _ground_index(c) == WATER and not flat:
				return false
			var there := _thing_at(c)
			if not there.is_empty() and not is_same(there, mine):
				return false
	return true


## Lays what the tool has in hand, with the pointer on `c`. A click on a piece of the vein turns it instead.
func _lay(c: Vector2i) -> void:
	var thing := _fresh_thing()
	if _tool.kind == "qi" and _thing_at(c).get("id", "") == "piece":
		_turn(_thing_at(c))
		return
	if thing.is_empty():
		_say("Choose below what to lay.")
		return
	if not _finds_room(thing.id, _corner(thing.id, c)):
		_say("It does not fit there.")
		return
	if _key_of(thing) != null and _left(_key_of(thing)) < 1:
		_say("None left.")
		return
	var laid := _put(thing, _corner(thing.id, c))
	if _has_blueprints(_tool.kind):
		_hand[_tool.id].remove_at(_blueprint)
		_fill_hand(_tool.id)
		_blueprint = 0
	elif thing.id == "spring":
		_springs.erase(thing)
		_qi_hand = {}
	elif _key_of(thing) != null and _left(_key_of(thing)) < 1:
		_qi_hand = {}
	if laid.id == "home":
		_home_brings()
	_sync_tool()
	_save()
	if laid.id == "home":
		_open_residents(laid)


## Puts `thing` ({id and what it keeps}) with its upper left square at `at`; whether it has room is asked before.
func _put(thing: Dictionary, at: Vector2i) -> Dictionary:
	var t := _at(thing.duplicate(true), at)
	if t.id == "heart":
		t.merge({turn = 0, strength = InnerFengShui.HEART})
	elif t.wishes.is_empty() and (t.id == "home" or not def_of(t.id) in DECO + FLOWING + RELICS):
		t.wishes = InnerFengShui.roll(def_of(t.id), _rng)
	_things.append(t)
	_show_thing(t)
	return t


## Takes a thing off the land.
func _drop(t: Dictionary) -> void:
	_things.remove_at(_things.find_custom(func(x: Dictionary) -> bool: return is_same(x, t)))
	_free_figure(t)
	t.node.queue_free()


## The name of a thing, with what tells it from others of its kind.
func _name_of(t: Dictionary) -> String:
	match t.id:
		"piece": return QiVeinRules.kind_name(t.kind)
		"spring": return "%s Spring" % QiVeinRules.ELEMENTS[t.element]
		"home" when not t.get("own", {}).is_empty(): return "home of %s" % Growth.name_of(t.own)
	return def_of(t.id).name


## Makes the picture of a thing anew where it stands, and the figure of who lives in it: every home looks alike, the
## figure before it tells whose it is. A piece of the vein has none: it is drawn with the ground.
func _show_thing(t: Dictionary) -> void:
	if t.has("node"):
		t.node.queue_free()
	if t.id == "piece":
		t.node = Node2D.new()
		_stage.add_child(t.node)
		_overlay.queue_redraw()
		return
	if t.id == "array":
		_show_array(t, _array_element(t, _look()))
		return
	var def := def_of(t.id)
	var kind := "deco" if DECO.has(def) else "building"
	var picture := "%s_%s" % [kind, "furnace" if t.id == "forge" else t.id]
	var color: Color = def.color
	var title: String = def.name
	if t.id == "spring":
		color = QiDrawing.tone(t.element)
		title = _name_of(t)
	elif t.id == "home" and not t.own.is_empty():
		title = "Home of %s" % Growth.name_of(t.own)
	elif RELICS.has(def):
		picture = "landmark_" + t.id.trim_prefix("kin_")
	var wide: float = def.get("wide", float(def.size.x))
	var made := _has_picture(picture)
	if not made:
		wide = minf(wide, def.size.x)
	var deep := minf(wide, def.size.y) if def.has("wide") else float(def.size.y)
	if t.id == "bench_side":
		deep = def_of("bench").wide
	t.node = _picture_node(def.size, _picture(picture, Vector2(wide, deep), def.get("high", HIGH[kind]), color), t.at, wide, true,
			MOTION.get(t.id, {}) if made else {})
	if not made:
		Placeholder.name_it(t.node, t.node.get_child(0), title, _t)
	_put_shadow(t.node, def.size.x * _t / 2.0, wide * _t)
	_stage.add_child(t.node)
	if t.id == "home":
		_show_figure(t)


## The Element of the array `t` as all stands in `look`; NONE too where it is another place there.
func _array_element(t: Dictionary, look: Dictionary) -> int:
	for a: Dictionary in look.arrays:
		if a.area.position == t.at:
			return a.element
	return QiVeinRules.NONE


## Shows every array in the Element it has now, or would have with what the pointer carries set down.
func _light_arrays() -> void:
	var look := _seen()
	for t in _things:
		if t.id == "array" and t.lit != _array_element(t, look):
			_show_array(t, _array_element(t, look))


## Puts up an array: its four anchors and, with an Element, its sky over the area. Its lines lie on the ground
## (`_draw_overlay`).
func _show_array(t: Dictionary, element: int) -> void:
	if t.has("node"):
		t.node.queue_free()
	t.lit = element
	t.node = Node2D.new()
	t.node.y_sort_enabled = true                  # its anchors sort with everything else
	t.node.modulate.a = HELD if is_same(t, _held) else 1.0
	_stage.add_child(t.node)
	for c in _anchors(_rect_of(t)):
		var anchor := _picture_node(Vector2i.ONE, _picture("array_anchor", Vector2(ANCHOR_WIDE, ANCHOR_WIDE), ANCHOR_HIGH, Color(0.7, 0.7, 0.68)), c, ANCHOR_WIDE)
		anchor.modulate = Color.WHITE.lerp(_array_tone(element), ANCHOR_TINT)
		t.node.add_child(anchor)
	if element >= 0:
		var frame := _frame_of(_rect_of(t))
		t.node.add_child(InnerSky.make(QiVeinRules.ELEMENTS[element].to_lower(), Rect2(frame.position * _t, frame.size * _t), _t))
	_overlay.queue_redraw()


static func _array_tone(element: int) -> Color:
	return QiDrawing.tone(element) if element >= 0 else UNLIT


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


## Sets the shadow of the sun on everything that stands: `dir` the screen direction the shadows fall
## to, `reach` how far beyond their round part (a share of the picture's width), `dark` how dark (1 is by day).
func _set_sun(dir: Vector2, reach: float, dark: float) -> void:
	_sun_dir = dir.normalized()
	_sun_reach = reach
	_sun_dark = dark
	for t: Dictionary in _things:
		var shadow := (t.node as Node2D).get_node_or_null("Shadow") as Sprite2D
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


## The home that changes places with the home `thing` if that is set down on `c`, or {}.
func _swap_with(thing: Dictionary, c: Vector2i) -> Dictionary:
	var there := _thing_at(c)
	return there if thing.id == "home" and is_same(thing, _held) and there.get("id", "") == "home" and not is_same(there, thing) else {}


## The upper left square `thing` gets if it is set down with the pointer on `c`.
func _drop_square(thing: Dictionary, c: Vector2i) -> Vector2i:
	var other := _swap_with(thing, c)
	return _corner(thing.id, c) if other.is_empty() else other.at


func _can_drop(thing: Dictionary, c: Vector2i) -> bool:
	return not _swap_with(thing, c).is_empty() or _finds_room(thing.id, _corner(thing.id, c), thing)


## Takes up a thing; it stands where it is until it is set down.
func _take_up(thing: Dictionary) -> void:
	_choose("", "")
	_tool.kind = "move"
	_held = thing
	_held.node.modulate.a = HELD
	_sync_tool()


## Sets down what is held, with the pointer on `c`: one step, after which it is looked at once what the change costs.
func _set_down(c: Vector2i) -> void:
	var thing := _held
	if not _can_drop(thing, c):
		_say("It does not fit there.")
		return
	var other := _swap_with(thing, c)
	var from: Vector2i = thing.at
	thing.at = _drop_square(thing, c)
	if not other.is_empty():
		other.at = from
		_show_thing(other)
	_show_thing(thing)
	_choose("", "")
	_save()


## Turns what has a direction: the Heart, a spring, a Bend or a Fork.
func _turn(thing: Dictionary) -> void:
	thing.turn = (int(thing.turn) + 1) % 4
	_overlay.queue_redraw()
	if thing.has("node"):
		_save()


## What stands or lies on `c`; an array only where it has an anchor.
func _thing_at(c: Vector2i) -> Dictionary:
	for t in _things:
		if _rect_of(t).has_point(c) and (t.id != "array" or _anchors(_rect_of(t)).has(c)):
			return t
	return {}


## The squares of the anchors of an array over `r`.
static func _anchors(r: Rect2i) -> Array[Vector2i]:
	return [r.position, Vector2i(r.end.x - 1, r.position.y), Vector2i(r.position.x, r.end.y - 1), r.end - Vector2i.ONE]


## The frame of an array over `r` in squares: it runs through the bases of its anchors.
static func _frame_of(r: Rect2i) -> Rect2:
	return Rect2(Vector2(r.position) + Vector2(0.5, 0.9 - ANCHOR_BASE.y / 2.0), Vector2(r.size) - Vector2.ONE)


static func _rect_of(t: Dictionary) -> Rect2i:
	return Rect2i(t.at, def_of(t.id).size)


# ---------------------------------------------------------------- drawing

## The lines of the arrays, the edge of the land in the build view, the pieces of the vein in the walk view, over the grounds.
func _draw_overlay() -> void:
	for t in _things:
		if t.id == "array":
			_draw_array(t)
	if _building:
		_draw_edge(_overlay, _ground_layer.get_used_cells(), UiTheme.INK, 3.0)
		return
	for t in _things:
		if t.id == "piece":
			_draw_stone(t)


## The area of an array: lines of light round it, in the build view a very faint tint over it; a bright core with soft halos of falling strength
## towards the inside. Without an Element the lines are dark.
func _draw_array(t: Dictionary) -> void:
	var tone := _array_tone(t.lit)
	var w := _t / TILE
	var frame := _frame_of(_rect_of(t))
	var box := Rect2(frame.position * _t, frame.size * _t)
	if _building:
		_overlay.draw_rect(box, Color(tone, 0.10))
	if t.lit < 0:
		_overlay.draw_rect(box, Color(tone, 0.85), false, 2.5 * w)
		return
	for k in 4:
		_overlay.draw_rect(box.grow(-float(k) * 3.0 * w), Color(tone.lightened(0.3), 0.07 * (4 - k)), false, 3.0 * w)
	_overlay.draw_rect(box, Color(tone.lightened(0.6), 0.85), false, 1.5 * w)


## A piece of the vein as it lies in the ground: a flat round stone with the arrow of its course cut in, or a Lantern's
## with the colour of its Element.
func _draw_stone(t: Dictionary) -> void:
	var at := (Vector2(t.at) + Vector2(0.5, 0.5)) * _t
	var flat := Vector2(1.0, 0.72)
	_overlay.draw_set_transform(at, 0.0, flat * _t)
	_overlay.draw_circle(Vector2(0, 0.05), 0.25, Color(0.13, 0.14, 0.13, 0.55))
	_overlay.draw_circle(Vector2.ZERO, 0.24, STONE.darkened(0.35))
	_overlay.draw_circle(Vector2(0, -0.02), 0.215, STONE)
	if t.kind >= QiVeinRules.LANTERN:
		var tone := QiDrawing.COLORS[t.kind - QiVeinRules.LANTERN].lerp(InnerStream.GREY, InnerStream.MUTED)
		_overlay.draw_circle(Vector2(0, -0.02), 0.14, tone.darkened(0.3))
		_overlay.draw_circle(Vector2(0, -0.02), 0.10, tone.lightened(0.25))
	else:
		var cut := STONE.darkened(0.55)
		var dir := Vector2(QiVeinRules.DIRS[t.turn])
		var side := dir.orthogonal()
		var mid := Vector2(0, -0.02)
		if t.kind == QiVeinRules.FORK:
			_overlay.draw_line(mid - side * 0.15, mid + side * 0.15, cut, 0.045)
		_overlay.draw_line(mid - dir * (0.0 if t.kind == QiVeinRules.FORK else 0.15), mid + dir * 0.06, cut, 0.045)
		_overlay.draw_colored_polygon(PackedVector2Array([mid + dir * 0.17, mid + dir * 0.03 + side * 0.09, mid + dir * 0.03 - side * 0.09]), cut)
	_overlay.draw_set_transform(Vector2.ZERO)


## In the build view: the vein, its pieces and springs, the Qi Relics and the arrays, and the wishes of homes and buildings, as they
## would stand with what the pointer carries set down. Drawn in squares of `QiDrawing.CELL`.
func _draw_signs() -> void:
	if not _building:
		return
	var qi := _seen()
	QiDrawing.course(_signs, qi.board, qi.vein, Time.get_ticks_msec() / 1000.0)
	for at: Vector2i in qi.board.sources:
		_draw_source(at, qi.board.sources[at])
	for at: Vector2i in qi.pieces:
		QiDrawing.piece(_signs, at, qi.pieces[at], 1.0)
	for at: Vector2i in qi.vein.cells:
		QiDrawing.figure(_signs, qi.vein, at)
	for relic: Dictionary in qi.relics:
		var middle := (Vector2(relic.at) + Vector2.ONE) * QiDrawing.CELL
		_signs.draw_circle(middle, 62.0, UiTheme.PAPER_LIGHT)
		_signs.draw_arc(middle, 62.0, 0.0, TAU, 40, UiTheme.INK, 4.0, true)
		QiDrawing.thing(_signs, middle, relic.id, 1.6, 1.0)
	for s: Dictionary in qi.stand:
		var r := QiVeinRules.rect_of(s.home)
		var middle := (Vector2(r.position) + Vector2(r.size) / 2.0) * QiDrawing.CELL
		var wide := minf(2.0, minf(r.size.x, r.size.y))
		QiDrawing.base = Transform2D(0.0, Vector2(wide, wide), 0.0, middle)
		_signs.draw_set_transform_matrix(QiDrawing.base)
		QiDrawing.card(_signs, Vector2.ZERO, qi.board, s.home, s.state)
		QiDrawing.base = Transform2D.IDENTITY
		_signs.draw_set_transform_matrix(QiDrawing.base)
		var who: Dictionary = _tamer if s.thing.id == "pavilion" else s.thing.own
		if not who.is_empty() and Growth.at_risk(who, _fits_for(who, qi)) > 0:
			_draw_danger(middle + Vector2(r.size.x, -r.size.y) * QiDrawing.CELL / 2.0 + Vector2(20, 0))
		var title: String = Growth.name_of(s.thing.own) if not s.thing.own.is_empty() else def_of(s.thing.id).name
		QiDrawing.words(_signs, middle - Vector2(0, 41.0 * wide + 8.0), title, 30, UiTheme.INK)
	for a: Dictionary in qi.arrays:
		var frame := _frame_of(a.area)
		var box := Rect2(frame.position * QiDrawing.CELL, frame.size * QiDrawing.CELL)
		for over: Array in [[9.0, UiTheme.INK], [5.0, _array_tone(a.element).lightened(0.25)]]:
			_signs.draw_rect(box, over[1], false, over[0])
		QiDrawing.words(_signs, box.position + Vector2(box.size.x / 2.0, -10), _array_words(a.element), 34, UiTheme.INK)


static func _array_words(element: int) -> String:
	return "Array of %s" % QiVeinRules.ELEMENTS[element] if element >= 0 else "Array without an Element"


## The mark at a home whose monster would lose its choices, and at a Pavilion if the tamer would lose rises.
func _draw_danger(at: Vector2) -> void:
	_signs.draw_circle(at, 34.0, UiTheme.PAPER_LIGHT)
	_signs.draw_circle(at, 29.0, UiTheme.CINNABAR)
	QiDrawing.words(_signs, at + Vector2(0, 15), "!", 44, UiTheme.PAPER_LIGHT)


## Where a vein leaves: its way out with its strength, in the colour of its Element.
func _draw_source(at: Vector2i, source: Dictionary) -> void:
	var c := QiDrawing.center(at)
	var dir := Vector2(QiVeinRules.DIRS[source.turn])
	var tone := QiDrawing.tone(source.element)
	for over: Array in [[6.0, UiTheme.INK], [0.0, tone]]:
		_signs.draw_line(c, c + dir * QiDrawing.CELL / 2.0, over[1], QiDrawing.thick(source.strength) + over[0])
	_signs.draw_circle(c, 36.0, UiTheme.INK)
	_signs.draw_circle(c, 32.0, tone)
	_signs.draw_circle(c, 22.0, UiTheme.PAPER_LIGHT)
	QiDrawing.words(_signs, c + Vector2(0, 10), str(int(source.strength)), 28, UiTheme.INK)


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
		var beat := 0.5 + 0.5 * sin(Time.get_ticks_msec() / 220.0)
		_draw_edge(_cursor, _squares_of("home", _shown.at), Color(UiTheme.ACCENT, 0.6 + 0.4 * beat), 7.0)
	if _over_ui():
		return
	var c := _hovered()
	var squares: Array[Vector2i] = []
	var ok := false
	var thing := _carried()
	match _tool.kind:
		"land":
			squares = _piece_squares(c)
			ok = _piece_fits(squares)
		"ground":
			squares = [c]
			ok = _is_land(c)
		"deco" when def_of(_tool.id).has("edge"):
			var e := _hovered_edge()
			var line := Color(1, 1, 0.85, 0.9) if _fits_fence(e.at, e.flat) else Color(0.85, 0.15, 0.1, 0.9)
			var end := Vector2(e.at) + (Vector2.RIGHT if e.flat else Vector2.DOWN)
			_cursor.draw_line(Vector2(e.at) * _t, end * _t, line, 8.0)
			return
		"qi" when _thing_at(c).get("id", "") == "piece":         # a click turns it
			return
		_ when not thing.is_empty():
			squares = _squares_of(thing.id, _drop_square(thing, c))
			ok = _can_drop(thing, c)
	var color := Color(1, 1, 0.85, 0.9) if ok else Color(0.85, 0.15, 0.1, 0.9)
	for s in squares:
		_cursor.draw_rect(Rect2(Vector2(s) * _t, Vector2(_t, _t)), Color(color, 0.22))
	_draw_edge(_cursor, squares, color, 4.0)


func _squares_of(id: String, at: Vector2i) -> Array[Vector2i]:
	var out: Array[Vector2i] = []
	for y in def_of(id).size.y:
		for x in def_of(id).size.x:
			out.append(at + Vector2i(x, y))
	return out


## What is carried or lies on `c`, in words: how it stands, or would stand, with its wishes; the vein there, the ground.
func _info_at(c: Vector2i) -> String:
	var qi := _seen()
	var thing := _carried()
	if thing.is_empty():
		thing = _thing_at(c)
	else:
		for s: Dictionary in qi.stand:                   # the one carried is a copy there, at the end
			if s.thing.id == thing.id and s.thing.at == _drop_square(thing, c):
				thing = s.thing
	var stand := _stand_of(thing, qi)
	if not stand.is_empty():
		var out := "%s: %s, harmony %d." % [_name_of(thing).left(1).to_upper() + _name_of(thing).substr(1), QiVeinRules.MOODS[stand.state.mood + 1], stand.state.harmony]
		out += QiGardenRules.report(qi.board, stand.home, stand.state)
		if stand.home.under >= 0:
			out += "\nIn an array of %s: that counts as a vein of it beside it." % QiVeinRules.ELEMENTS[stand.home.under]
		if thing.id in IDLE:
			out += "\nGives a monster nothing yet."
		elif thing.id == "home" and thing.own.is_empty():
			out += "\nNobody lives here."
		elif thing.id == "home":
			out += "\n⌂ entries and a second build: %s. %d choices left." % ["open" if stand.state.mood > 0 else "shut", Growth.left(thing.own)]
			var risk := Growth.at_risk(thing.own, _fits_for(thing.own, qi))
			if risk > 0:
				out += "\nIn danger: loses all %d choices when you stop building." % risk
			if _learns(thing):
				out += "\n%s in the list of the home." % _catch_up_text()
		return out
	if not _is_land(c):
		return ""
	var words: Array[String] = []
	if thing.has("strength"):
		words.append("%s: a vein leaves it with strength %d." % [_name_of(thing), thing.strength])
	elif not thing.is_empty() and thing.id != "array":
		words.append(_name_of(thing) + (", a %s: it stops the vein." % QiGardenRules.THING_WORD if QiGardenRules.THINGS.has(thing.id) else "."))
	words.append(QiVeinRules.cell_words(qi.vein, c))
	for a: Dictionary in qi.arrays:
		if a.area.has_point(c) and thing.get("id", "") != "array":
			words.append("In an " + _array_words(a.element).to_lower() + ".")
		elif a.area.has_point(c):
			words.append(_array_words(a.element) + (": all in it stands under it." if a.element >= 0 else ": no vein of one Element leads in it."))
	words.append(GROUNDS[_ground_index(c)].name)
	return "\n".join(words.filter(func(w: String) -> bool: return w != ""))


# ---------------------------------------------------------------- figures behind things

## Every figure with a model that stands behind a building or a Qi Relic shows through it as an outline, as in the
## overworld (the shader and the look are those of `WorldDemo`).
func _show_ghosts() -> void:
	_covers = _covers.filter(func(c: Dictionary) -> bool: return is_instance_valid(c.sprite))
	var figures: Array[Node2D] = [_player]
	for h in _homes():
		if not h.own.is_empty():
			figures.append(h.figure)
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
## round a thing and behind it. The pieces of the vein and the arrays lie flat.
func _solids() -> Array[Rect2]:
	var out: Array[Rect2] = []
	for t in _things:
		if not t.id in FLAT:
			out.append(_base_of(_rect_of(t)))
	for f in _fences:
		out.append(_fence_base(f.at, f.flat))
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


func _element_name(species: StringName) -> String:
	var element := NxContent.species(species).element
	return "no Element" if element == &"" else _kin_name(element)


static func def_of(id: String) -> Dictionary:
	for b in BUILDINGS + FLOWING + RELICS + DECO:
		if b.id == id:
			return b
	return {}


# ---------------------------------------------------------------- keeping

## Lays what was kept in the file over the land of the scene. Whether anything was laid.
func _load(path := SAVE) -> bool:
	var s := _read(path)
	if s.is_empty():
		return false
	_lay_state(s)
	_kept = s.get("before", {})
	return true


## What was kept in the file; {} where there is none, where it is of another version and where it names what is not in the game: then a new
## world begins (docs/architecture.md §8).
static func _read(path: String) -> Dictionary:
	var cfg := ConfigFile.new()
	if cfg.load(path) != OK or cfg.get_value("land", "version", 0) != SAVE_VERSION:
		return {}
	var s := {}
	for key in cfg.get_section_keys("land"):
		s[key] = cfg.get_value("land", key)
	return s if _known(s) and (not s.has("before") or _known(s.before)) else {}


## Whether all that stands and lives in the world `s` is in the game.
static func _known(s: Dictionary) -> bool:
	return s.things.all(func(t: Dictionary) -> bool: return not def_of(t.id).is_empty() and (t.get("own", {}).is_empty() or Growth.known(t.own))) \
			and s.pasture.all(Growth.known) and Growth.known(s.tamer)


## Lays the world `s` (`_state`) in place of the one that is there.
func _lay_state(s: Dictionary) -> void:
	s = s.duplicate(true)
	_looks.clear()
	for t: Dictionary in _things.duplicate():
		_drop(t)
	for f in _fences:
		f.node.queue_free()
	_fences.clear()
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
	_pasture.assign(s.get("pasture", []))
	_tamer = s.get("tamer", Growth.fresh_tamer())
	_hand = s.get("blueprints", {})
	_owned = s.get("owned", STOCK.duplicate())
	_springs.assign(s.get("springs", []))
	_finds = s.get("finds", [])
	_most_homes = s.get("most_homes", 0)
	_qi_hand = {}
	for t: Dictionary in s.get("things", []):
		if _finds_room(t.id, t.at):
			_put(t, t.at)
		elif not t.get("own", {}).is_empty():
			_pasture.append(t.own)
	for f: Dictionary in s.get("fences", []):
		_lay_fence(f.get("at", Vector2i.ZERO), f.get("flat", true), true)
	_walker = walker
	_overlay.queue_redraw()
	if _offers_box != null:
		_choose("", "")


## A thing without its nodes, as it is kept.
static func _bare(t: Dictionary) -> Dictionary:
	var out := t.duplicate()
	for key in ["node", "figure", "roam", "lit"]:
		out.erase(key)
	return out


## The world as it is, to keep or to go back to (`_lay_state`).
func _state() -> Dictionary:
	var grounds := {}
	for c in _ground_layer.get_used_cells():
		grounds[c] = GROUNDS[_ground_index(c)].id
	return {
		version = SAVE_VERSION,
		grounds = grounds,
		things = _things.map(_bare),
		owned = _owned,
		springs = _springs,
		most_homes = _most_homes,
		finds = _finds,
		pasture = _pasture,
		tamer = _tamer,
		blueprints = _hand,
		fences = _fences.map(func(f: Dictionary) -> Dictionary: return {at = f.at, flat = f.flat}),
	}.duplicate(true)


## After every change: while building it is only written down, else it counts.
func _save() -> void:
	if _building:
		_keep()
	else:
		_count()


## Writes the world as it is, but for a random one. While somebody would lose something, `before` holds the world as it last
## counted: read again, it is still being built (`_ready`).
func _keep() -> void:
	if random_seed == 0:
		_write()


func _write(path := SAVE) -> void:
	var s := _state()
	if not _risks().is_empty():
		s.before = _kept
	var cfg := ConfigFile.new()
	for key: String in s:
		cfg.set_value("land", key, s[key])
	cfg.save(path)
