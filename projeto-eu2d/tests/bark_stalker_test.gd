extends SceneTree
## godot --headless --path projeto-eu2d --fixed-fps 60 --script res://tests/bark_stalker_test.gd

const Stalker = preload("res://enemies/bark_stalker.gd")
const Player = preload("res://player/player.gd")
const STALKER_SCENE := preload("res://enemies/bark_stalker.tscn")
const PLAYER_SCENE := preload("res://player/Player.tscn")
const TEST_LEVEL := preload("res://tests/TestLevel.tscn")
const State = Stalker.State

var _failures := 0
var _stage: Node2D
var _stalker: Stalker
var _player: Player


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	await _test_assets_and_patrol()
	await _test_terrain_and_leash()
	await _test_root_pounce(1.0)
	await _test_root_pounce(-1.0)
	await _test_height_and_reactions()
	await _test_existing_level()
	print("Bark Stalker test failures: ", _failures)
	quit(1 if _failures else 0)


func _test_assets_and_patrol() -> void:
	await _setup()
	var counts := {&"idle": 4, &"walk": 8, &"run": 8, &"attack_telegraph": 4,
		&"attack": 6, &"attack_recovery": 4, &"hurt": 4, &"death": 8}
	var frames := _stalker.sprite.sprite_frames
	_check(frames.get_animation_names().size() == counts.size(), "eight sprite animations")
	for animation: StringName in counts:
		_check(frames.get_frame_count(animation) == counts[animation], "frame count for " + animation)
		var expected_loop := animation in [&"idle", &"walk", &"run"]
		_check(frames.get_animation_loop(animation) == expected_loop, "loop setting for " + animation)
		for i in frames.get_frame_count(animation):
			var image := frames.get_frame_texture(animation, i).get_image()
			var bounds := image.get_used_rect()
			_check(image.get_size() == Vector2i(512, 512) and bounds.has_area()
				and Rect2i(1, 1, 510, 510).encloses(bounds), "transparent margins for %s/%d" % [animation, i])
			if animation == &"idle":
				var height := bounds.size.y * _stalker.sprite.scale.y
				_check(height >= 65.0 and height <= 75.0, "idle matches the master height range")
			if animation == &"walk":
				# The sprite's ground pivot is Y = 448. Allow the antialiased edge around the planted paw.
				_check(absi(bounds.end.y - 448) <= 2, "walk frame %d has a planted paw" % (i + 1))
	_check(_stalker.sprite.scale == Vector2(0.25, 0.25)
		and _stalker.sprite.texture_filter == CanvasItem.TEXTURE_FILTER_LINEAR, "uniform scale and linear filtering")
	_check(_stalker.state == State.IDLE and is_zero_approx(_stalker.position.x), "starts idle on the floor")
	_check(await _until(func() -> bool: return _stalker.position.x > 40.0), "patrol starts on the right")
	_check(_stalker.sprite.animation == &"walk", "walk plays on patrol")
	_check(await _until(func() -> bool: return _stalker.facing < 0.0, 180), "patrol reverses at its limit")
	_check(_stalker.position.x <= _stalker.patrol_range + 0.1 and _stalker.sprite.flip_h
		and _stalker.attack_hitbox.position.x < 0.0, "mirrors sprite and strike position inside patrol range")
	_check(await _until(func() -> bool: return _stalker.position.x < -30.0, 240), "patrol walks back to the left")
	print("PASS checks completed for assets and patrol")


func _test_terrain_and_leash() -> void:
	await _setup(INF, 100.0)
	_check(await _until(func() -> bool: return _stalker.facing < 0.0), "ledge reverses patrol")
	_check(_stalker.position.x < 64.0 and _stalker.is_on_floor(), "ledge reversal occurs on supported ground")

	await _setup(180.0)
	_static_box(Vector2(76, -80), Vector2(20, 160))
	_check(await _until(func() -> bool: return _stalker.facing < 0.0), "wall reverses patrol")
	_check(_stalker.position.x <= 34.0 and _stalker.health.current_hp == 55, "movement stays on near side of wall")

	await _setup(185.0)
	_check(await _until(func() -> bool: return _stalker.sprite.animation == &"run"), "detection starts a running approach")
	_check(await _until(func() -> bool: return _stalker.position.x > 38.0), "approach advances")
	_player.position.x = 255.0
	await _ticks(4)
	_check(_stalker.state == State.APPROACH, "target retained beyond detection radius")
	_player.position.x = 330.0
	_check(await _until(func() -> bool: return _stalker.state == State.RETURN_TO_TERRITORY), "target beyond territory is abandoned")
	_check(await _until(func() -> bool: return _stalker.state == State.IDLE), "return completes")
	_check(absf(_stalker.position.x) <= 1.0 and _player.health.current_hp == 100, "arrives back near origin without contact damage")

	await _setup()
	_stalker.territory_radius = 120.0
	_stalker.hurtbox.take_damage(DamageHit.new(10, Vector2.ZERO, Vector2.RIGHT, Vector2(900, 0)))
	_check(await _until(func() -> bool: return _stalker.state == State.RETURN_TO_TERRITORY),
		"knockback across the leash triggers a return after hurt")
	_check(await _until(func() -> bool: return _stalker.state == State.IDLE, 240), "return after knockback completes")
	_check(_stalker.health.current_hp == 45, "returning to the origin does not heal")

	await _setup(88.0)
	_check(await _until(func() -> bool: return _stalker.state == State.ATTACK_TELEGRAPH), "starts preparation with clear path")
	_static_box(Vector2(60, -45), Vector2(10, 90))
	_check(await _until(func() -> bool: return _stalker.state == State.ATTACK_RECOVERY), "blocked pounce enters recovery")
	_check(_stalker.position.x <= 23.0 and _player.health.current_hp == 100, "pounce cannot cross or deal damage through solid wall")

	await _setup(89.0, 74.0)
	_static_box(Vector2(365, 25), Vector2(530, 50))
	_check(await _until(func() -> bool: return _stalker.state == State.ATTACK_RECOVERY), "pounce toward a gap completes")
	_check(_stalker.position.x < 36.0 and _stalker.is_on_floor(), "lunge stops before the gap with floor support")

	await _setup(85.0)
	_check(await _until(func() -> bool: return _stalker.state == State.ATTACK_TELEGRAPH), "telegraph gives time to evade")
	_player.position.x = 210.0
	_check(await _until(func() -> bool: return _stalker.state == State.ATTACK_RECOVERY), "evaded lunge still recovers")
	_check(_player.health.current_hp == 100, "player outside the strike shape takes no damage")
	print("PASS checks completed for walls, ledges and territory")


func _test_root_pounce(direction: float) -> void:
	await _setup(direction * 150.0)
	_player.health.damage_invulnerability = 0.0
	_player.knockback_speed = 0.0
	var damage_frames: Array[int] = []
	_player.health.damage_received.connect(func(hit: DamageHit, _amount: int) -> void:
		if hit.attacker == _stalker and _stalker.state == State.ATTACK and _stalker.attack_active:
			damage_frames.append(_stalker.sprite.frame)
		else:
			damage_frames.append(-1)
	)
	_check(await _until(func() -> bool: return _stalker.state == State.ATTACK_TELEGRAPH), "pounce telegraph starts")
	var attack_origin := _stalker.position.x
	_check(_stalker.facing == direction and _stalker.sprite.flip_h == (direction < 0.0)
		and signf(_stalker.attack_hitbox.position.x) == direction, "pounce strike mirrors with the current facing")
	if direction < 0.0:
		Input.action_press(&"crouch")
	await _ticks(20)
	_check(_stalker.state == State.ATTACK_TELEGRAPH and not _stalker.attack_active
		and is_equal_approx(_stalker.position.x, attack_origin) and damage_frames.is_empty(), "stationary damage-free telegraph")
	_check(await _until(func() -> bool: return _stalker.state == State.ATTACK_RECOVERY), "pounce enters mandatory recovery")
	_check(absf(_stalker.position.x - attack_origin) > 15.0 and _stalker.is_on_floor(), "pounce advances along the floor")
	_check(damage_frames.size() == 1 and damage_frames[0] in [2, 3] and _player.health.current_hp == 82,
		"exactly one damage event in the active frames with player invulnerability disabled")
	await _ticks(22)
	_check(_stalker.state == State.ATTACK_RECOVERY and not _stalker.attack_active and _stalker.attack_shape.disabled,
		"recovery is stable and harmless")
	_check(await _until(func() -> bool: return _stalker.cooldown_remaining > 0.0), "starts cooldown after recovery")
	await _ticks(30)
	_check(_stalker.state != State.ATTACK_TELEGRAPH and damage_frames.size() == 1, "cooldown prevents immediate repetition")
	_check(await _until(func() -> bool: return damage_frames.size() == 2), "next attack can damage the same player once")
	Input.action_release(&"crouch")
	print("PASS checks completed for pounce direction ", direction)


func _test_height_and_reactions() -> void:
	await _setup(-300.0)
	_stalker.set_physics_process(false)
	_player.position.x = -68.0
	_check(await _until(func() -> bool: return _player.current_state == "idle" and _player.is_on_floor()), "standing player settles")
	_press(&"attack")
	_check(await _until(func() -> bool: return _player.attack_hitbox_active), "real standing punch reaches its active window")
	await _ticks(35)
	_check(_stalker.health.current_hp == 55 and _player.stamina.current_stamina < 100.0, "standing punch spends stamina and misses low body")
	Input.action_press(&"crouch")
	_check(await _until(func() -> bool: return _player.current_state == "crouch_idle"), "player reaches crouched posture")
	_press(&"attack")
	_check(await _until(func() -> bool: return _stalker.health.current_hp == 45), "real crouch punch hits the low body")
	await _ticks(30)
	_check(_player.current_state == "crouch_idle" and _stalker.health.current_hp == 45, "crouch punch returns to idle after one hit")
	Input.action_release(&"crouch")

	await _setup(-170.0)
	_check(await _until(func() -> bool: return _stalker.sprite.animation == &"run"), "moving target reaches running approach")
	_player.position.x = _stalker.position.x - 67.0
	_check(_low_strike(10), "low shape intersects during approach")
	_check(_stalker.state == State.HURT and _stalker.health.current_hp == 45, "valid low strike reduces HP and staggers")
	var hit_x := _stalker.position.x
	await _ticks(8)
	_check(_stalker.position.x > hit_x and _stalker.velocity.x > 0.0, "knockback moves the physical body away from attacker")
	_check(not _low_strike(10), "damage during receiver invulnerability is rejected")
	_check(await _until(func() -> bool: return _stalker.state == State.ATTACK_TELEGRAPH), "AI resumes after hurt")
	_player.position.x = _stalker.position.x - 67.0
	_check(_low_strike(10), "low shape intersects during telegraph")
	_check(_stalker.state == State.HURT and not _stalker.attack_active, "telegraph canceled by stagger")

	await _setup(-88.0)
	_stalker.damage_invulnerability = 0.0
	_stalker.health.damage_invulnerability = 0.0
	_check(await _until(func() -> bool: return _stalker.attack_active), "active attack available for interruption test")
	_player.position.x = _stalker.position.x - 67.0
	_check(_low_strike(10), "light low strike lands during the lunge")
	_check(_stalker.state == State.ATTACK, "active lunge resists light stagger while taking damage")
	_check(_low_strike(15), "strong low strike lands during the lunge")
	_check(_stalker.state == State.HURT and not _stalker.attack_active, "strong hit cancels the active window")
	_check(await _until(func() -> bool: return _stalker.state == State.ATTACK_RECOVERY), "interrupted lunge still incurs recovery")
	_player.position.x = _stalker.position.x - 67.0
	_check(_low_strike(10), "recovery is open to a low counterattack")
	_check(_stalker.state == State.HURT and _stalker.health.current_hp == 20, "recovery is interruptible")
	_check(await _until(func() -> bool: return _stalker.state == State.ATTACK_RECOVERY), "recovery resumes after the counterattack")
	_check(await _until(func() -> bool: return _stalker.attack_active), "stalker can attack again after hurt and recovery")
	var death_frames: Array[int] = []
	_stalker.sprite.frame_changed.connect(func() -> void:
		if _stalker.sprite.animation == &"death":
			death_frames.append(_stalker.sprite.frame)
	)
	_player.position.x = _stalker.position.x - 67.0
	_check(_low_strike(50), "lethal low strike applies during the active window")
	_check(_stalker.state == State.DEAD and not _stalker.attack_active and _stalker.health.current_hp == 0,
		"death cancels AI and hitbox immediately")
	_check(not _low_strike(50), "dead hurtbox rejects further damage")
	var player_hp := _player.health.current_hp
	_check(await _until(func() -> bool: return not _stalker.sprite.is_playing()), "death animation completes")
	_check(_stalker.sprite.frame == 7 and death_frames == range(8)
		and _stalker.collision_layer == 0 and _stalker.attack_shape.disabled, "corpse has terminal pose and no blocking layer")
	_check(_stalker.state == State.DEAD and _player.health.current_hp == player_hp, "dead stalker never attacks again")
	_check(await _until(func() -> bool: return not is_instance_valid(_stalker), 220), "corpse is removed after terminal pose")
	print("PASS checks completed for low contact, stagger, knockback and death")


func _test_existing_level() -> void:
	await _ticks(1)
	_stage.queue_free()
	await _ticks(2)
	_stage = TEST_LEVEL.instantiate()
	root.add_child(_stage)
	_player = _stage.get_node("Player")
	_check(_stage.get_node("HUD").health == _player.health and _stage.get_node("HUD").stamina == _player.stamina,
		"HUD references the existing player health and stamina")
	var dummy := _stage.get_node("TrainingDummy03")
	_check(_stage.has_node("BarkStalker") and _stage.has_node("TrainingDummy01") and _stage.has_node("TrainingDummy04"),
		"test scene includes the new encounter and three dummies")
	_check(_stage.has_node("Platform1") and _stage.has_node("SpikeTrap"), "test platforms and hazard remain present")
	# TestLevel também é editável. Faça o ensaio de corrida do lado livre.
	var trap := _stage.get_node("SpikeTrap") as Node2D
	var movement := &"move_left" if trap.position.x > _player.position.x else &"move_right"
	var start_x := _player.position.x
	await _ticks(4)
	Input.action_press(movement)
	await _ticks(9)
	_check(absf(_player.position.x - start_x) > 16.0 and _player.current_state == "walk", "existing walk works")
	Input.action_press(&"run")
	_check(await _until(func() -> bool: return _player.current_state == "run"), "existing run works")
	_check(await _until(func() -> bool: return _player.stamina.current_stamina < 100.0), "running consumes stamina")
	Input.action_release(&"run")
	Input.action_release(movement)
	_player.position.x = -20.0
	await _ticks(5)
	Input.action_press(&"jump")
	await _ticks(1)
	Input.action_release(&"jump")
	_check(await _until(func() -> bool: return _player.position.y < -60.0), "existing jump works")
	_check(await _until(func() -> bool: return _player.is_on_floor()), "existing landing works")
	_player.position.x = 1004.0
	_player.sprite.flip_h = false
	var tree := _stage.get_node("TreeEnemy")
	tree.set_physics_process(false)
	await _ticks(30)
	_press(&"attack")
	_check(await _until(func() -> bool: return _player.current_state == "attack_1" and _player.sprite.frame == 4),
		"existing combo window opens")
	_press(&"attack")
	_check(await _until(func() -> bool: return dummy.health.current_hp == 75), "existing combo damages a dummy for 10 and 15 HP")
	_player.position.x = trap.position.x
	_check(await _until(func() -> bool: return _player.health.current_hp <= 75), "spike hazard still damages the player")
	_check(await _until(func() -> bool: return _player.health.is_dead(), 320), "spike hazard still kills")
	_check(await _until(func() -> bool: return _player.health.current_hp == 100, 340), "player respawns with restored HP")
	_check(_player.stamina.current_stamina == 100.0, "respawn restores stamina")
	_player.position.x = 651.0
	tree.set_physics_process(true)
	_check(await _until(func() -> bool: return _player.health.current_hp < 100, 320), "Ancestral Guardian still detects and damages the player")
	print("PASS checks completed for the existing test level")


func _setup(player_x := INF, right_edge := 400.0) -> void:
	if is_instance_valid(_stage):
		_stage.queue_free()
		await _ticks(2)
	_stage = Node2D.new()
	root.add_child(_stage)
	_static_box(Vector2((right_edge - 400.0) / 2.0, 25), Vector2(right_edge + 400.0, 50))
	_stalker = STALKER_SCENE.instantiate()
	_stage.add_child(_stalker)
	if is_finite(player_x):
		_player = PLAYER_SCENE.instantiate()
		_player.position.x = player_x
		_stage.add_child(_player)
	await _ticks(4)


func _static_box(center: Vector2, size: Vector2) -> void:
	var body := StaticBody2D.new()
	var collider := CollisionShape2D.new()
	var rectangle := RectangleShape2D.new()
	rectangle.size = size
	collider.shape = rectangle
	body.position = center
	body.add_child(collider)
	_stage.add_child(body)


func _low_strike(amount: int) -> bool:
	# The sample moves the player's real punch shape to crouched height.
	# Physics callbacks ensure the query sees the current hurtbox geometry.
	var query := PhysicsShapeQueryParameters2D.new()
	query.shape = _player.attack_shape.shape
	query.transform = Transform2D(0.0, _player.position + Vector2(49.0 * signf(_stalker.position.x - _player.position.x), -49.0))
	query.collision_mask = _player.attack_hitbox.collision_mask
	query.collide_with_bodies = false
	query.collide_with_areas = true
	for result: Dictionary in _stage.get_world_2d().direct_space_state.intersect_shape(query):
		if result.collider == _stalker.hurtbox:
			var direction := Vector2(signf(_stalker.position.x - _player.position.x), 0.0)
			return _stalker.hurtbox.take_damage(DamageHit.new(amount, _player.position, direction, Vector2.INF, _player))
	return false


func _press(action: StringName) -> void:
	var event := InputEventAction.new()
	event.action = action
	event.pressed = true
	Input.parse_input_event(event)
	event = InputEventAction.new()
	event.action = action
	event.pressed = false
	Input.parse_input_event(event)


func _ticks(count: int) -> void:
	for i in count:
		await physics_frame


func _until(condition: Callable, timeout := 180) -> bool:
	for i in timeout:
		if condition.call():
			return true
		await physics_frame
	return false


func _check(passed: bool, description: String) -> void:
	if not passed:
		_failures += 1
		printerr("FAIL: ", description)
