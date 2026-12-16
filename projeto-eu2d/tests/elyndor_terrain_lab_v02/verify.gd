extends SceneTree

const LAB := preload("res://tests/elyndor_terrain_lab_v02/elyndor_terrain_lab_v02.tscn")
var lab
var failures := 0


func _initialize() -> void:
	_run.call_deferred()


func _check(ok: bool, context: String) -> void:
	if not ok:
		failures += 1
		push_error(context)


func _press(code: Key) -> void:
	var event := InputEventKey.new()
	event.keycode = code
	event.pressed = true
	root.push_input(event)
	event.pressed = false
	root.push_input(event)


func _click(control: Control, fraction := 0.5) -> void:
	var point := control.global_position + control.size * Vector2(fraction, 0.5)
	var motion := InputEventMouseMotion.new()
	motion.position = point
	root.push_input(motion, true)
	for down in [true, false]:
		var mouse := InputEventMouseButton.new()
		mouse.button_index = MOUSE_BUTTON_LEFT
		mouse.position = point
		mouse.pressed = down
		root.push_input(mouse, true)


func _check_zoom() -> void:
	_check(lab.slider.value == 225, "Initial zoom")
	_press(KEY_7)
	_check(lab.span == 4, "7 selects 4x4")
	_press(KEY_8)
	_press(KEY_KP_2)
	_check(lab.span == 8 and lab.density == 32, "8 and keypad 2")
	_press(KEY_1)
	_click(lab.choices[1])
	_check(lab.density == 32 and lab.modules.surface.get_width() == 256, "32 px button")
	_click(lab.slider, 0.01)
	_check(lab.slider.value == 150, "Slider minimum")
	_check(is_equal_approx(lab.camera.position.x, 2048.0), "Centered wide view")
	_click(lab.slider, 0.99)
	_check(lab.slider.value == 500, "Slider maximum")
	_check(absf(lab.camera.position.x - lab.get_node("Player").position.x) < 640, "Player in view")
	_press(KEY_MINUS)
	_check(lab.slider.value == 495, "Zoom step")
	for i in lab.PRESETS.size():
		_click(lab.choices[5 + i])
		_check(lab.camera.zoom.is_equal_approx(Vector2.ONE * lab.PRESETS[i] / 1000.0), "Preset")
	_click(lab.choices[6])
	_check(lab.camera.zoom.is_equal_approx(Vector2.ONE * 0.225), "Preset reset")


func _run() -> void:
	lab = LAB.instantiate()
	root.add_child(lab)
	for i in 10:
		await physics_frame
	var player: CharacterBody2D = lab.get_node("Player")
	var geometry: StaticBody2D = lab.get_node("Geometry")
	_check(player.is_on_floor() and absf(player.position.y) < 1, "Spawn")
	_check(root.content_scale_size == Vector2i(640, 360), "Viewport")
	_check(lab.get_node("Backdrop/Base").size == Vector2(640, 360), "Backdrop")
	_check(geometry.get_child_count() == 9, "Geometry")
	_check_zoom()
	for body in geometry.get_children():
		var corner: Vector2 = body.position - body.shape.size / 2
		_check(corner == corner.snapped(Vector2.ONE * 32), "Origin")
		_check(body.shape.size == body.shape.size.snapped(Vector2.ONE * 32), "Dimensions")
	var spawn := player.position
	var center: Vector2 = lab.camera.position
	for block in [4, 8]:
		_press(KEY_4 if block == 4 else KEY_KP_8)
		_check(lab.span == block, "Module")
		for i in 3:
			_press(KEY_1 + i)
			_check(lab.density == 16 << i, "Density")
			for j in 2:
				_press(KEY_T)
				_check(lab.corrected == (j == 1), "Edge switch")
				for texture in lab.modules.values():
					var image: Image = texture.get_image()
					_check(image.get_size() == Vector2i.ONE * block * (16 << i), "Size")
					_check(image.has_mipmaps() and image.get_format() == Image.FORMAT_RGBA8, "RGBA8 + mipmaps")
				for k in 4:
					_press(KEY_F)
					_check(lab.terrain.texture_filter == lab.MODES[(k + 1) % 4], "Filter")
					await process_frame
				_check(player.position.is_equal_approx(spawn), "Player moved")
				_check(lab.camera.position.is_equal_approx(center), "Camera moved")
	_press(KEY_M)
	_check(lab.span == 4, "Toggle")
	for code in [KEY_V, KEY_I, KEY_G, KEY_Z, KEY_B, KEY_E, KEY_F, KEY_F]:
		_press(code)
	await process_frame
	await process_frame
	_check(lab.get_node("Interface/Panel").size.x <= 624, "Interface overflow")
	_check(lab.grid and lab.colliders and lab.labels and lab.seams and lab.borders and lab.camera.zoom.x == 0.5, "Guides")
	_press(KEY_N)
	_press(KEY_H)
	_check(not (lab.seams or lab.borders or lab.grid or lab.colliders or lab.labels or lab.get_node("Interface").visible), "Clean view")
	_press(KEY_Z)
	_check(lab.camera.zoom.is_equal_approx(Vector2.ONE * 0.225), "Reset zoom")
	_press(KEY_H)
	Input.action_press("move_right")
	for i in 60:
		await physics_frame
		if i == 10:
			_click(lab.slider, 0.01)
		if i == 15:
			_click(lab.slider, 0.99)
			_check(absf(lab.camera.position.x - player.position.x) < 640, "Moving player in view")
		if i == 20:
			_click(lab.choices[6])
		if i == 30:
			_press(KEY_EQUAL)
			_check(lab.slider.value == 230, "Zoom while walking")
			_press(KEY_M)
			_press(KEY_1)
	Input.action_release("move_right")
	print("Walk ", player.position)
	_check(player.position.x > spawn.x + 120 and player.is_on_floor(), "Walking across joins")
	player.position = Vector2(62 * 32, 0)
	Input.action_press("move_right")
	Input.action_press("run")
	for i in 90:
		await physics_frame
		if i % 5 == 0:
			_press(KEY_EQUAL)
		if player.position.x > 74 * 32:
			break
	Input.action_release("move_right")
	Input.action_release("run")
	print("Steps ", player.position)
	_check(player.position.x > 73 * 32 and absf(player.position.y + 96) < 1, "Steps")
	for i in 35:
		await physics_frame
	player.position = Vector2(81 * 32, -96)
	player.velocity = Vector2.ZERO
	for i in 8:
		await physics_frame
	Input.action_press("jump")
	for i in 3:
		await physics_frame
	Input.action_release("jump")
	for i in 100:
		await physics_frame
		if i % 10 == 0:
			_click(lab.choices[5 + (i / 10) % 8])
	print("Platform ", player.position)
	_check(player.is_on_floor() and absf(player.position.y + 192) < 1, "Platform landing")
	print("Lab checks completed, failures = ", failures)
	quit(1 if failures else 0)
