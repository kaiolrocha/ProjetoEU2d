extends "res://tests/a001/lab.gd"

const WIDTHS := [2048, 1024, 512, 256, 128]
const ZOOMS := [0.275, 0.5, 1.0, 2.0, 4.0]
const ANCHORS := [208, 188, 128, 0]
@export_range(0, 400) var support_px := 208
var resolution := 0
var mips := true
var bytes := 0
var terrain := Node2D.new()


func _ready() -> void:
	add_child(terrain)
	terrain.z_index = -1
	terrain.draw.connect(_pieces)
	var blend := CanvasItemMaterial.new()
	blend.blend_mode = CanvasItemMaterial.BLEND_MODE_PREMULT_ALPHA
	terrain.material = blend
	overlay.z_index = 20
	add_child(overlay)
	overlay.draw.connect(_guides)
	shape.shape = RectangleShape2D.new()
	load_width(initial_index())
	select_mode(1)


func initial_index() -> int:
	return 0


func prepare_image(_img: Image) -> void:
	pass


func load_width(index: int) -> void:
	var file := "elyndor_a001_surface_4x4_v02.png" if index == 0 else "a001_%d.png" % WIDTHS[index]
	var folder := ProjectSettings.globalize_path("res://../terreno/a001/v02/")
	var img := Image.load_from_file(folder + file)
	if img == null or img.get_size() != Vector2i.ONE * WIDTHS[index]:
		push_error("PNG ausente ou dimensão inválida " + file)
		return
	resolution = index
	prepare_image(img)
	img.premultiply_alpha()
	img.generate_mipmaps()
	bytes = img.get_data_size()
	images.clear()
	images.append(ImageTexture.create_from_image(img))
	terrain.queue_redraw()


func refresh() -> void:
	terrain.texture_filter = TEXTURE_FILTER_LINEAR_WITH_MIPMAPS if mips else TEXTURE_FILTER_LINEAR
	camera.zoom = Vector2.ONE * ZOOMS[zoom_index]
	camera.position = Vector2(player.position.x if follow else count * 64, 48 if mode == 0 else -40)
	terrain.queue_redraw()
	overlay.queue_redraw()


func _process(_delta: float) -> void:
	if player.position.y > 420:
		reset_player()
	if follow:
		camera.position.x = player.position.x
	var title: String = ["Individual", "4 módulos", "16 módulos", "Travessia"][mode]
	var width := str(WIDTHS[resolution]) + (" ref." if resolution == 4 else "")
	$HUD/Panel/Info.text = "%s   /   %s   •   %s px   •   %.3f MiB   •   Linear%s   •   %.3f×   •   %d FPS\n" % [
		lab_title(), title, width if images.size() else "ERRO", bytes / 1048576.0, " + mips" if mips else "", camera.zoom.x, Engine.get_frames_per_second()]
	$HUD/Panel/Info.text += "1–4 cena   Q/E resolução   M mips   %s   Z zoom   B fundo   G grade   V caixa   R início   H painel" % geometry_hint()


func lab_title() -> String:
	return "A001 v02"


func geometry_hint() -> String:
	return "T ↑↓ apoio %.2f u" % (support_px / 16.0)


func _draw() -> void:
	pass # O fundo e a pintura ficam atrás do jogador.


func _pieces() -> void:
	terrain.draw_rect(Rect2(-5000,-5000,12000,10000), COLORS[bg])
	if images.is_empty():
		return
	var tex := images[0]
	var size := tex.get_size() * (128.0 / tex.get_width())
	for i in count:
		terrain.draw_texture_rect(tex, Rect2(Vector2(128*i, -support_px/16.0), size), false)


func _guides() -> void:
	var line := 0.8 / camera.zoom.x
	var w := 128 * count
	if grid:
		for i in range(0,w+1,32):
			overlay.draw_line(Vector2(i,-192),Vector2(i,128),Color("98b9d277"),line)
		for y in range(-192,129,32):
			overlay.draw_line(Vector2(0,y),Vector2(w,y),Color("98b9d277"),line)
	if guides:
		overlay.draw_rect(Rect2(0,0,w,128),Color("78effb"),false,line)
		for i in range(128,w,128):
			overlay.draw_line(Vector2(i,0),Vector2(i,128),Color("ff8577"),line)
		overlay.draw_line(Vector2.ZERO,Vector2(w,0),Color("ffdc59"),line)


func _input(event: InputEvent) -> void:
	if not event is InputEventKey or not event.pressed or event.echo:
		return
	match event.keycode:
		KEY_Q, KEY_E: load_width(posmod(resolution + (1 if event.keycode == KEY_E else -1), WIDTHS.size()))
		KEY_M: mips = not mips
		KEY_T: support_px = ANCHORS[(ANCHORS.find(support_px)+1) % ANCHORS.size()]
		KEY_UP, KEY_DOWN: support_px = clampi(support_px + (4 if event.keycode == KEY_UP else -4), 0, 400)
		KEY_Z: zoom_index = (zoom_index + 1) % ZOOMS.size()
		KEY_1, KEY_2, KEY_3, KEY_4: select_mode(event.keycode - KEY_1)
		KEY_B: bg = (bg + 1) % COLORS.size()
		KEY_G: grid = not grid
		KEY_V: guides = not guides
		KEY_H: $HUD.visible = not $HUD.visible
		KEY_R: reset_player()
		_: return
	refresh()
