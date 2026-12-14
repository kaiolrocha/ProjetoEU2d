@tool
extends Node2D

const ITEMS = preload("catalog.gd").ITEMS
const Backing = preload("provisional.gd")
const CELL := 32
const SIDE := 4
const WIDTH := CELL * SIDE

@export var pieces: Array[ElyndorSurface] = []:
	set(value):
		pieces = value
		schedule()
@export_enum("256", "512", "1024") var profile := "512":
	set(value):
		profile = value
		schedule()
@export var editor_grid := true:
	set(value):
		editor_grid = value
		queue_redraw()

var occupancy := {}
var anchors := {}
var textures := {}
var issues := PackedStringArray()
var closed := true
var scheduled := false
var watched: Array[ElyndorSurface] = []
var body: StaticBody2D


func _ready() -> void:
	texture_repeat = TEXTURE_REPEAT_DISABLED
	texture_filter = TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	rebuild()


func schedule() -> void:
	if is_inside_tree() and not scheduled:
		scheduled = true
		_pending.call_deferred()


func _pending() -> void:
	if scheduled:
		rebuild()


func _get_configuration_warnings() -> PackedStringArray:
	return issues


func available(cell: Vector2i) -> bool:
	for x in SIDE:
		for y in SIDE:
			if occupancy.has(cell + Vector2i(x,y)):
				return false
	return true


func rebuild() -> void:
	scheduled = false
	for piece in watched:
		piece.changed.disconnect(schedule)
	watched.clear()
	issues.clear()
	occupancy.clear()
	anchors.clear()
	var active := {}
	for piece in pieces:
		if piece == null:
			continue
		if not piece.changed.is_connected(schedule):
			piece.changed.connect(schedule)
			watched.append(piece)
		if not ITEMS.has(piece.id) or not available(piece.cell):
			issues.append("%s em %s ignorada. Confira ID e sobreposição." % [piece.id,piece.cell])
			continue
		anchors[piece.cell] = piece.id
		for x in SIDE:
			for y in SIDE:
				occupancy[piece.cell + Vector2i(x,y)] = piece.cell
		if not active.has(piece.id):
			active[piece.id] = load(ITEMS[piece.id].textures[profile].path)
	textures = active
	if not Engine.is_editor_hint():
		_build_collision()
	update_configuration_warnings()
	queue_redraw()


# Um retângulo por trecho contínuo na mesma cota. Nunca unir através de vazios.
func _build_collision() -> void:
	if body:
		body.free()
	body = StaticBody2D.new()
	add_child(body)
	var step := Vector2i(SIDE,0)
	for cell: Vector2i in anchors:
		if anchors.has(cell-step):
			continue
		var length := 1
		while anchors.has(cell+length*step):
			length += 1
		var shape := RectangleShape2D.new()
		shape.size = Vector2(length*WIDTH,WIDTH)
		var collider := CollisionShape2D.new()
		collider.shape = shape
		collider.position = Vector2(cell*CELL) + shape.size/2
		body.add_child(collider)


func _draw() -> void:
	for cell: Vector2i in anchors:
		var id: String = anchors[cell]
		var info: Dictionary = ITEMS[id]
		var box := Rect2(Vector2(cell*CELL),Vector2.ONE*WIDTH)
		if closed and info.fill:
			draw_rect(Backing.area(box,info.depth,box),Backing.COLOR)
		var tex: Texture2D = textures[id]
		var size := tex.get_size() * (float(WIDTH)/tex.get_width())
		var origin := Vector2(info.origin[0],info.origin[1]) * size
		draw_texture_rect(tex,Rect2(box.position-origin,size),false)
		if Engine.is_editor_hint() and editor_grid:
			for x in SIDE:
				for y in SIDE:
					draw_rect(Rect2(box.position+Vector2(x,y)*CELL,Vector2.ONE*CELL),Color("74ddd990"),false)
			draw_string(ThemeDB.fallback_font,box.position+Vector2(1,18),id+" "+info.orientation,HORIZONTAL_ALIGNMENT_LEFT,-1,12)
