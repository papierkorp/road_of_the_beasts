class_name QiDrawing
extends RefCounted
## How the qi vein, its pieces, the Qi Relics and the wishes are drawn in the build view of the inner world, on squares of
## `CELL` pixels.

const CELL := 88.0
const PLAIN := Color(1.0, 0.82, 0.3)
const COLORS: Array[Color] = [Color(0.86, 0.27, 0.13), Color(0.16, 0.42, 0.82), Color(0.30, 0.58, 0.20),
		Color(0.62, 0.66, 0.74), Color(0.58, 0.41, 0.20), Color(0.38, 0.76, 0.70), Color(0.62, 0.34, 0.82),
		Color(0.25, 0.20, 0.36)]

## What a caller that draws at another place and size has set as the transform of its canvas; `thing` sets its own on it.
static var base := Transform2D.IDENTITY


static func center(at: Vector2i) -> Vector2:
	return (Vector2(at) + Vector2(0.5, 0.5)) * CELL


static func tone(element: int) -> Color:
	return (PLAIN if element == QiVeinRules.NONE else UiTheme.PAPER_SHADE) if element < 0 else COLORS[element]


## The ways of the vein: into every square and out of it, first all the dark edges, then the qi, then what drifts.
static func course(canvas: CanvasItem, board: Dictionary, vein: Dictionary, time: float) -> void:
	var sources := QiVeinRules.sources(board)
	var ways: Array[Dictionary] = []
	for at: Vector2i in vein.cells:
		var cell: Dictionary = vein.cells[at]
		for dir: Vector2i in cell.ins:
			var source: Dictionary = vein.cells.get(at - dir, {})
			var spring: Dictionary = sources.get(at - dir, {})
			ways.append({from = center(at) - Vector2(dir) * CELL / 2, to = center(at), into = true,
					strength = source.arm if spring.is_empty() else spring.strength,
					color = tone((source if spring.is_empty() else spring).element)})
		for dir: Vector2i in cell.outs:
			var to := at + dir
			if vein.cells.has(to) and (vein.cells[to].ins as Array).has(dir):
				ways.append({from = center(at), to = center(at) + Vector2(dir) * CELL / 2, into = false,
						strength = cell.arm, color = tone(cell.element)})
	for w in ways:
		canvas.draw_line(w.from, w.to, UiTheme.INK, thick(w.strength) + 6.0)
		canvas.draw_circle(w.to, thick(w.strength) / 2 + 3.0, UiTheme.INK)
	for w in ways:
		canvas.draw_line(w.from, w.to, w.color, thick(w.strength))
	for at: Vector2i in vein.cells:
		var cell: Dictionary = vein.cells[at]
		if not cell.quenched:
			canvas.draw_circle(center(at), thick(cell.strength if cell.outs.size() < 2 else cell.arm) / 2, tone(cell.element))
	for w in ways:
		for phase: float in [0.0, 0.5]:
			var t := fposmod(time * 0.7 + phase, 1.0) * 2.0 - (0.0 if w.into else 1.0)
			if t >= 0.0 and t < 1.0:
				chevron(canvas, (w.from as Vector2).lerp(w.to, t), (w.to - w.from).normalized(), 4.0 + thick(w.strength) * 0.3)
	for at: Vector2i in vein.cells:
		var cell: Dictionary = vein.cells[at]
		if cell.quenched or cell.still:
			canvas.draw_circle(center(at), 24.0, UiTheme.PAPER)
			canvas.draw_arc(center(at), 24.0, 0, TAU, 32, UiTheme.CINNABAR, 5.0, true)
			cross(canvas, center(at), 10.0, UiTheme.CINNABAR)
	for at: Vector2i in vein.hits:
		for dir: Vector2i in vein.hits[at]:
			var tip := center(at) - Vector2(dir) * CELL * 0.42
			var side := Vector2(dir).orthogonal() * 17.0
			canvas.draw_colored_polygon(PackedVector2Array([tip, tip - Vector2(dir) * 24.0 + side,
					tip - Vector2(dir) * 24.0 - side]), UiTheme.CINNABAR)


static func thick(strength: int) -> float:
	return 5.0 + 2.2 * minf(strength, 12)


static func chevron(canvas: CanvasItem, at: Vector2, dir: Vector2, size: float) -> void:
	var side := dir.orthogonal() * size
	canvas.draw_polyline(PackedVector2Array([at - dir * size + side, at, at - dir * size - side]), UiTheme.PAPER_LIGHT, 3.0, true)


static func cross(canvas: CanvasItem, at: Vector2, size: float, color: Color) -> void:
	for d: Vector2 in [Vector2(1, 1), Vector2(1, -1)]:
		canvas.draw_line(at - d * size, at + d * size, color, 5.0, true)


## The strength of the vein on a square, in its corner.
static func figure(canvas: CanvasItem, vein: Dictionary, at: Vector2i) -> void:
	var cell: Dictionary = vein.cells[at]
	if not cell.quenched:
		words(canvas, Vector2(at) * CELL + Vector2(14, 21), str(cell.strength), 22, UiTheme.INK)


## A word centred on a point of its base line.
static func words(canvas: CanvasItem, at: Vector2, text: String, font_size: int, color: Color) -> void:
	var font := UiTheme.text_font(700)
	var width := font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size).x
	canvas.draw_string_outline(font, at - Vector2(width / 2, 0), text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size, 7,
			Color(UiTheme.PAPER_LIGHT, color.a))
	canvas.draw_string(font, at - Vector2(width / 2, 0), text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size, color)


static func piece(canvas: CanvasItem, at: Vector2i, piece: Dictionary, alpha: float) -> void:
	var c := center(at)
	if piece.kind >= QiVeinRules.LANTERN:
		var element: int = piece.kind - QiVeinRules.LANTERN
		canvas.draw_circle(c, 25.0, Color(UiTheme.INK, alpha))
		canvas.draw_circle(c, 21.0, Color(COLORS[element], alpha))
		canvas.draw_arc(c, 13.0, 0, TAU, 32, Color(UiTheme.PAPER_LIGHT, alpha), 3.0, true)
		words(canvas, c + Vector2(0, 40), QiVeinRules.ELEMENTS[element], 19, Color(UiTheme.INK, alpha))
		return
	var dir := Vector2(QiVeinRules.DIRS[piece.turn])
	var side := dir.orthogonal()
	var fork: bool = piece.kind == QiVeinRules.FORK
	var tile := Rect2(c - Vector2(22, 22), Vector2(44, 44))
	canvas.draw_rect(tile, Color(UiTheme.JADE if fork else UiTheme.INK_SOFT, alpha))
	canvas.draw_rect(tile, Color(UiTheme.INK, alpha), false, 3.0)
	var light := Color(UiTheme.PAPER_LIGHT, alpha)
	canvas.draw_line(c - dir * (0.0 if fork else 16.0), c + dir * 6.0, light, 6.0)
	if fork:
		canvas.draw_line(c - side * 18.0, c + side * 18.0, light, 6.0)
	canvas.draw_colored_polygon(PackedVector2Array([c + dir * 20.0, c + dir * 4.0 + side * 12.0, c + dir * 4.0 - side * 12.0]), light)


## A home as a card: its Element on top, below what it likes and what it dislikes; what is met is filled and marked.
static func card(canvas: CanvasItem, at: Vector2, board: Dictionary, home: Dictionary, state: Dictionary) -> void:
	var ring: Color = [UiTheme.CINNABAR, UiTheme.INK_SOFT, UiTheme.JADE][state.mood + 1]
	var tile := Rect2(at - Vector2(41, 41), Vector2(82, 82))
	canvas.draw_rect(tile, UiTheme.PAPER_LIGHT)
	var color := tone(home.element)
	var band := Rect2(at + Vector2(-39, -39), Vector2(78, 30))
	if state.met[0]:
		canvas.draw_rect(band, color)
	else:
		canvas.draw_rect(Rect2(band.position, Vector2(78, 7)), color)
	var marked: bool = state.met[0] or not state.harm.is_empty()
	words(canvas, at + Vector2(-9 if marked else 0, -16), QiVeinRules.element_name(home.element), 17, UiTheme.INK)
	if not state.harm.is_empty():
		mark(canvas, at + Vector2(29, -23), false)
	elif state.met[0]:
		mark(canvas, at + Vector2(29, -23), true)
	for i: int in [1, 2]:
		var wish: Dictionary = home.wishes[i]
		var box := Rect2(at + Vector2(-37 if i == 1 else 2, -5), Vector2(35, 41))
		var ink := UiTheme.JADE if wish.good else UiTheme.CINNABAR
		canvas.draw_rect(box, Color(ink, 0.45 if state.met[i] else 0.10))
		var figures: bool = wish.kind in ["strong", "gentle"]            # figures stay readable over the stroke
		if figures:
			stroke(canvas, box, wish)
		wish_sign(canvas, box.get_center(), wish, board)
		if not figures:
			stroke(canvas, box, wish)
		canvas.draw_rect(box, ink, false, 2.5)
		if state.met[i]:
			mark(canvas, box.end - Vector2(7, 7), wish.good)
	canvas.draw_rect(tile, ring, false, 6.0)


## The stroke through a dislike.
static func stroke(canvas: CanvasItem, box: Rect2, wish: Dictionary) -> void:
	if not wish.good:
		canvas.draw_line(box.position + Vector2(3, 38), box.position + Vector2(32, 3), UiTheme.CINNABAR, 3.5, true)


## A tick for a like that is met, a cross for a dislike.
static func mark(canvas: CanvasItem, at: Vector2, good: bool) -> void:
	canvas.draw_circle(at, 9.5, UiTheme.JADE if good else UiTheme.CINNABAR)
	if good:
		canvas.draw_polyline(PackedVector2Array([at + Vector2(-5, 0), at + Vector2(-1, 4), at + Vector2(5, -4)]), UiTheme.PAPER_LIGHT, 3.0, true)
	else:
		for d: Vector2 in [Vector2(3.5, 3.5), Vector2(3.5, -3.5)]:
			canvas.draw_line(at - d, at + d, UiTheme.PAPER_LIGHT, 3.0, true)


## The sign of a wish, about 30 pixels wide.
static func wish_sign(canvas: CanvasItem, at: Vector2, wish: Dictionary, board := {}) -> void:
	var ink := UiTheme.INK
	match wish.kind:
		"thing":
			thing(canvas, at, wish.id, 0.55, 1.0)
		"strong", "gentle":
			var strong: bool = wish.kind == "strong"
			var thick := 11.0 if strong else 4.0
			canvas.draw_line(at + Vector2(-14, 9), at + Vector2(14, 9), ink, thick + 4.0)
			canvas.draw_line(at + Vector2(-14, 9), at + Vector2(14, 9), PLAIN, thick)
			var text := "%d+" % board.get("strong", QiGardenRules.STRONG) if strong else "1–%d" % board.get("gentle", QiGardenRules.GENTLE)
			var font := UiTheme.text_font(700)
			var wide := font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, 18).x
			canvas.draw_string(font, at + Vector2(-wide / 2, 0), text, HORIZONTAL_ALIGNMENT_LEFT, -1, 18, ink)
		"home":
			canvas.draw_rect(Rect2(at + Vector2(-9, -1), Vector2(18, 11)), ink)
			canvas.draw_colored_polygon(PackedVector2Array([at + Vector2(-15, 0), at + Vector2(-6, -11), at + Vector2(6, -11), at + Vector2(15, 0)]), ink)
			canvas.draw_rect(Rect2(at + Vector2(-3, 3), Vector2(6, 7)), UiTheme.PAPER_LIGHT)
		"piece":
			canvas.draw_rect(Rect2(at - Vector2(12, 12), Vector2(24, 24)), UiTheme.INK_SOFT)
			canvas.draw_rect(Rect2(at - Vector2(12, 12), Vector2(24, 24)), ink, false, 2.0)
			canvas.draw_line(at + Vector2(-8, 0), at + Vector2(2, 0), UiTheme.PAPER_LIGHT, 4.0)
			canvas.draw_colored_polygon(PackedVector2Array([at + Vector2(10, 0), at + Vector2(1, 7), at + Vector2(1, -7)]), UiTheme.PAPER_LIGHT)
		"foreign":
			canvas.draw_circle(at, 13.0, ink)
			for i in 4:
				var a := i * TAU / 4
				canvas.draw_colored_polygon(PackedVector2Array([at, at + Vector2.from_angle(a) * 11.0,
						at + Vector2.from_angle(a + TAU / 8) * 11.0, at + Vector2.from_angle(a + TAU / 4) * 11.0]), COLORS[[0, 1, 2, 6][i]])


## The sign of a Qi Relic, 56 pixels high at a scale of 1; of one not known yet (`id` "") a dashed ring.
static func thing(canvas: CanvasItem, at: Vector2, id: String, scale: float, alpha: float) -> void:
	var ink := Color(UiTheme.INK, alpha)
	var stone := Color(0.62, 0.62, 0.58, alpha)
	var brown := Color(0.45, 0.30, 0.17, alpha)
	canvas.draw_set_transform_matrix(base * Transform2D(0.0, Vector2(scale, scale), 0.0, at))
	match id:
		"":
			for i in 6:
				canvas.draw_arc(Vector2.ZERO, 20.0, i * TAU / 6, (i + 0.55) * TAU / 6, 6, ink, 4.0, true)
		"kin_flora":                                     # a tree with a wide crown
			canvas.draw_line(Vector2(0, 27), Vector2(0, 0), ink, 13.0)
			canvas.draw_line(Vector2(0, 26), Vector2(0, 0), brown, 8.0)
			for grow: Array in [[3.0, ink], [0.0, Color(0.27, 0.53, 0.24, alpha)]]:
				for c: Vector3 in [Vector3(-14, -6, 11), Vector3(14, -6, 11), Vector3(0, -15, 13)]:
					canvas.draw_circle(Vector2(c.x, c.y), c.z + grow[0], grow[1])
		"kin_winged":                                    # a nest on a crag
			_shape(canvas, [Vector2(-11, 27), Vector2(-7, -4), Vector2(7, -4), Vector2(13, 27)], stone, ink)
			_shape(canvas, [Vector2(-24, -14), Vector2(24, -14), Vector2(14, 0), Vector2(-14, 0)], brown, ink)
			for x: float in [-7.0, 7.0]:
				canvas.draw_circle(Vector2(x, -17), 7.5, ink)
				canvas.draw_circle(Vector2(x, -17), 5.0, Color(UiTheme.PAPER_LIGHT, alpha))
		"kin_stone":                                     # an arch
			_shape(canvas, [Vector2(-26, 27), Vector2(-22, -12), Vector2(-9, -25), Vector2(11, -24), Vector2(23, -10), Vector2(26, 27),
					Vector2(11, 27), Vector2(8, 0), Vector2(0, -7), Vector2(-9, 0), Vector2(-11, 27)], stone, ink)
		"kin_aquatic":                                   # a basin with its water
			_shape(canvas, [Vector2(-26, 2), Vector2(26, 2), Vector2(17, 26), Vector2(-17, 26)], stone, ink)
			canvas.draw_line(Vector2(-23, 2), Vector2(23, 2), COLORS[1].lightened(0.2), 8.0)
			for x: float in [-10.0, 10.0]:
				canvas.draw_arc(Vector2(x, -6), 10.0, PI, TAU, 12, COLORS[1], 4.0, true)
		"kin_swarm":                                     # a mound with holes
			_shape(canvas, [Vector2(-24, 27), Vector2(-20, -2), Vector2(-9, -24), Vector2(9, -24), Vector2(20, -2), Vector2(24, 27)],
					Color(0.85, 0.64, 0.25, alpha), ink)
			for c: Vector2 in [Vector2(0, -11), Vector2(-9, 5), Vector2(9, 5), Vector2(0, 18)]:
				canvas.draw_circle(c, 4.5, ink)
		"kin_beast":                                     # a dark mouth under a mound
			_shape(canvas, [Vector2(-28, 25), Vector2(-21, -5), Vector2(-7, -19), Vector2(9, -18), Vector2(22, -3), Vector2(28, 25)], brown, ink)
			canvas.draw_circle(Vector2(0, 11), 11.0, ink)
			canvas.draw_rect(Rect2(-11, 11, 22, 13), ink)
		"kin_spirit":                                    # a gate
			for x: float in [-15.0, 15.0]:
				canvas.draw_line(Vector2(x, 27), Vector2(x, -12), ink, 11.0)
				canvas.draw_line(Vector2(x, 26), Vector2(x, -12), stone, 6.0)
			_shape(canvas, [Vector2(-29, -11), Vector2(-20, -24), Vector2(20, -24), Vector2(29, -11)], Color(0.38, 0.45, 0.52, alpha), ink)
			canvas.draw_circle(Vector2(0, 7), 6.0, Color(0.45, 0.85, 0.85, alpha))
		"kin_scaled":                                    # flat stones, the sun on the top one
			for y: float in [20.0, 7.0, -6.0]:
				var half := 17.0 + (y + 6.0) * 0.4
				canvas.draw_rect(Rect2(-half, y - 6, half * 2, 12), Color(0.80, 0.60, 0.38, alpha))
				canvas.draw_rect(Rect2(-half, y - 6, half * 2, 12), ink, false, 3.0)
			canvas.draw_circle(Vector2(0, -19), 7.0, ink)
			canvas.draw_circle(Vector2(0, -19), 4.5, Color(0.95, 0.72, 0.2, alpha))
	canvas.draw_set_transform_matrix(base)


static func _shape(canvas: CanvasItem, points: Array, color: Color, ink: Color) -> void:
	var closed := PackedVector2Array(points)
	canvas.draw_colored_polygon(closed, color)
	closed.append(points[0])
	canvas.draw_polyline(closed, ink, 3.0, true)
