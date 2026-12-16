extends SceneTree

var lab
var folder := OS.get_environment("TEMP").path_join("ely02_samples")
var mode := "window"


func _initialize() -> void:
	_run.call_deferred()


func _frames(count: int) -> void:
	for i in count:
		await RenderingServer.frame_post_draw


func _sample(phase: float) -> void:
	var ratio := minf(root.size.x / 640.0, root.size.y / 360.0)
	lab.camera.position = Vector2(1450 + phase / (ratio * lab.camera.zoom.x), -160)
	lab.camera.force_update_scroll()
	await _frames(3)
	var image := root.get_texture().get_image()
	var key := "%s_%d_%d_%d_%d_%d_%d" % [mode, lab.span, lab.density, lab.filtering,
		roundi(lab.camera.zoom.x * 1000), int(lab.corrected), roundi(phase * 2)]
	var err := image.save_png(folder.path_join(key + ".png"))
	if err != OK:
		push_error("Capture failed")


func _run() -> void:
	DirAccess.make_dir_recursive_absolute(folder)
	lab = load("res://tests/elyndor_terrain_lab_v02/elyndor_terrain_lab_v02.tscn").instantiate()
	root.add_child(lab)
	lab.camera.set_physics_process(false)
	await _frames(12)
	root.get_texture().get_image().save_png(folder.path_join("start.png"))
	lab.get_node("Interface").hide()
	for screen in ["window", "full"]:
		mode = screen
		if mode == "full":
			root.mode = Window.MODE_FULLSCREEN
		await _frames(20)
		print(mode, " ", root.size, " ", root.get_texture().get_image().get_size())
		for span in [4, 8]:
			lab.span = span
			for density in [16, 32, 64]:
				lab.density = density
				for f in 4:
					lab.filtering = f
					lab._refresh()
					await _sample(0)
					await _sample(0.5)
					if span == 8 and density == 64:
						lab.corrected = false
						lab._refresh()
						await _sample(0)
						lab.corrected = true
						lab._refresh()
						lab.camera.zoom = Vector2.ONE * 0.5
						await _sample(0)
						await _sample(0.5)
						lab.camera.zoom = Vector2.ONE * 0.225
					if span == 8:
						await _frames(10)
						var times: Array[float] = []
						var last := Time.get_ticks_usec()
						for i in 60:
							lab.camera.position.x = 1450 + i * 2.0
							await RenderingServer.frame_post_draw
							var now := Time.get_ticks_usec()
							times.append((now - last) / 1000.0)
							last = now
						times.sort()
						print(mode, " ", density, " ", f, " median/p95 ", times[29], " ", times[56])
	root.mode = Window.MODE_WINDOWED
	quit()
