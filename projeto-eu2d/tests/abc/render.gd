extends SceneTree

const DIR = "res://../terreno/abc/"
var scene
var log_file

func _initialize():
	run.call_deferred()

func open_scene(path):
	if scene:
		scene.free()
	var start = Time.get_ticks_msec()
	scene = load(path).instantiate()
	root.add_child(scene)
	current_scene = scene
	return Time.get_ticks_msec()-start

func shot(id):
	for i in 3:
		await RenderingServer.frame_post_draw
	var img = root.get_texture().get_image()
	assert(img.save_jpg(ProjectSettings.globalize_path(DIR+id+".jpg"),0.94)==OK)
	print("SHOT ",id)

func measure(id,ms,moving):
	for i in 10:
		await process_frame
	var start = Time.get_ticks_usec()
	var calls = 0
	for i in 60:
		if moving:
			scene.get_node("Camera2D").position.x += 2
		await RenderingServer.frame_post_draw
		calls += Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME)
	var elapsed = (Time.get_ticks_usec()-start)/60000.0
	log_file.store_csv_line([id,str(ms),str(elapsed),str(1000/elapsed),str(calls/60.0),
			str(Performance.get_monitor(Performance.RENDER_TEXTURE_MEM_USED)/1048576.0),
			str(Performance.get_monitor(Performance.OBJECT_NODE_COUNT))])
	log_file.flush()

# Ensaio isolado. Empacota texturas do laboratório sem gravar atlas no projeto.
func pack_standard():
	var start = Time.get_ticks_msec()
	var sets = [scene.terrain.textures,scene.terrain.surfaces.textures]
	var entries = []
	for bank in sets:
		for id in bank:
			entries.append([bank,id,bank[id].get_width()])
	entries.sort_custom(func(a,b): return a[2]>b[2])
	var pages = []
	var regions = []
	var cursor = Vector2i.ZERO
	var row = 0
	for entry in entries:
		var size = entry[2]
		var side = size+4
		if cursor.x+side>4096:
			cursor = Vector2i(0,cursor.y+row)
			row = 0
		if pages.is_empty() or cursor.y+side>4096:
			cursor = Vector2i.ZERO
			row = 0
			pages.append(Image.create_empty(4096,4096,false,Image.FORMAT_RGBA8))
		var im = entry[0][entry[1]].get_image()
		im.convert(Image.FORMAT_RGBA8)
		var page = pages.back()
		var at = cursor+Vector2i(2,2)
		page.blit_rect(im,Rect2i(0,0,size,size),at)
		for k in [1,2]:
			for edge in [0,size-1]:
				var delta = -k if edge==0 else k
				page.blit_rect(im,Rect2i(edge,0,1,size),at+Vector2i(edge+delta,0))
				page.blit_rect(im,Rect2i(0,edge,size,1),at+Vector2i(0,edge+delta))
				for other in [0,size-1]:
					page.fill_rect(Rect2i(at.x+(-2 if edge==0 else size),at.y+(-2 if other==0 else size),2,2),im.get_pixel(edge,other))
		regions.append([pages.size()-1,Rect2(at,Vector2.ONE*size)])
		row = maxi(row,side)
		cursor.x += side
	var atlases = pages.map(func(im): return ImageTexture.create_from_image(im))
	for i in entries.size():
		var tex = AtlasTexture.new()
		tex.atlas = atlases[regions[i][0]]
		tex.region = regions[i][1]
		entries[i][0][entries[i][1]] = tex
	for chunk in scene.terrain.chunks.values():
		chunk.queue_redraw()
	scene.terrain.surfaces.queue_redraw()
	print("ATLAS ",atlases.size()," / ",entries.size())
	return Time.get_ticks_msec()-start

func run():
	log_file = FileAccess.open(ProjectSettings.globalize_path(DIR+"render.csv"),FileAccess.WRITE)
	log_file.store_line("vista,montagem_ms,quadro_ms,fps,draw_calls,texturas_MiB,nos")
	open_scene("res://maps/elyndor/elyndor_blockout_v01.tscn")
	await shot("v01")
	var ms = open_scene("res://maps/elyndor/elyndor_blockout_v02.tscn")
	var p = scene.get_node("Player")
	var cam = scene.get_node("Camera2D")
	await shot("inicio")
	await measure("inicio",ms,false)
	for r in [["encontro",2510,64],["maciço",4010,-128],["raizes",5100,-64],["mirante",9200,-224]]:
		p.position = Vector2(r[1],r[2])
		cam.snap_to_target()
		await shot(r[0])
	var enemy = scene.get_node("Enemies/BarkStalker")
	p.position = enemy.position-Vector2(76,0)
	cam.zoom = Vector2.ONE*0.85
	cam.snap_to_target()
	for i in 12:
		await physics_frame
	var ev = InputEventAction.new()
	ev.action = "attack"
	ev.pressed = true
	Input.parse_input_event(ev)
	for i in 15:
		await physics_frame
	print("COMBAT ",p.current_state," ",enemy.state)
	await shot("combate")
	ms = open_scene("res://tests/abc/TerrainABC.tscn")
	for i in 9:
		scene.select(i)
		await shot("lab"+str(i))
	for d in [4,2,8]:
		if d!=4:
			var start = Time.get_ticks_msec()
			scene.density = d
			scene.assemble()
			ms = Time.get_ticks_msec()-start
		scene.select(8)
		await measure("carga"+str(d),ms,false)
		await measure("pan"+str(d),ms,true)
		scene.select(4)
		scene.get_node("Camera2D").zoom = Vector2.ONE*1.5
		await shot("perfil"+str(d))
		if d==4:
			scene.select(8)
			var pack_ms = pack_standard()
			await measure("atlas4",pack_ms,false)
			await shot("atlas")
	quit()
