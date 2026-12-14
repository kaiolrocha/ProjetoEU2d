extends "res://tests/a001/lab.gd"

const ZOOMS = [0.275, 0.5, 1.0, 2.0, 4.0]
const PROFILES = ["256", "512", "1024"]
const TITLES = ["Individual","Repetição","Junta","Transição","Misto","Travessia","Ambiente"]
const ROUTE = [1,6,2,7,3,8,4,1,5,3,1,2,6,1,4,3]
const TRANSITIONS = [[2,7,3],[3,8,4],[2,7,3,8,4]]
const ENV = "res://maps/elyndor/blockout_visual/"
var cursor := 0
var profile_index := 1
var mips := false
var colliders := false
var sequence := []
var decor := Node2D.new()
var source := Sprite2D.new()
@onready var terrain = $Terrain


func _ready() -> void:
	$Floor.queue_free()
	add_child(overlay)
	overlay.z_index = 20
	overlay.draw.connect(_guides)
	add_child(source)
	source.centered = false
	add_child(decor)
	decor.z_index = 0
	for item in [["forest_far",1024,-110,2800],["forest_near",1024,-110,2600],
			["arch",640,7,340],["stele",1440,5,85],["fern",850,12,126],["flowers",1230,6,104]]:
		var sprite := Sprite2D.new()
		sprite.texture = load(ENV+item[0]+"_blockout_visual.png")
		sprite.scale = Vector2.ONE * float(item[3])/sprite.texture.get_width()
		sprite.position = Vector2(item[1],item[2])
		# Compensa a margem transparente de cada base atrás do piso.
		if item[2] > 0:
			sprite.position.y -= sprite.texture.get_height()*sprite.scale.y/2
		decor.add_child(sprite)
	select_mode(0)


func select_mode(index: int) -> void:
	mode = index
	cursor = 0
	zoom_index = [3,2,2,1,0,1,1][index]
	guides = mode == 0
	original = false
	follow = mode >= 5
	player.process_mode = Node.PROCESS_MODE_INHERIT if follow else Node.PROCESS_MODE_DISABLED
	player.visible = follow
	decor.visible = mode == 6
	reset_player()
	assemble()


func reset_player() -> void:
	player.position = Vector2(1024 if mode == 6 else 64,-1)
	player.velocity = Vector2.ZERO


func assemble() -> void:
	cursor = posmod(cursor,[8,6,64,3,1,1,1][mode])
	match mode:
		0: sequence = [cursor+1]
		1: sequence = [cursor+1,cursor+1,cursor+1,cursor+1]
		2: sequence = [floori(cursor/8.0)+1,cursor%8+1]
		3: sequence = TRANSITIONS[cursor]
		_: sequence = ROUTE
	count = sequence.size()
	terrain.pieces.clear()
	for i in count:
		var part := ElyndorSurface.new()
		part.cell.x = i*terrain.SIDE
		part.id = "A%03d" % sequence[i]
		terrain.pieces.append(part)
	if terrain.profile != PROFILES[profile_index]:
		terrain.profile = PROFILES[profile_index]
	terrain.rebuild()
	var info: Dictionary = terrain.ITEMS["A%03d" % sequence[0]]
	source.visible = original and mode == 0
	terrain.visible = not source.visible
	source.texture = null
	if source.visible:
		var image := Image.load_from_file(ProjectSettings.globalize_path("res://../"+info.source))
		if image == null:
			original = false
			terrain.show()
			source.hide()
		else:
			image.generate_mipmaps()
			source.texture = ImageTexture.create_from_image(image)
			source.scale = Vector2.ONE * info.scale
			source.position = Vector2(0,-info.margin)
	camera.position = Vector2(player.position.x if follow else count*64,-48 if follow else 54)
	refresh()


func refresh() -> void:
	camera.zoom = Vector2.ONE * ZOOMS[zoom_index]
	terrain.texture_filter = TEXTURE_FILTER_LINEAR_WITH_MIPMAPS if mips else TEXTURE_FILTER_LINEAR
	source.texture_filter = terrain.texture_filter
	terrain.queue_redraw()
	overlay.queue_redraw()
	queue_redraw()


func _draw() -> void:
	draw_rect(Rect2(-5000,-5000,12000,10000),COLORS[bg])


func _guides() -> void:
	var stroke := 0.8/camera.zoom.x
	if grid:
		for x in range(0,count*128+1,32):
			overlay.draw_line(Vector2(x,-192),Vector2(x,128),Color("98b9d277"),stroke)
		for y in range(-192,129,32):
			overlay.draw_line(Vector2(0,y),Vector2(count*128,y),Color("98b9d277"),stroke)
	if colliders:
		for node in terrain.body.get_children():
			overlay.draw_rect(Rect2(node.position-node.shape.size/2,node.shape.size),Color("00ff9955"))
	if guides:
		for i in count:
			var info: Dictionary = terrain.ITEMS["A%03d" % sequence[i]]
			var origin := Vector2(i*128,0)
			overlay.draw_rect(Rect2(origin,Vector2(128,128)),Color.CYAN,false,stroke)
			overlay.draw_rect(Rect2(origin,Vector2(128,-info.margin)).abs(),Color("dd99ff44"))
			overlay.draw_line(origin,origin+Vector2(128,0),Color.GOLD,stroke)
			overlay.draw_circle(origin,3*stroke,Color.ORANGE_RED)
			if mode != 0:
				overlay.draw_string(ThemeDB.fallback_font,origin+Vector2(0,-18),info.id,HORIZONTAL_ALIGNMENT_LEFT,-1,12)


func _process(delta: float) -> void:
	if player.position.y > 420:
		reset_player()
	if follow:
		camera.position.x = player.position.x
		camera.position.y = minf(-48,player.position.y-48)
	else:
		camera.position.x += Input.get_axis("ui_left","ui_right")*delta*180/camera.zoom.x
		camera.position.y += Input.get_axis("ui_up","ui_down")*delta*180/camera.zoom.x
	if not $HUD.visible:
		return
	var info: Dictionary = terrain.ITEMS["A%03d" % sequence[0]]
	var label := "A%03d" % sequence[0]
	if mode in [2,3]:
		for i in range(1,count):
			label += " → A%03d" % sequence[i]
	elif mode >= 4:
		label = "16 módulos · 2048 u"
	else:
		label += " "+info.title
	$HUD/Panel/Info.text = "%d %s   •   %s   •   %s   •   Linear%s   •   %.3f×   •   %d FPS\n" % [
		mode+1,TITLES[mode],label,"matriz" if source.visible else terrain.profile+" px",
		" + mips" if mips else "",camera.zoom.x,Engine.get_frames_per_second()]
	if mode == 0:
		$HUD/Panel/Info.text += "%s  %s  %s → %s  •  %d²  Y %d  •  margem %d u  massa %d u  •  Arte %s\n" % [
			info.version,info.kind,info.west,info.east,info.size[0],info.support,info.margin,info.depth,"aprovada" if info.art=="Aprovada" else "a confirmar"]
	$HUD/Panel/Info.text += "1–7 modo  Pg± peça  Q/E px  O fonte  M mips  Z zoom  G grade  C colisão  V guia  F base  B fundo  R início  H painel"


func _input(event: InputEvent) -> void:
	if not event is InputEventKey or not event.pressed or event.echo:
		return
	if event.keycode >= KEY_1 and event.keycode <= KEY_7:
		select_mode(event.keycode-KEY_1)
		return
	match event.keycode:
		KEY_BRACKETLEFT, KEY_BRACKETRIGHT, KEY_PAGEUP, KEY_PAGEDOWN:
			cursor += -1 if event.keycode in [KEY_BRACKETLEFT,KEY_PAGEUP] else 1
			assemble()
		KEY_O:
			original = mode == 0 and not original
			assemble()
		KEY_Q, KEY_E:
			original = false
			profile_index = posmod(profile_index+(1 if event.keycode==KEY_E else -1),3)
			assemble()
		KEY_M: mips = not mips
		KEY_Z: zoom_index = (zoom_index+1)%ZOOMS.size()
		KEY_C: colliders = not colliders
		KEY_F: terrain.closed = not terrain.closed
		KEY_R:
			reset_player()
			assemble()
		KEY_B, KEY_G, KEY_V, KEY_H: super(event)
		_: return
	refresh()
