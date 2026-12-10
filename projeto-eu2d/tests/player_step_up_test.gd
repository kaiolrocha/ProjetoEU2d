extends SceneTree

const Stage := preload("res://tests/StepUpTest.tscn")
const Dummy := preload("res://training_dummy.tscn")
const PlayerController := preload("res://player.gd")
const PhysicsHz := 60.0

var _stage: Node2D
var _player: PlayerController
var _failures := 0
var _steps: Array[Vector3] = []
var _airborne_step := false

func _initialize() -> void:
	_run.call_deferred()

func _run() -> void:
	for direction in [-1, 1]:
		for running in [false, true]:
			await _cross_step(220.0, 390.0, 24.0, direction, running)
			await _cross_step(600.0, 780.0, 42.0, direction, running)
		await _blocked(990.0, 1170.0, direction, "over-height")
		await _blocked(3600.0, 3810.0, direction, "low ceiling")
		await _stairs_and_ramp(direction)
		await _one_way(direction)
	await _configuration()
	await _actions()
	await _non_terrain()
	await _obstructed_landings()
	await _tile_layers()
	print("Player Auto Step-Up test failures: ", _failures)
	quit(1 if _failures else 0)

func _cross_step(left: float, right: float, height: float, direction: int, running: bool) -> void:
	var edge := _entry(left, right, direction)
	await _setup(Vector2(edge - direction * 110.0, 0.0))
	var before: float = _player.stamina.current_stamina
	var walk_speed: float = _player.speed
	var run_speed: float = _player.run_speed
	var target := edge + direction * 48.0
	var label := "%s u, direction %s, running %s" % [height, direction, running]
	Input.action_press(_direction_action(direction))
	if running:
		Input.action_press(&"run")
	var regular_motion := true
	var no_penetration := true
	var peak_advance := 0.0
	var stride := (run_speed if running else walk_speed) / PhysicsHz
	var frames := 0
	while frames < 120 and (_player.position.x - target) * direction < 0.0:
		var previous: Vector2 = _player.position
		var step_count := _steps.size()
		await physics_frame
		frames += 1
		var movement: Vector2 = _player.position - previous
		var advance := movement.x * direction
		var stepped := _steps.size() != step_count
		regular_motion = regular_motion and advance >= -0.15 and movement.y <= _player.floor_snap_length and _player.is_on_floor()
		no_penetration = no_penetration and not _overlaps_solid()
		if advance > stride + 0.15 and not stepped:
			regular_motion = false
		peak_advance = maxf(advance, peak_advance)
	_check(frames < 120 and absf(_player.position.y + height) < 0.2 and _steps.size() == 1
		and not _airborne_step, "lands on the exact top and retains floor contact: " + label)
	_check(regular_motion and no_penetration and peak_advance <= stride + 8.0, "steady grounded movement without penetration: " + label)
	if _steps.size() == 1:
		_check(_steps[0].y > 0.0 and is_equal_approx(_steps[0].y, _steps[0].z), "sprite offsets the physical rise: " + label)
	if running:
		var expected_spend: float = frames * _player.stamina.run_stamina_cost_per_second / PhysicsHz
		_check(absf(before - _player.stamina.current_stamina - expected_spend) < 0.01, "only ordinary running costs stamina: " + label)
	else:
		_check(is_equal_approx(before, _player.stamina.current_stamina), "walking over step spends zero stamina: " + label)
	_release_inputs()
	await _ticks(10)
	_check(is_zero_approx(_player.sprite.position.y), "visual offset settles on the standing pivot: " + label)

func _blocked(left: float, right: float, direction: int, label: String, start_distance := 65.0) -> void:
	var edge := _entry(left, right, direction)
	await _setup(Vector2(edge - direction * start_distance, 0.0))
	Input.action_press(_direction_action(direction))
	await _ticks(35)
	var stopped: Vector2 = _player.position
	await _ticks(15)
	_check(_steps.is_empty() and _player.is_on_floor() and absf(stopped.y) < 0.2
		and (stopped.x - edge) * direction < -17.0 and stopped.distance_to(_player.position) < 0.15
		and not _overlaps_solid(), "stable block in direction %s: %s" % [direction, label])

func _stairs_and_ramp(direction: int) -> void:
	var start := _entry(1310.0, 2220.0, direction)
	var target := _entry(1660.0, 1870.0, direction)
	await _setup(Vector2(start, 0.0))
	Input.action_press(_direction_action(direction))
	Input.action_press(&"run")
	var stayed_grounded := true
	for i in 90:
		await physics_frame
		stayed_grounded = stayed_grounded and _player.is_on_floor()
		if (_player.position.x - target) * direction >= 0.0:
			break
	_check(_steps.size() == 3 and stayed_grounded and not _overlaps_solid()
		and absf(_player.position.y + 72.0) < 0.2, "three consecutive steps while running: %s" % direction)

	start = _entry(2250.0, 2810.0, direction)
	target = _entry(2810.0, 2250.0, direction)
	await _setup(Vector2(start, 0.0))
	Input.action_press(_direction_action(direction))
	var highest := 0.0
	for i in 230:
		await physics_frame
		highest = minf(highest, _player.position.y)
		if (_player.position.x - target) * direction >= 0.0:
			break
	_check(_steps.size() == 1 and highest <= -47.8 and absf(_player.position.y) < 0.2
		and (_player.position.x - target) * direction >= 0.0,
		"climbs an ordinary ramp, climbs the step and returns to the floor: %s" % direction)

func _one_way(direction: int) -> void:
	await _setup(Vector2(_entry(2905.0, 3185.0, direction), 0.0))
	Input.action_press(_direction_action(direction))
	await _ticks(82)
	_check(_steps.is_empty() and absf(_player.position.y) < 0.2
		and (_player.position.x - _entry(3140.0, 2950.0, direction)) * direction > 0.0,
		"walks underneath a one-way at step height: %s" % direction)
	if direction == -1:
		return
	await _setup(Vector2(3315.0, 0.0))
	_player.stamina.stamina_regeneration_rate = 0.0
	Input.action_press(&"jump")
	await _ticks(75)
	_check(_steps.is_empty() and _player.is_on_floor() and absf(_player.position.y + 112.0) < 0.2
		and is_equal_approx(_player.stamina.current_stamina, 90.0), "jumps through a one-way and lands on top")

func _configuration() -> void:
	await _setup(Vector2(140.0, 0.0))
	_player.step_up_height_ratio = 0.0
	Input.action_press(&"move_right")
	await _ticks(40)
	_check(_steps.is_empty() and _player.position.x < 220.0, "zero disables Auto Step-Up")

	await _setup(Vector2(520.0, 0.0))
	_player.step_up_height_ratio = 0.20
	Input.action_press(&"move_right")
	await _ticks(40)
	_check(_steps.is_empty() and _player.position.x < 600.0, "reducing the Inspector ratio rejects the former limit")

	await _setup(Vector2(900.0, 0.0))
	_player.step_up_height_ratio = 0.30
	_player.step_up_visual_duration = 0.0
	_player.stamina.try_consume(100.0)
	Input.action_press(&"move_right")
	await _ticks(48)
	_check(_steps.size() == 1 and absf(_player.position.y + 50.0) < 0.2
		and _player.stamina.current_stamina == 0.0 and _player.sprite.position.y == 0.0,
		"raising the ratio permits a 50 u step with empty stamina and smoothing disabled")

func _actions() -> void:
	await _setup(Vector2(180.0, 0.0))
	Input.action_press(&"crouch")
	Input.action_press(&"move_right")
	await _ticks(45)
	_check(_steps.is_empty() and _player.crouched and _player.position.x < 220.0, "crouched movement cannot climb")

	await _setup(Vector2(195.0, 0.0))
	Input.action_press(&"move_right")
	Input.action_press(&"jump")
	await _ticks(7)
	_check(_steps.is_empty() and _player.current_state == "jump_start" and _player.position.x < 220.0, "jump preparation cannot climb")
	await _ticks(13)
	_check(_steps.is_empty() and not _player.is_on_floor() and _player.velocity.y < 0.0, "rising jump cannot climb")
	await _ticks(26)
	_check(_steps.is_empty() and not _player.is_on_floor() and _player.velocity.y > 0.0, "falling jump cannot climb")

	await _setup(Vector2(191.0, 0.0))
	Input.action_press(&"move_right")
	await _ticks(2)
	_player.attack_requested = &"attack"
	await _ticks(10)
	_check(_steps.is_empty() and _player.current_state == "attack_1" and _player.position.x < 220.0, "attack braking cannot climb")

	for damage in [10, 100]:
		await _setup(Vector2(192.0, 0.0))
		_player.take_damage(DamageHit.new(damage, Vector2.ZERO, Vector2.RIGHT, Vector2(180.0, 0.0)))
		Input.action_press(&"move_right")
		await _ticks(12)
		_check(_steps.is_empty() and _player.position.x < 220.0, "damage or death cannot climb: %s" % damage)

	await _setup(Vector2(200.0, 0.0))
	await _ticks(24)
	_check(_steps.is_empty() and absf(_player.position.x - 200.0) < 0.15, "standing near a step never moves the player")

	await _setup(Vector2(120.0, 0.0))
	Input.action_press(&"move_right")
	Input.action_press(&"run")
	await _ticks(16)
	_release_inputs()
	await _ticks(40)
	_check(_steps.is_empty() and _player.position.x < 220.0, "run braking without direction cannot climb")

func _non_terrain() -> void:
	await _setup(Vector2(125.0, 0.0))
	var dummy := Dummy.instantiate()
	dummy.position.x = 185.0
	var shape := dummy.get_node("CollisionShape2D") as CollisionShape2D
	var low_profile := RectangleShape2D.new()
	low_profile.size = Vector2(30.0, 24.0)
	shape.shape = low_profile
	shape.position.y = -12.0
	_stage.add_child(dummy)
	Input.action_press(&"move_right")
	await _ticks(35)
	_check(_steps.is_empty() and _player.position.x < 170.0, "a low static combat target cannot be climbed")

	await _setup(Vector2(125.0, 0.0))
	var enemy := CharacterBody2D.new()
	enemy.position = Vector2(180.0, -12.0)
	_add_shape(enemy, Vector2(30.0, 24.0))
	Input.action_press(&"move_right")
	await _ticks(35)
	_check(_steps.is_empty() and _player.position.x < 165.0, "a low moving actor's body cannot be climbed")

	await _setup(Vector2(95.0, 0.0))
	var trap := preload("res://spike_trap.tscn").instantiate() as Node2D
	trap.position.x = 162.0
	_stage.add_child(trap)
	Input.action_press(&"move_right")
	await _ticks(15)
	_check(_steps.is_empty() and _player.current_state == "hurt", "the existing spike trap still applies damage without a step")

func _obstructed_landings() -> void:
	await _setup(Vector2(145.0, 0.0))
	# The face leaves room to lift but the head hits this overhang on the forward sweep.
	var overhang := StaticBody2D.new()
	overhang.position = Vector2(228.0, -194.0)
	_add_shape(overhang, Vector2(40.0, 30.0))
	Input.action_press(&"move_right")
	await _ticks(35)
	_check(_steps.is_empty() and absf(_player.position.y) < 0.2 and _player.position.x < 220.0,
		"moving forward from a clear lift is still blocked by overhang")

	await _setup(Vector2(110.0, 0.0))
	var too_narrow := StaticBody2D.new()
	too_narrow.position = Vector2(185.0, -12.0)
	_add_shape(too_narrow, Vector2(5.0, 24.0))
	Input.action_press(&"move_right")
	await _ticks(45)
	_check(_steps.is_empty() and absf(_player.position.y) < 0.2 and _player.position.x < 182.5,
		"rejects a lip without depth for the top probe")

func _tile_layers() -> void:
	for one_way in [false, true]:
		await _setup(Vector2(100.0, 0.0))
		var tile_layer := TileMapLayer.new()
		tile_layer.physics_quadrant_size = 1
		tile_layer.position = Vector2(160.0, -32.0)
		var tiles := TileSet.new()
		tiles.tile_size = Vector2i(32, 32)
		tiles.add_physics_layer()
		tiles.set_physics_layer_collision_layer(0, 1)
		var atlas := TileSetAtlasSource.new()
		atlas.texture = ImageTexture.create_from_image(Image.create_empty(32, 32, false, Image.FORMAT_RGBA8))
		atlas.texture_region_size = tiles.tile_size
		var source := tiles.add_source(atlas)
		atlas.create_tile(Vector2i.ZERO)
		var data := atlas.get_tile_data(Vector2i.ZERO, 0)
		data.add_collision_polygon(0)
		data.set_collision_polygon_points(0, 0, PackedVector2Array([
			Vector2(-16, -16), Vector2(16, -16), Vector2(16, 16), Vector2(-16, 16),
		]))
		data.set_collision_polygon_one_way(0, 0, one_way)
		tile_layer.tile_set = tiles
		tile_layer.set_cell(Vector2i.ZERO, source, Vector2i.ZERO)
		tile_layer.set_cell(Vector2i.RIGHT, source, Vector2i.ZERO)
		_stage.add_child(tile_layer)
		await _ticks(2)
		Input.action_press(&"move_right")
		await _ticks(30)
		var expected_top := 0.0 if one_way else -32.0
		_check(_steps.size() == (0 if one_way else 1) and absf(_player.position.y - expected_top) < 0.2,
			"TileMapLayer traversal, one-way %s" % one_way)

func _add_shape(body: PhysicsBody2D, size: Vector2) -> void:
	var shape := CollisionShape2D.new()
	var rectangle := RectangleShape2D.new()
	rectangle.size = size
	shape.shape = rectangle
	body.add_child(shape)
	_stage.add_child(body)

func _setup(spawn: Vector2) -> void:
	_release_inputs()
	if is_instance_valid(_stage):
		_stage.queue_free()
		await _ticks(2)
	_stage = Stage.instantiate()
	_player = _stage.get_node("Player")
	_player.position = spawn
	_steps.clear()
	_airborne_step = false
	_player.stepped_up.connect(func(height: float) -> void:
		_steps.append(Vector3(_player.position.x, height, _player.sprite.position.y))
		_airborne_step = _airborne_step or not _player.is_on_floor()
	)
	root.add_child(_stage)
	await _ticks(25)

func _overlaps_solid() -> bool:
	var capsule := _player.standing_shape.duplicate() as CapsuleShape2D
	# Ignore the engine margin and contact at the outer skin only.
	capsule.height -= 0.4
	capsule.radius -= 0.2
	var query := PhysicsShapeQueryParameters2D.new()
	query.shape = capsule
	query.transform = _player.body_collision.global_transform
	query.collision_mask = _player.collision_mask
	query.exclude = [_player.get_rid()]
	return not _player.get_world_2d().direct_space_state.intersect_shape(query, 1).is_empty()

func _entry(left: float, right: float, direction: int) -> float:
	return left if direction > 0 else right

func _direction_action(direction: int) -> StringName:
	return &"move_right" if direction > 0 else &"move_left"

func _release_inputs() -> void:
	for action in [&"move_left", &"move_right", &"run", &"crouch", &"jump"]:
		Input.action_release(action)

func _ticks(count: int) -> void:
	for i in count:
		await physics_frame

func _check(passed: bool, description: String) -> void:
	if not passed:
		_failures += 1
		printerr("FAIL: ", description)
