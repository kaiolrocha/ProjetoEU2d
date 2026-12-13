extends SceneTree
## godot --headless --path projeto-eu2d --fixed-fps 60 --script res://tests/root_centipede_test.gd

const Centipede = preload("res://root_centipede.gd")
const Player = preload("res://player.gd")
const State = Centipede.State
const ENEMY_SCENE := preload("res://root_centipede.tscn")
const PLAYER_SCENE := preload("res://Player.tscn")

var _checks := 0
var _failures := 0
var _stage: Node2D


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	await _test_assets_and_patrol()
	await _test_cycle_phase()
	await _test_tunnel_and_wall()
	await _test_edge()
	await _test_small_drop()
	await _test_chase()
	await _test_elyndor()
	print("Root Centipede: %d checks, %d failures" % [_checks, _failures])
	quit(1 if _failures else 0)


func _test_assets_and_patrol() -> void:
	_setup()
	_solid(Rect2(-900, 0, 1800, 64))
	var enemy := _spawn_enemy(Vector2.ZERO)
	var library := enemy.sprite.sprite_frames
	var expected := {&"idle": [8, 8, true], &"crawl_start": [6, 12, false],
		&"crawl": [32, 24, true], &"crawl_fast": [48, 40, true], &"crawl_stop": [6, 12, false],
		&"turn": [12, 16, false], &"attack_telegraph": [12, 16, false],
		&"attack_bite": [16, 32, false], &"attack_recovery": [12, 16, false],
		&"hurt": [6, 20, false], &"death": [24, 16, false], &"death_idle": [4, 4, false]}
	_check(library.get_animation_names().size() == expected.size(), "twelve clips")
	var pages := {}
	var clip_index := 0
	for animation: StringName in expected:
		var settings: Array = expected[animation]
		_check(library.get_frame_count(animation) == settings[0]
			and library.get_animation_speed(animation) == settings[1]
			and library.get_animation_loop(animation) == settings[2], "timing for " + animation)
		for index in library.get_frame_count(animation):
			var frame := library.get_frame_texture(animation, index) as AtlasTexture
			var expected_height := 176 if animation == &"crawl_fast" else (144 if clip_index < 5 else 224)
			_check(frame != null and frame.get_size() == Vector2(480, expected_height) and frame.filter_clip,
				"atlas canvas and halo")
			pages[frame.atlas] = true
		clip_index += 1
	for page: Texture2D in pages:
		_check(maxf(page.get_width(), page.get_height()) <= 2048, "each atlas fits the texture limit")
	_check(enemy.hurtbox.monitorable and enemy.attack_shape.disabled and not enemy.debug_label.visible,
		"active hurtbox, inactive attack shape and hidden debug")
	var states: Array[int] = [State.IDLE]
	var max_x := 0.0
	var flipped_from_idle := false
	var continuous := true
	var starts_from_idle := true
	for i in 535:
		var previous_facing := enemy.facing
		var previous_state := enemy.state
		var previous_x := enemy.position.x
		await physics_frame
		if enemy.state != states.back():
			states.append(enemy.state)
		if previous_facing != enemy.facing:
			flipped_from_idle = previous_state == State.TURN and enemy.state == State.IDLE and enemy.sprite.flip_h
		if enemy.state == State.CRAWL_START and previous_state != State.CRAWL_START:
			starts_from_idle = starts_from_idle and previous_state == State.IDLE
		continuous = continuous and absf(enemy.position.x - previous_x) < 2.0
		max_x = maxf(max_x, enemy.position.x)
	_check(states.slice(0, 7) == [State.IDLE, State.CRAWL_START, State.CRAWL, State.CRAWL_STOP, State.TURN, State.IDLE, State.CRAWL_START],
		"patrol completes start and stop before next start")
	_check(flipped_from_idle and starts_from_idle, "flip occurs once at the end of the turn")
	_check(max_x > 90.0 and max_x <= 110.0 and continuous, "patrol stays within its limit with continuous movement")
	await _cleanup()


func _test_cycle_phase() -> void:
	_setup()
	var enemy := _spawn_enemy(Vector2.ZERO)
	enemy.set_physics_process(false)
	enemy._set_state(State.CRAWL)
	enemy.sprite.set_frame_and_progress(31, 0.5)
	enemy._set_state(State.CRAWL_FAST)
	_check(enemy.sprite.frame == 47 and is_equal_approx(enemy.sprite.frame_progress, 0.25),
		"32-to-48 preserves cycle phase near the end")
	_check(enemy.sprite.offset.y == -56.0, "taller fast canvas retains the ground pivot")
	enemy._set_state(State.CRAWL)
	_check(enemy.sprite.frame == 31 and is_equal_approx(enemy.sprite.frame_progress, 0.5),
		"48-to-32 restores the same fractional phase")
	_check(enemy.sprite.offset.y == -40.0, "normal canvas retains the ground pivot")

	enemy.sprite.set_frame_and_progress(16, 0.0)
	enemy._set_state(State.CRAWL_FAST)
	_check(enemy.sprite.frame == 24 and is_zero_approx(enemy.sprite.frame_progress),
		"mid-cycle phase lands on the first pose of part two")
	enemy.sprite.set_frame_and_progress(23, 0.95)
	await _ticks(3)
	_check(enemy.sprite.frame >= 24 and enemy.sprite.frame < 28,
		"fast crawl crosses the sheet boundary without restarting")

	for clip: int in [State.CRAWL, State.CRAWL_FAST]:
		enemy._set_state(clip)
		var count := enemy.sprite.sprite_frames.get_frame_count(enemy.sprite.animation)
		enemy.sprite.set_frame_and_progress(count - 1, 0.95)
		await _ticks(6)
		_check(enemy.sprite.is_playing() and enemy.sprite.frame < 5, "loop wraps into its first poses")

	enemy._set_state(State.CRAWL_STOP)
	_check(enemy.sprite.frame == 0 and enemy.sprite.offset.y == -40.0,
		"exit from the taller loop starts the original stop at its ground pivot")
	await _cleanup()


func _test_tunnel_and_wall() -> void:
	_setup()
	_solid(Rect2(-900, 0, 1800, 64))
	_solid(Rect2(180, -192, 128, 64))
	_solid(Rect2(620, -80, 32, 80))
	var enemy := _spawn_enemy(Vector2.ZERO, 750.0, 750.0)
	var max_x := 0.0
	var saw_wall := false
	var grounded := true
	for i in 1350:
		await physics_frame
		max_x = maxf(max_x, enemy.position.x)
		saw_wall = saw_wall or enemy._wall_ahead
		if i > 2:
			grounded = grounded and enemy.is_on_floor()
	_check(max_x > 308.0 + 136.0 and grounded, "entire body clears a 128-unit tunnel on flat ground")
	_check(saw_wall and max_x <= 620.0 - 136.0 and enemy.facing < 0.0,
		"brakes at a solid wall and turns")
	await _cleanup()


func _test_edge() -> void:
	_setup()
	_solid(Rect2(-640, 0, 1000, 32), true)
	_solid(Rect2(360, 32, 400, 32))
	var enemy := _spawn_enemy(Vector2(0, -2), 500.0, 500.0)
	var max_x := 0.0
	var lowest := -2.0
	var saw_edge := false
	for i in 630:
		await physics_frame
		max_x = maxf(max_x, enemy.position.x)
		lowest = maxf(lowest, enemy.position.y)
		saw_edge = saw_edge or enemy._ledge_ahead
	_check(saw_edge and max_x > 150.0 and max_x + Centipede.GROUND_REACH <= 360.0 and lowest < 1.0,
		"one-way ledge protects front supports at a 32-unit drop")
	_check(enemy.facing < 0.0, "patrol turns back on the platform")
	await _cleanup()


func _test_small_drop() -> void:
	_setup()
	_solid(Rect2(-600, 0, 820, 64))
	_solid(Rect2(220, 6, 950, 64))
	var enemy := _spawn_enemy(Vector2.ZERO, 650.0, 650.0)
	await _ticks(1110)
	_check(enemy.position.x > 356.0 and absf(enemy.position.y - 6.0) < 0.2 and enemy.is_on_floor(),
		"floor snap handles a 6-unit descent once the full body crosses the lip")
	await _cleanup()


func _test_chase() -> void:
	_setup()
	_solid(Rect2(-1300, 0, 2600, 64))
	var enemy := _spawn_enemy(Vector2.ZERO, 180.0, 950.0)
	enemy.detection_range = 400.0
	enemy.lose_target_range = 480.0
	enemy.cooldown_remaining = 60.0
	enemy.approach_distance = 228.0
	var player := PLAYER_SCENE.instantiate() as Player
	player.position = Vector2(1200, 0)
	_stage.add_child(player)

	await _ticks(90)
	_check(enemy.state == State.CRAWL, "patrol before detection")
	player.position = Vector2(enemy.position.x + 385.0, 0)
	var phase_kept := false
	for i in 20:
		var previous_phase := (enemy.sprite.frame + enemy.sprite.frame_progress) / 32.0
		await physics_frame
		if enemy.state == State.CRAWL_FAST:
			var fast_phase := (enemy.sprite.frame + enemy.sprite.frame_progress) / 48.0
			phase_kept = absf(wrapf(fast_phase - previous_phase, -0.5, 0.5)) < 0.08
			break
	_check(phase_kept, "enters fast crawl without restarting the cycle")

	# While outside acquisition but inside the loss radius, keep chasing.
	player.position = Vector2(enemy.position.x + 444.0, 0)
	await _ticks(6)
	_check(enemy._target == player and enemy.state == State.CRAWL_FAST, "detection hysteresis")
	player.position = Vector2(enemy.position.x + 350.0, 0)
	await _ticks(300)
	_check(enemy.state == State.IDLE and is_zero_approx(enemy.velocity.x)
		and enemy._target == player and enemy.position.x > 100.0, "brakes near the player and waits")
	var stopped_x := enemy.position.x
	player.position = Vector2(stopped_x + 238.0, 0)
	await _ticks(60)
	_check(is_equal_approx(stopped_x, enemy.position.x), "proximity deadband prevents movement chatter")
	_check(player.health.current_hp == player.health.max_hp, "no contact damage")
	player.position = Vector2(-1200, 0)
	await _ticks(310)
	_check(not is_instance_valid(enemy._target) and enemy.facing < 0.0,
		"loses the player and returns to its patrol direction")
	player.position = Vector2(enemy.position.x - 300.0, -160.0)
	await physics_frame
	await physics_frame
	_check(not is_instance_valid(enemy._target), "ignores unreachable target above")
	await _cleanup()


func _test_elyndor() -> void:
	_setup()
	var start := Time.get_ticks_usec()
	var level := load("res://maps/elyndor/elyndor_blockout_v01.tscn") as PackedScene
	var enemy := level.instantiate()
	print("Elyndor load and instantiate (headless ms): ", (Time.get_ticks_usec() - start) / 1000.0)
	_stage.add_child(enemy)
	var centipede := enemy.get_node("Enemies/RootCentipede") as Centipede
	var home_x := centipede.position.x
	await _ticks(80)
	_check(centipede != null and centipede.position.x > home_x and centipede.is_on_floor(),
		"Elyndor instance patrols the lower route")
	await _cleanup()

	_setup()
	_solid(Rect2(-1200, 0, 2400, 64))
	var library: SpriteFrames
	start = Time.get_ticks_usec()
	var instances: Array[Centipede] = []
	for i in 24:
		var instance := _spawn_enemy(Vector2(float(i) * 2.0, 0))
		instances.append(instance)
		if library == null:
			library = instance.sprite.sprite_frames
	var instantiate_ms := (Time.get_ticks_usec() - start) / 1000.0
	start = Time.get_ticks_usec()
	await _ticks(240)
	print("Headless 24 instances, instantiate ms: ", instantiate_ms,
		"; 240 fixed ticks ms: ", (Time.get_ticks_usec() - start) / 1000.0)
	var all_active := true
	for instance in instances:
		all_active = all_active and instance.is_on_floor() and instance.sprite.sprite_frames == library
	_check(all_active, "24 simultaneous instances share the animation library and stay supported")
	await _cleanup()


func _check(ok: bool, label: String) -> void:
	_checks += 1
	if not ok:
		_failures += 1
		push_error(label)


func _setup() -> void:
	_stage = Node2D.new()
	root.add_child(_stage)


func _cleanup() -> void:
	_stage.queue_free()
	await process_frame


func _ticks(count: int) -> void:
	for i in count:
		await physics_frame


func _spawn_enemy(at: Vector2, patrol_limit := 110.0, territory_limit := 216.0) -> Centipede:
	var enemy := ENEMY_SCENE.instantiate() as Centipede
	enemy.position = at
	enemy.patrol_range = patrol_limit
	enemy.territory_radius = territory_limit
	_stage.add_child(enemy)
	return enemy


func _solid(rect: Rect2, one_way := false) -> void:
	var body := StaticBody2D.new()
	body.collision_mask = 0
	var shape := RectangleShape2D.new()
	shape.size = rect.size
	var collision := CollisionShape2D.new()
	collision.shape = shape
	collision.position = rect.get_center()
	collision.one_way_collision = one_way
	body.add_child(collision)
	_stage.add_child(body)
