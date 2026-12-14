extends SceneTree

var lab
var folder := OS.get_environment("TEMP").path_join("elyndor_family_a")
var report: FileAccess


func _initialize() -> void:
	run.call_deferred()


func frames(n: int) -> void:
	for i in n:
		await RenderingServer.frame_post_draw


func shot(label: String, crop := Rect2i()) -> void:
	await frames(3)
	var img := root.get_texture().get_image()
	if crop.has_area():
		img = img.get_region(crop)
	assert(img.save_png(folder.path_join(label+".png"))==OK)


func measure() -> void:
	for profile in [0,1,2]:
		lab.profile_index = profile
		var start := Time.get_ticks_usec()
		lab.assemble()
		var ms := (Time.get_ticks_usec()-start)/1000.0
		for zoom in 4:
			lab.zoom_index = zoom
			lab.refresh()
			for pan in [0,1]:
				lab.camera.position.x = 1024
				await frames(10)
				start = Time.get_ticks_usec()
				for frame in 60:
					lab.camera.position.x += pan*2
					await RenderingServer.frame_post_draw
				var mean := (Time.get_ticks_usec()-start)/60000.0
				var label := "%dx%d_%s_%d_%d"%[root.size.x,root.size.y,lab.terrain.profile,zoom,pan]
				report.store_line("%s;%.3f;%.3f;%.2f"%[label,ms,mean,1000/mean])
				report.flush()
			if root.mode==Window.MODE_WINDOWED:
				for phase in 3:
					lab.camera.position.x = 1024+0.5*phase/(2*lab.camera.zoom.x)
					await shot("phase_%s_%d_%d"%[lab.terrain.profile,zoom,phase],Rect2i(512,96,256,528))


func run() -> void:
	DirAccess.make_dir_recursive_absolute(folder)
	Engine.max_fps = 0
	print(RenderingServer.get_video_adapter_name(), " ", RenderingServer.get_current_rendering_driver_name())
	lab = load("res://tests/family_a/FamilyA.tscn").instantiate()
	root.add_child(lab)
	if "--ambiente" in OS.get_cmdline_user_args():
		lab.get_node("HUD").hide()
		lab.select_mode(6)
		for i in 25:
			await physics_frame
		await shot("ambiente_linear")
		quit()
		return
	# Preserva o protocolo original das medições de v1.0.
	lab.mips = true
	lab.refresh()
	await shot("painel")
	lab.get_node("HUD").hide()
	lab.bg = 2
	lab.select_mode(2)
	for index in 64:
		lab.cursor = index
		lab.assemble()
		await shot("pair_%02d"%index,Rect2i(576,226,128,282))
	lab.bg = 0
	lab.select_mode(3)
	for index in 3:
		lab.cursor = index
		lab.assemble()
		await shot("transicao%d"%index)
	lab.select_mode(4)
	await shot("misto")
	lab.select_mode(6)
	await frames(35)
	await shot("ambiente")
	lab.select_mode(5)
	lab.zoom_index = 2
	lab.refresh()
	for i in 24:
		await physics_frame
	await shot("idle")
	Input.action_press("move_right")
	for i in 35:
		await physics_frame
	await shot("andar")
	Input.action_press("run")
	for i in 60:
		await physics_frame
	await shot("correr")
	Input.action_release("run")
	Input.action_press("jump")
	for i in 22:
		await physics_frame
	await shot("salto")
	Input.action_release("jump")
	for i in 65:
		await physics_frame
	Input.action_press("crouch")
	for i in 32:
		await physics_frame
	await shot("agachar")
	Input.action_release("move_right")
	Input.action_release("crouch")
	lab.bg = 2
	lab.select_mode(4)
	report = FileAccess.open(folder.path_join("render.csv"),FileAccess.WRITE)
	report.store_line("tela_perfil_zoom_pan;montagem_ms;quadro_ms;fps")
	await measure()
	root.mode = Window.MODE_FULLSCREEN
	await frames(30)
	print("fullscreen ",root.mode," ",root.size)
	await measure()
	report.close()
	quit()
