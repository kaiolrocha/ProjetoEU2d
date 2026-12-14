extends Node2D

const SOURCE := "arte-conceitual/cenarios/ancient_forest/a_highly_detailed_painted_2d_game_tileset_art_imag_1.png"
const D32 := "terreno/a001/a001_v10_d32_e01.png"
const COLORS := [Color("314555"), Color("f6f0de"), Color("fd00dd"), Color.BLACK, Color.WHITE]
var images: Array[Texture2D] = []
var mode := 1
var count := 4
var original := false
var adjusted := false
var nearest := false
var grid := false
var guides := true
var bg := 0
var zoom_index := 0
var follow := false
var overlay := Node2D.new()
@onready var player = $Player
@onready var camera: Camera2D = $Camera
@onready var shape: CollisionShape2D = $Floor/Collision


func _ready() -> void:
	for path in [SOURCE, D32]:
		var file := ProjectSettings.globalize_path("res://").path_join("../" + path).simplify_path()
		var img := Image.load_from_file(file)
		if img == null:
			$HUD/Panel/Info.text = "PNG ausente • " + path
			set_process(false)
			set_process_input(false)
			return
		img.generate_mipmaps()
		print(path, " RGBA+mips bytes ", img.get_data_size())
		images.append(ImageTexture.create_from_image(img))
	overlay.z_index = 20
	add_child(overlay)
	overlay.draw.connect(_guides)
	shape.shape = RectangleShape2D.new()
	select_mode(1)


func select_mode(index: int) -> void:
	mode = index
	count = [1, 4, 16, 16][index]
	follow = index == 3
	shape.shape.size = Vector2(128 * count, 128)
	shape.position = Vector2(64 * count, 64)
	shape.disabled = index == 0
	player.process_mode = Node.PROCESS_MODE_DISABLED if index == 0 else Node.PROCESS_MODE_INHERIT
	player.visible = index != 0
	reset_player()
	refresh()


func reset_player() -> void:
	player.position = Vector2(192 if count > 1 else 64, -1)
	player.velocity = Vector2.ZERO


func refresh() -> void:
	texture_filter = TEXTURE_FILTER_NEAREST_WITH_MIPMAPS if nearest else TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	camera.zoom = Vector2.ONE * [0.275, 0.5, 1.0][zoom_index]
	camera.position = Vector2(0 if mode == 0 else count * 64, -50 if mode else 32)
	queue_redraw()
	overlay.queue_redraw()


func _process(_delta: float) -> void:
	if player.position.y > 420:
		reset_player()
	if follow:
		camera.position.x = player.position.x
	var title: String = ["A   Original à esquerda   /   d32 à direita", "B   4 módulos", "C   16 módulos", "D   Travessia"][mode]
	if mode:
		title += "   •   " + ("Original" if original else "d32 e01")
	$HUD/Panel/Info.text = "A001    /    %s    •    %s + mipmaps    •    %.3f    •    %d FPS\n" % [
		title, "Nearest" if nearest else "Linear", camera.zoom.x, Engine.get_frames_per_second()]
	$HUD/Panel/Info.text += "1–4 cenas    O fonte    T âncora Y=%d    F filtro    Z zoom    B fundo    G grade    V guias    R voltar    H ocultar    F11 tela" % (13 if adjusted else 8)


func _draw() -> void:
	draw_rect(Rect2(-5000,-5000,12000,10000), COLORS[bg])
	if images.size() < 2:
		return
	if mode == 0:
		_piece(-160, true)
		_piece(32, false)
	else:
		for i in count:
			_piece(128 * i, original)


func _piece(x: float, source: bool) -> void:
	var tex := images[0 if source else 1]
	var size := tex.get_size() * (128.0 / tex.get_width())
	draw_texture_rect(tex, Rect2(Vector2(x, -13 if adjusted else -8), size), false)


func _guides() -> void:
	var line := 0.8 / camera.zoom.x
	var xs := [-160,32] if mode == 0 else [0]
	for x in xs:
		var w := 128 * count
		if grid:
			for i in range(0,w+1,32):
				overlay.draw_line(Vector2(x+i,-192),Vector2(x+i,128),Color("98b9d277"),line)
			for y in range(-192,129,32):
				overlay.draw_line(Vector2(x,y),Vector2(x+w,y),Color("98b9d277"),line)
		if guides:
			overlay.draw_rect(Rect2(x,0,w,128),Color("78effb"),false,line)
			for i in range(128,w,128):
				overlay.draw_line(Vector2(x+i,0),Vector2(x+i,128),Color("ff8577"),line)
			overlay.draw_line(Vector2(x,0),Vector2(x+w,0),Color("ffdc59"),line)


func _input(event: InputEvent) -> void:
	if not event is InputEventKey or not event.pressed or event.echo:
		return
	match event.keycode:
		KEY_1, KEY_2, KEY_3, KEY_4: select_mode(event.keycode - KEY_1)
		KEY_O: original = not original
		KEY_T: adjusted = not adjusted
		KEY_F: nearest = not nearest
		KEY_Z: zoom_index = (zoom_index + 1) % 3
		KEY_B: bg = (bg + 1) % COLORS.size()
		KEY_G: grid = not grid
		KEY_V: guides = not guides
		KEY_H: $HUD.visible = not $HUD.visible
		KEY_R: reset_player()
		_: return
	refresh()
