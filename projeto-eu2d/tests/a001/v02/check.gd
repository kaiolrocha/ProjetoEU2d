extends SceneTree

var lab
var folder := OS.get_environment("TEMP").path_join("a001_v02")
var failed := false


func _initialize() -> void:
	run.call_deferred()


func frames(n: int) -> void:
	for i in n:
		await RenderingServer.frame_post_draw


func capture(key: String) -> void:
	await frames(3)
	var img := root.get_texture().get_image()
	if img.save_png(folder.path_join(key + ".png")) != OK:
		failed = true


func run() -> void:
	DirAccess.make_dir_recursive_absolute(folder)
	Engine.max_fps = 0
	lab = load("res://tests/a001/v02/A001v02.tscn").instantiate()
	root.add_child(lab)
	await frames(20)
	print(RenderingServer.get_video_adapter_name(), " ", root.size, " ", Engine.max_fps)
	await capture("hud")
	for mode in 4:
		lab.select_mode(mode)
		lab.grid = true
		lab.zoom_index = [2, 2, 0, 1][mode]
		lab.bg = 2
		lab.refresh()
		await capture("mode%d" % mode)
		if lab.shape.shape.size != Vector2([128,512,2048,2048][mode],128):
			failed = true
	lab.grid = false
	lab.guides = false
	lab.bg = 0
	lab.get_node("HUD").hide()
	for i in 5:
		var start := Time.get_ticks_usec()
		lab.load_width(i)
		var load_ms := (Time.get_ticks_usec()-start)/1000.0
		if lab.images[0].get_width() != lab.WIDTHS[i]:
			failed = true
		lab.select_mode(3)
		lab.zoom_index = 0
		lab.refresh()
		await frames(12)
		Input.action_press("move_right")
		Input.action_press("run")
		for j in 30:
			await physics_frame
		print("run ",lab.player.position, " ",lab.player.current_state)
		if not lab.player.is_on_floor() or lab.player.position.x <= 256 or lab.player.current_state != "run":
			failed = true
		await capture("run%d" % i)
		Input.action_release("move_right")
		Input.action_release("run")
		lab.select_mode(2)
		lab.player.hide()
		for state in [true, false]:
			lab.mips = state
			lab.refresh()
			await frames(10)
			start = Time.get_ticks_usec()
			for k in 90:
				lab.camera.position.x = 1024 + k*0.7
				await RenderingServer.frame_post_draw
			var ms := (Time.get_ticks_usec()-start)/90000.0
			print(lab.WIDTHS[i]," ", lab.bytes," load %.2f mips %s frame %.3f" % [load_ms,state,ms])
			for phase in 3:
				lab.camera.position.x = 1024 + phase*0.5/0.55
				await capture("p%d_%d_%d" % [i,int(state),phase])
		lab.mips = true
		lab.select_mode(0)
		lab.zoom_index = 3
		lab.refresh()
		await capture("detail%d" % i)
	print("FAIL" if failed else "PASS")
	quit(int(failed))
