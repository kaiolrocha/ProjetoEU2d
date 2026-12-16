extends Node2D

const CELL := 32
const DEPTH := 32
const PATH := "res://sprites/environment/ancient_forest/terrain_lab_v01/%d/ground_%s.png"
const PIECES := ["surface", "fill", "wall", "outer_corner", "inner_corner", "platform"]
const SIZES := [16, 32, 64, 128]
const FILTERS := [TEXTURE_FILTER_NEAREST, TEXTURE_FILTER_LINEAR, TEXTURE_FILTER_LINEAR_WITH_MIPMAPS]
const FILTER_NAMES := ["Nearest", "Linear", "Linear + mipmaps"]
# Each run starts at (x, surface y) in cells. The last entry ends the course.
const RUNS := [Vector2i(0, 0), Vector2i(64, -1), Vector2i(68, -2),
	Vector2i(72, -3), Vector2i(88, -10), Vector2i(108, -7), Vector2i(128, -7)]
const PLATFORM := Rect2i(78, -6, 8, 1)

var sector := 1
var filtering := 1
var grid := false
var colliders := false
var labels := false
var backing := true
var textures := {}
@onready var terrain: Node2D = $Terrain
@onready var guides: Node2D = $Guides
@onready var camera: Camera2D = $Camera2D


func _ready() -> void:
	for size in SIZES:
		textures[size] = {}
		for piece in PIECES:
			textures[size][piece] = load(PATH % [size, piece])
	for i in RUNS.size() - 1:
		var start: Vector2i = RUNS[i]
		_solid(Rect2i(start, Vector2i(RUNS[i + 1].x - start.x, DEPTH - start.y)))
	_solid(PLATFORM, true)
	_solid(Rect2i(-1, -24, 1, 24))
	_solid(Rect2i(128, -24, 1, 17))
	terrain.draw.connect(_draw_terrain)
	guides.draw.connect(_draw_guides)
	_refresh()


func _solid(cells: Rect2i, one_way := false) -> void:
	var collider := CollisionShape2D.new()
	var shape := RectangleShape2D.new()
	shape.size = Vector2(cells.size * CELL)
	collider.shape = shape
	collider.position = Vector2(cells.position * CELL) + shape.size / 2
	collider.one_way_collision = one_way
	$Geometry.add_child(collider)


func _unhandled_key_input(event: InputEvent) -> void:
	if not event.is_pressed() or event.is_echo():
		return
	match event.keycode:
		KEY_1, KEY_2, KEY_3, KEY_4, KEY_5:
			sector = event.keycode - KEY_1
		KEY_F: filtering = (filtering + 1) % FILTERS.size()
		KEY_G: grid = not grid
		KEY_V: colliders = not colliders
		KEY_I: labels = not labels
		KEY_T: backing = not backing
		KEY_N:
			grid = false
			colliders = false
			labels = false
		KEY_H: $Interface.visible = not $Interface.visible
		KEY_Z:
			camera.zoom = Vector2.ONE * (0.5 if camera.zoom.x < 0.4 else 0.225)
			camera.snap_to_target()
		_: return
	get_viewport().set_input_as_handled()
	_refresh()


func _refresh() -> void:
	terrain.texture_filter = FILTERS[filtering]
	terrain.queue_redraw()
	guides.queue_redraw()
	var mode := "E   •   16 px/cél. na reta inicial"
	if sector < 4:
		mode = "%s   •   %d px/cél." % ["ABCD"[sector], SIZES[sector]]
	var active := PackedStringArray()
	if grid: active.append("grade")
	if colliders: active.append("colisores")
	if labels: active.append("IDs")
	$Interface/Panel/Info.text = "  %s   |   %s   |   %.3f×   |   %s  \n" % [
		mode, FILTER_NAMES[filtering], camera.zoom.x, "normal" if active.is_empty() else ", ".join(active)]
	$Interface/Panel/Info.text += "  1–4 A–D (16/32/64/128)   5 módulos   F filtro   Z zoom   T forro: %s   F11 tela cheia   H painel  \n" % ("sim" if backing else "não")
	$Interface/Panel/Info.text += "  G  grade 32 u     V  colisores     I  peças     N  limpar     A/D  mover     Shift  correr     Espaço  saltar  "


func _tile(x: int, y: int, piece: String, span := 1, flip := false) -> void:
	var size: int = 16 * span if sector == 4 else SIZES[sector]
	var rect := Rect2(Vector2(x, y) * CELL, Vector2.ONE * CELL * span)
	if piece in ["surface", "platform"]:
		rect.position.y -= 2 * span
	elif piece == "outer_corner":
		rect.position.y -= 1.2 * span
	if flip:
		rect.size.x *= -1
	terrain.draw_texture_rect(textures[size][piece], rect, false)


func _draw_terrain() -> void:
	if backing:
		for i in RUNS.size() - 1:
			if sector == 4 and i == 0:
				for j in 4:
					_backfill(Vector2i(j * 16, 0), 16, 1 << j)
			else:
				_backfill(RUNS[i], RUNS[i + 1].x - RUNS[i].x, 1)
	for i in RUNS.size() - 1:
		var start: Vector2i = RUNS[i]
		var end: Vector2i = RUNS[i + 1]
		if sector == 4 and i == 0:
			_draw_modules()
			continue
		for x in range(start.x, end.x):
			var left := i > 0 and x == start.x
			var right := x == end.x - 1
			for y in range(start.y, DEPTH):
				var piece := "surface" if y == start.y else "fill"
				if (left and y < RUNS[i - 1].y) or (right and y < end.y):
					piece = "outer_corner" if y == start.y else "wall"
				elif y == start.y and (right and end.y < y or left and RUNS[i - 1].y < y):
					piece = "inner_corner"
				_tile(x, y, piece, 1, right and piece in ["outer_corner", "wall", "inner_corner"])
	for x in range(PLATFORM.position.x, PLATFORM.end.x):
		_tile(x, PLATFORM.position.y, "platform")


# Offset the existing fill by half a module behind transparent joins.
# Clip the outer columns without scaling or touching the playable silhouette.
func _backfill(start: Vector2i, width: int, span: int) -> void:
	var size: int = 16 * span if sector == 4 else SIZES[sector]
	var texture: Texture2D = textures[size]["fill"]
	var step := CELL * span
	var bounds := Rect2(Vector2(start * CELL), Vector2(width, DEPTH - start.y) * CELL)
	if start.y < 0:
		bounds = bounds.grow_individual(-10, 0, -10, 0)
	for x in range(start.x, start.x + width + 1, span):
		for y in range(start.y, DEPTH, span):
			var origin := Vector2(x, y) * CELL + Vector2(-0.5, 0.5) * step
			var dest := Rect2(origin, Vector2.ONE * step).intersection(bounds)
			if dest.has_area():
				var source := Rect2(dest.position - origin, dest.size)
				source.position *= float(size) / step
				source.size *= float(size) / step
				terrain.draw_texture_rect_region(texture, dest, source)


func _draw_modules() -> void:
	# Only the horizontal top is playable. Wall samples are embedded in the cross section.
	for i in 4:
		var span := 1 << i
		for x in range(i * 16, (i + 1) * 16, span):
			_tile(x, 0, "surface", span)
			for y in range(span, DEPTH, span):
				_tile(x, y, "wall" if x == i * 16 else "fill", span)


func _tag(cell: Vector2, caption: String) -> void:
	var font := ThemeDB.fallback_font
	var point := cell * CELL
	var size := roundi(12 / camera.zoom.x)
	guides.draw_string_outline(font, point, caption, HORIZONTAL_ALIGNMENT_LEFT, -1, size, 5, Color.BLACK)
	guides.draw_string(font, point, caption, HORIZONTAL_ALIGNMENT_LEFT, -1, size)


func _draw_guides() -> void:
	if grid:
		for x in 129:
			guides.draw_line(Vector2(x, -32) * CELL, Vector2(x, DEPTH) * CELL, Color.WHITE * 0.42)
		for y in range(-32, DEPTH + 1):
			guides.draw_line(Vector2(0, y) * CELL, Vector2(128, y) * CELL, Color.WHITE * 0.42)
	if colliders:
		for body in $Geometry.get_children():
			var rect := Rect2(body.position - body.shape.size / 2, body.shape.size)
			guides.draw_rect(rect, Color(0, 1, 1, 0.12))
			guides.draw_rect(rect, Color.YELLOW if body.one_way_collision else Color.CYAN, false, 2 / camera.zoom.x)
	if sector == 4 and $Interface.visible:
		for i in 4:
			var span := 1 << i
			_tag(Vector2(i * 16 + 2, -7), "%d×%d · %d u" % [span, span, span * CELL])
	if labels:
		if sector == 4:
			for i in 4:
				var span := 1 << i
				_tag(Vector2(i * 16, -1), "surface")
				_tag(Vector2(i * 16, span + 3), "wall")
				_tag(Vector2(i * 16 + 8, span + 3), "fill")
		for x in ([109] if sector == 4 else [2, 22, 42, 109]):
			var y := -7 if x > 64 else 0
			_tag(Vector2(x, y - 1), "surface")
			_tag(Vector2(x, y + 5), "fill")
		_tag(Vector2(75, -7), "platform")
		_tag(Vector2(74, 0), "inner_corner →")
		_tag(Vector2(88, -11), "outer_corner")
		_tag(Vector2(89, -5), "← wall")
