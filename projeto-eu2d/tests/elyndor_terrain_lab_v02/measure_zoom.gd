extends SceneTree

const LAB := preload("res://tests/elyndor_terrain_lab_v02/elyndor_terrain_lab_v02.tscn")
var lab
var folder := OS.get_environment("TEMP").path_join("ely_zoom")
var mode := "window"


func _initialize() -> void:
	_run.call_deferred()


func _wait_frames(count: int) -> void:
	for i in count:
		await RenderingServer.frame_post_draw


func _save(key: String) -> void:
	var err := root.get_texture().get_image().save_png(folder.path_join(mode + "_" + key + ".png"))
	if err != OK:
		push_error("Could not save " + key)


func _run() -> void:
	DirAccess.make_dir_recursive_absolute(folder)
	lab = LAB.instantiate()
	root.add_child(lab)
	await _wait_frames(12)
	lab._select(KEY_2)
	lab.filtering = 3
	lab._refresh()
	for screen in ["window", "full"]:
		mode = screen
		if mode == "full":
			root.mode = Window.MODE_FULLSCREEN
		await _wait_frames(20)
		print(mode, " ", root.size, " ", lab.stats.text)
		for value in [150, 200, 225, 250, 275, 300, 325, 350, 500]:
			lab._set_zoom(value)
			lab.camera.set_physics_process(true)
			lab.camera.snap_to_target()
			await _wait_frames(8)
			_save(str(value))
			print("center ", value, " ", lab.camera.position)
			var times: Array[float] = []
			var last := Time.get_ticks_usec()
			for i in 40:
				await RenderingServer.frame_post_draw
				var now := Time.get_ticks_usec()
				times.append((now - last) / 1000.0)
				last = now
			times.sort()
			print("timing ", mode, " ", value, " ", times[19], " ", times[37])
			# Isolate sampling phase from level limits on a fixed interior patch.
			lab.camera.set_physics_process(false)
			var scale_y: float = root.get_screen_transform().get_scale().y * lab.camera.zoom.y
			for f in [0, 3]:
				lab.filtering = f
				lab._refresh()
				for phase in 2:
					lab.camera.position = Vector2(1450 + phase * 0.5 / scale_y, -160)
					lab.camera.force_update_scroll()
					await _wait_frames(3)
					_save("%d_%d_%d" % [value, f, phase])
	root.mode = Window.MODE_WINDOWED
	quit()
