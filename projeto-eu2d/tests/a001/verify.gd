extends SceneTree

var lab
var folder := OS.get_environment("TEMP").path_join("ely_a001_v10")
var failures := 0


func _initialize() -> void:
	run.call_deferred()


func check(ok: bool, label: String) -> void:
	print("OK " if ok else "FAIL ", label, " ", lab.player.position, " ", lab.player.current_state)
	if not ok:
		failures += 1


func frames(n: int) -> void:
	for i in n:
		await RenderingServer.frame_post_draw


func capture(key: String) -> void:
	await frames(3)
	var image := root.get_texture().get_image()
	if image.save_png(folder.path_join(key+".png")) != OK:
		failures += 1


func run() -> void:
	DirAccess.make_dir_recursive_absolute(folder)
	lab = load("res://tests/a001/A001.tscn").instantiate()
	root.add_child(lab)
	await frames(15)
	var p = lab.player
	check(p.is_on_floor() and p.current_state == "idle","idle")
	await capture("inicio")
	lab.select_mode(0)
	lab.zoom_index = 2
	lab.bg = 2
	lab.grid = true
	lab.refresh()
	await capture("individual")
	lab.grid = false
	lab.guides = false
	lab.get_node("HUD").hide()
	lab.select_mode(1)
	check(lab.shape.shape.size.x == 512,"B")
	await frames(10)
	await capture("quatro")
	lab.adjusted = true
	lab.refresh()
	await capture("quatro_y13")
	lab.select_mode(3)
	lab.bg = 0
	lab.zoom_index = 1
	lab.refresh()
	await frames(15)
	Input.action_press("move_right")
	for i in 60: await physics_frame
	check(p.is_on_floor() and p.position.x > 330 and p.current_state == "walk","walk")
	await capture("walk")
	Input.action_press("run")
	for i in 80: await physics_frame
	check(p.is_on_floor() and p.position.x > 780 and p.current_state == "run","run")
	await capture("run")
	var prev: float = p.position.x
	Input.action_release("move_right")
	Input.action_press("move_left")
	for i in 60: await physics_frame
	check(p.position.x < prev and p.velocity.x < 0 and p.is_on_floor(),"reverse")
	Input.action_release("move_left")
	Input.action_release("run")
	for i in 40: await physics_frame
	Input.action_press("jump")
	for i in 3: await physics_frame
	Input.action_release("jump")
	for i in 24: await physics_frame
	check(p.position.y < -60 and not p.is_on_floor(),"jump")
	await capture("jump")
	for i in 85: await physics_frame
	check(absf(p.position.y)<0.2 and p.is_on_floor(),"land")
	await capture("land")
	lab.adjusted = false
	lab.select_mode(2)
	check(lab.shape.shape.size.x == 2048,"C")
	for screen in ["window","full"]:
		if screen == "full":
			root.mode = Window.MODE_FULLSCREEN
		await frames(24)
		print(screen," ",root.size," viewport ",root.get_texture().get_image().get_size()," mode ",root.mode)
		for z in [0,1]:
			for alt in [false,true]:
				lab.nearest = alt
				lab.zoom_index = z
				lab.bg = 0
				lab.refresh()
				await frames(12)
				var key := "%s_%d_%d" % [screen,z,int(alt)]
				var start := Time.get_ticks_usec()
				var last := start
				var times: Array[float] = []
				for i in 90:
					lab.camera.position.x = 934 + i * 2
					await RenderingServer.frame_post_draw
					var now := Time.get_ticks_usec()
					times.append((now-last)/1000.0)
					last = now
				times.sort()
				print("%s fps %.2f p95ms %.2f static %d texture %d video %d" % [
					key,90000000.0/(last-start),times[85],OS.get_static_memory_usage(),
					RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TEXTURE_MEM_USED),
					RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_VIDEO_MEM_USED)])
				lab.refresh()
				await capture(key)
				for phase in [0,1]:
					for color in [3,4]:
						lab.bg = color
						lab.refresh()
						lab.camera.position.x += phase*0.5/(root.size.x/640.0*lab.camera.zoom.x)
						await capture(key+"_%d_%d"%[phase,color])
	root.mode = Window.MODE_WINDOWED
	await frames(6)
	print("failures ",failures)
	quit(1 if failures else 0)
