extends "res://tests/a001/v02/resolution.gd"

const CELL := 32
const BOX := Vector2(4, 4) * CELL
const SOURCE_SIZE := Vector2(2048, 2048)
const ORIGIN := Vector2(0, 208)
const SUPPORT_Y := 0.0
const OVERLAP := 4.0
const FILL := Color("342c1f")
var backing := Node2D.new()
var closed := true
var corrected := 0


func _ready() -> void:
	backing.name = "ComplementoVisual"
	backing.z_index = -2
	add_child(backing)
	backing.draw.connect(_draw_backing)
	support_px = int(ORIGIN.y)
	super()


func initial_index() -> int:
	return WIDTHS.find(512)


func prepare_image(img: Image) -> void:
	corrected = 0
	var w := img.get_width()
	if w not in [256, 512, 1024]:
		return
	var data := img.get_data()
	var first := roundi(ORIGIN.y * w / SOURCE_SIZE.y)
	for i in range(first * w * 4 + 3, data.size(), 4):
		if data[i] < 255:
			data[i] = 255
			corrected += 1
	img.set_data(w, w, false, Image.FORMAT_RGBA8, data)


func physical_box() -> Rect2:
	return Rect2(0, SUPPORT_Y, count * BOX.x, BOX.y)


func visual_rect(texture_size: Vector2) -> Rect2:
	var scale_u := BOX.x / texture_size.x
	var offset := ORIGIN * (BOX.x / SOURCE_SIZE.x)
	return Rect2(Vector2(0, SUPPORT_Y) - offset, texture_size * scale_u)


# Recebe só áreas interiores autorizadas, já descontados vazios e faces.
func fill_rect(interior: Rect2) -> Rect2:
	var box := physical_box()
	var top := visual_rect(SOURCE_SIZE).end.y - OVERLAP
	return Rect2(box.position.x, top, box.size.x, box.end.y - top).intersection(interior)


func _draw_backing() -> void:
	backing.draw_rect(Rect2(-5000,-5000,12000,10000), COLORS[bg])
	if closed:
		# Estes quatro ensaios usam faixas sólidas retangulares, sem recortes.
		backing.draw_rect(fill_rect(physical_box()), FILL)


func _pieces() -> void:
	if images.is_empty():
		return
	var area := visual_rect(images[0].get_size())
	for i in count:
		terrain.draw_texture_rect(images[0], area, false)
		area.position.x += BOX.x


func refresh() -> void:
	super()
	backing.queue_redraw()


func lab_title() -> String:
	return "A001 v2.1"


func geometry_hint() -> String:
	return "F base " + ("ativa" if closed else "oculta")


func _input(event: InputEvent) -> void:
	if event is InputEventKey:
		if event.keycode in [KEY_T, KEY_UP, KEY_DOWN]:
			return
		if event.keycode == KEY_F and event.pressed and not event.echo:
			closed = not closed
			refresh()
			return
	super(event)
