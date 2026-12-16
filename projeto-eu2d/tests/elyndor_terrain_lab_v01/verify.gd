extends SceneTree

const LAB := preload("res://tests/elyndor_terrain_lab_v01/elyndor_terrain_lab_v01.tscn")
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
	for body in geometry.get_children():
		var corner: Vector2 = body.position - body.shape.size / 2
		_check(corner == corner.snapped(Vector2.ONE * 32), "Origin")
		_check(body.shape.size == body.shape.size.snapped(Vector2.ONE * 32), "Dimensions")
	var bytes := 0
	for size in lab.SIZES:
		for piece in lab.PIECES:
			var image: Image = lab.textures[size][piece].get_image()
			_check(image.get_size() == Vector2i(size, size), piece)
			_check(image.has_mipmaps() and image.get_format() == Image.FORMAT_RGBA8, "RGBA8 + mipmaps")
			bytes += image.get_data_size()
	var spawn := player.position
	_check(lab.camera.zoom.is_equal_approx(Vector2.ONE * 0.225), "Gameplay zoom")
	for i in 5:
		_press(KEY_1 + i)
		_check(lab.sector == i, "Sector")
		for j in 3:
			_press(KEY_F)
			_check(lab.terrain.texture_filter == lab.FILTERS[(2 + j) % 3], "Filter")
			await process_frame
		_check(player.position.is_equal_approx(spawn), "Player moved")
	for code in [KEY_V, KEY_I, KEY_G, KEY_Z]:
		_press(code)
	await process_frame
	await process_frame
	print("Panel ", lab.get_node("Interface/Panel").size, " RGBA bytes ", bytes)
	_check(lab.get_node("Interface/Panel").size.x <= 624, "Interface overflow")
	_check(lab.grid and lab.colliders and lab.labels and lab.camera.zoom.x == 0.5, "Guides")
	_press(KEY_T)
	await process_frame
	_check(not lab.backing, "Raw joins")
	_press(KEY_T)
	_check(lab.backing, "Backfill")
	_press(KEY_N)
	_press(KEY_H)
	_check(not (lab.grid or lab.colliders or lab.labels or lab.get_node("Interface").visible), "Clean view")
	_press(KEY_Z)
	_check(lab.camera.zoom.is_equal_approx(Vector2.ONE * 0.225), "Reset zoom")
	player.position = Vector2(62 * 32, 0)
	Input.action_press("move_right")
	Input.action_press("run")
	for i in 90:
		await physics_frame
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
	print("Platform ", player.position)
	_check(player.is_on_floor() and absf(player.position.y + 192) < 1, "Platform landing")
	print("Lab checks completed, failures = ", failures)
	quit(1 if failures else 0)
