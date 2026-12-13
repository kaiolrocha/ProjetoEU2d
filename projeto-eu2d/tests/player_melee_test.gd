extends SceneTree
## godot --headless --path projeto-eu2d --fixed-fps 60 --script res://tests/player_melee_test.gd

const Player = preload("res://player/player.gd")
const Stalker = preload("res://enemies/bark_stalker.gd")
const Guardian = preload("res://enemies/tree_enemy.gd")
const PLAYER := preload("res://player/Player.tscn")
const STALKER := preload("res://enemies/bark_stalker.tscn")
const GUARDIAN := preload("res://enemies/tree_enemy.tscn")
const DUMMY := preload("res://tests/training_dummy.tscn")
const HUD := preload("res://ui/hud.tscn")

var _failures := 0
var _stage: Node2D
var _player: Player
var _floor: StaticBody2D
var _impact_log: Array[int] = []

func _initialize() -> void:
	_run.call_deferred()

func _run() -> void:
	await _test_inputs_dummy_and_hud()
	await _test_low_contact()
	await _test_live_stalker()
	await _test_guardian_and_wall()
	await _test_posture_and_cancellation()
	print("Player melee test failures: ", _failures)
	quit(1 if _failures else 0)

func _test_inputs_dummy_and_hud() -> void:
	await _setup()
	var frames := _player.sprite.sprite_frames
	for attack in [&"crouch_attack_1", &"crouch_kick_1", &"kick_1"]:
		var count := 6 if attack == &"crouch_attack_1" else 8
		_check(frames.get_frame_count(attack) == count and frames.get_animation_speed(attack) == 16.0
			and not frames.get_animation_loop(attack), "%s imports at 16 FPS without looping" % attack)
		for frame in count:
			var texture := frames.get_frame_texture(attack, frame)
			_check(texture != null and texture.get_size() == Vector2(512, 512), "%s frame %s imported" % [attack, frame + 1])
	var dummy := DUMMY.instantiate()
	dummy.log_damage = false
	dummy.position.x = 92.0
	_stage.add_child(dummy)
	dummy.health.damage_invulnerability = 0.0
	var second_hurtbox := CombatHurtbox.new()
	second_hurtbox.health = dummy.health
	second_hurtbox.collision_layer = dummy.hurtbox.collision_layer
	second_hurtbox.collision_mask = 0
	second_hurtbox.monitoring = false
	second_hurtbox.add_child(dummy.hurtbox_shape.duplicate())
	dummy.add_child(second_hurtbox)
	var hud := HUD.instantiate()
	hud.health = _player.health
	hud.stamina = _player.stamina
	_stage.add_child(hud)

	_key(KEY_C)
	_key(KEY_X)
	_check(await _until(func() -> bool: return _player.current_state == "attack_1"), "physical X wins over C before the same physics step")
	await _until(func() -> bool: return _player.sprite.frame == 4)
	_key(KEY_C, true, true)
	_key(KEY_X, true, true)
	await _until(func() -> bool: return _player.current_state == "idle")
	await _ticks(10)
	_check(_player.stamina.current_stamina == 90.0 and _player.current_state == "idle", "holding X/C and key echo do not repeat or combo")
	_key(KEY_X, false)
	_key(KEY_C, false)

	_tap(KEY_X)
	_check(await _until(func() -> bool: return _player.current_state == "attack_1" and _player.sprite.frame == 4), "X starts the existing jab")
	_tap(KEY_X)
	_check(await _until(func() -> bool: return _player.current_state == "attack_2"), "second X in the existing window starts the cross")
	await _until(func() -> bool: return _player.current_state == "idle")
	_check(_player.stamina.current_stamina == 65.0, "standing punches cost 10 and 15")

	dummy.position.x = 70.0
	await _ticks(4)
	_impact_log.clear()
	var hp_before: int = dummy.health.current_hp
	_key(KEY_C)
	_check(await _until(func() -> bool: return _player.current_state == "kick_1"), "physical C starts a standing kick")
	_check(dummy.health.current_hp == hp_before and _player.stamina.current_stamina == 50.0, "preparation spends once without damage")
	_check(await _until(func() -> bool: return dummy.health.current_hp == hp_before - 15), "standing kick hits the dummy torso")
	_key(KEY_C, true, true)
	_tap(KEY_X)
	await _until(func() -> bool: return _player.current_state == "idle")
	await _ticks(15)
	_check(dummy.health.current_hp == hp_before - 15 and _impact_log == [4],
		"only frame 005 hits despite two hurtboxes and no invulnerability")
	_check(_player.current_state == "idle" and _player.attack_shape.disabled, "holding C and pressing X during the kick leave no queued attack")
	var stamina_fill := hud.get_node("%StaminaFill") as TextureProgressBar
	_check(absf(stamina_fill.value - 0.5 * stamina_fill.max_value) <= 1.0, "existing HUD follows the stamina spent by the kick")
	_key(KEY_C, false)
	_check(await _until(func() -> bool: return _player.stamina.current_stamina > 50.0), "stamina regenerates after the existing delay")
	_player.take_damage(DamageHit.new(25, Vector2.ZERO, Vector2.RIGHT, Vector2.ZERO))
	await _ticks(18)
	var health_fill := hud.get_node("%HealthFill") as TextureProgressBar
	_check(absf(health_fill.value - 0.75 * health_fill.max_value) <= 0.5, "existing HUD follows damage to the player")
	await _until(func() -> bool: return _player.current_state == "idle")
	Input.action_press(&"crouch")
	await _until(func() -> bool: return _player.current_state == "crouch_idle")
	hp_before = dummy.health.current_hp
	_tap(KEY_X)
	await _ticks(28)
	_tap(KEY_C)
	await _ticks(33)
	_check(dummy.health.current_hp == hp_before, "both low strikes miss the dummy's high torso on level ground")
	dummy.position = Vector2(66, 52)
	await _ticks(3)
	_tap(KEY_X)
	_check(await _until(func() -> bool: return dummy.health.current_hp == hp_before - 10), "low punch hits a dummy torso brought into its height range")
	await _until(func() -> bool: return _player.current_state == "crouch_idle")
	_tap(KEY_C)
	_check(await _until(func() -> bool: return dummy.health.current_hp == hp_before - 22), "low kick hits the lowered torso and the dummy reacts")
	Input.action_release(&"crouch")

func _test_low_contact() -> void:
	for direction in [1.0, -1.0]:
		await _setup()
		var stalker: Stalker = STALKER.instantiate()
		stalker.position.x = direction * 68.0
		_stage.add_child(stalker)
		stalker.set_physics_process(false)
		stalker._face(direction)
		_player.sprite.flip_h = direction < 0.0
		Input.action_press(&"crouch")
		await _until(func() -> bool: return _player.current_state == "crouch_idle")
		_tap(KEY_X)
		_check(await _until(func() -> bool: return stalker.health.current_hp == 45), "real low punch hits the Corteceiro at 68 u")
		_check(_player.attack_hitbox.position == Vector2(direction * 47.0, -62.0)
			and _impact_log == [3] and absf(stalker.velocity.x) > 0.0, "low punch mirrors and reacts to contact on frame 004")
		await _until(func() -> bool: return _player.current_state == "crouch_idle")

		stalker.position.x = direction * 96.0
		await _ticks(15)
		_tap(KEY_X)
		await _ticks(28)
		_check(stalker.health.current_hp == 45, "low punch misses the Corteceiro at 96 u")
		_impact_log.clear()
		_tap(KEY_C)
		_check(await _until(func() -> bool: return stalker.health.current_hp == 33), "low kick hits the Corteceiro beyond punch reach")
		_check(_player.attack_hitbox.position == Vector2(direction * 62.0, -35.0)
			and _impact_log == [4] and _player.stamina.current_stamina == 68.0, "low kick mirrors, hits on frame 005 and charges 12")
		await _until(func() -> bool: return _player.current_state == "crouch_idle")
		Input.action_release(&"crouch")
		await _until(func() -> bool: return _player.current_state == "idle")
		_tap(KEY_C)
		await _ticks(33)
		_check(stalker.health.current_hp == 33, "standing kick still misses at the low kick's longer distance")
		stalker.position.x = direction * 68.0
		_impact_log.clear()
		_tap(KEY_C)
		_check(await _until(func() -> bool: return stalker.health.current_hp == 18),
			"rising standing kick hits the nearby Corteceiro for 15 HP")
		_check(_player.attack_hitbox.position == Vector2(direction * 54.0, -62.0)
			and _impact_log == [3], "standing kick mirrors the short contact on frame 004")
		_check(await _until(func() -> bool: return _player.sprite.animation == &"kick_1" and _player.sprite.frame == 4),
			"standing kick reaches full extension")
		_check(_player.attack_hitbox.position == Vector2(direction * 69.0, -101.0)
			and _player.attack_shape.shape.size == Vector2(28, 26), "frame 005 restores the original standing kick rectangle")
		await _until(func() -> bool: return _player.current_state == "idle")
		_check(stalker.health.current_hp == 18 and _impact_log == [3], "full extension and recovery add no damage to the low target")

func _test_live_stalker() -> void:
	await _setup()
	var stalker: Stalker = STALKER.instantiate()
	stalker.position.x = 70.0
	stalker.detection_range = 30.0
	stalker.walk_speed = 16.0
	stalker.idle_duration = 0.0
	_stage.add_child(stalker)
	Input.action_press(&"crouch")
	await _until(func() -> bool: return _player.current_state == "crouch_idle")
	_check(stalker.state == Stalker.State.PATROL, "Corteceiro patrols with no acquired target")
	_tap(KEY_C)
	_check(await _until(func() -> bool: return stalker.state == Stalker.State.HURT and stalker.health.current_hp == 43), "real low kick staggers the patrolling Corteceiro")

	await _setup()
	stalker = STALKER.instantiate()
	stalker.position.x = 110.0
	stalker.attack_range = 53.0
	stalker.run_speed = 40.0
	_stage.add_child(stalker)
	Input.action_press(&"crouch")
	await _until(func() -> bool: return _player.current_state == "crouch_idle")
	_check(stalker.state == Stalker.State.APPROACH, "Corteceiro pursues a crouched target")
	_tap(KEY_C)
	_check(await _until(func() -> bool: return stalker.state == Stalker.State.HURT and stalker.health.current_hp == 43), "low kick intercepts the pursuit")

	await _setup()
	stalker = STALKER.instantiate()
	stalker.position.x = 85.0
	stalker.attack_distance = 0.0
	stalker.attack_playback_rate = 0.25
	stalker.recovery_duration = 1.0
	_stage.add_child(stalker)
	Input.action_press(&"crouch")
	await _until(func() -> bool: return _player.current_state == "crouch_idle")
	_check(stalker.state == Stalker.State.ATTACK_TELEGRAPH, "Corteceiro prepares a lunge against the crouched player")
	_tap(KEY_C)
	_check(await _until(func() -> bool: return stalker.state == Stalker.State.HURT and stalker.health.current_hp == 43), "low kick interrupts the telegraph")
	_check(await _until(func() -> bool: return stalker.attack_active), "Corteceiro resumes and opens its active lunge")
	# Keep the two hit envelopes near enough for the player's kick but outside the paw's shorter envelope.
	stalker.position.x = 86.0
	_tap(KEY_C)
	_check(await _until(func() -> bool: return stalker.health.current_hp == 31), "low kick damages the active lunge")
	_check(stalker.state == Stalker.State.ATTACK and stalker.attack_active, "active lunge resists stagger from 12 HP")
	_check(await _until(func() -> bool: return stalker.state == Stalker.State.ATTACK_RECOVERY), "lunge completes its normal recovery transition")
	_tap(KEY_C)
	_check(await _until(func() -> bool: return stalker.state == Stalker.State.HURT and stalker.health.current_hp == 19), "low kick punishes recovery")

	await _setup()
	stalker = STALKER.instantiate()
	stalker.max_health = 12
	stalker.position.x = 70.0
	_stage.add_child(stalker)
	Input.action_press(&"crouch")
	await _until(func() -> bool: return _player.current_state == "crouch_idle")
	_tap(KEY_C)
	_check(await _until(func() -> bool: return stalker.state == Stalker.State.DEAD), "low kick can kill the Corteceiro")
	_check(stalker.health.current_hp == 0 and not stalker.attack_active, "lethal strike clears the Corteceiro's attack")

	await _setup()
	stalker = STALKER.instantiate()
	stalker.position.x = 82.0
	_stage.add_child(stalker)
	Input.action_press(&"crouch")
	await _until(func() -> bool: return stalker.state == Stalker.State.ATTACK)
	_tap(KEY_C)
	_check(await _until(func() -> bool: return _player.health.current_hp < 100), "Corteceiro can hit during low-kick preparation")
	_check(_player.current_state == "hurt" and not _player.attack_hitbox_active, "lunge cancels the player's low attack before impact")
	Input.action_release(&"crouch")

func _test_guardian_and_wall() -> void:
	await _setup()
	var guardian: Guardian = GUARDIAN.instantiate()
	guardian.position.x = 83.0
	_stage.add_child(guardian)
	guardian.set_physics_process(false)
	await _ticks(3)
	var wall := _box(Vector2(42, -100), Vector2(8, 104))
	_tap(KEY_C)
	await _ticks(35)
	_check(guardian.health.current_hp == 100, "scenario wall blocks a kick that overlaps the Guardian")
	wall.queue_free()
	await _ticks(2)
	guardian.health.damage_invulnerability = 2.0
	_tap(KEY_C)
	_check(await _until(func() -> bool: return guardian.health.current_hp == 85), "standing kick reaches the Guardian without the wall")
	_check(guardian.state == Guardian.State.HURT and guardian.velocity.x > 0.0, "Guardian staggers with horizontal knockback")
	await _until(func() -> bool: return _player.current_state == "idle")
	_check(_impact_log == [3], "overlapping the Guardian on both active frames produces only one contact")
	_tap(KEY_C)
	await _ticks(35)
	_check(guardian.health.current_hp == 85 and guardian.health.is_invulnerable(), "Guardian invulnerability absorbs the next kick")
	guardian.health.damage_invulnerability = 0.0
	await _until(func() -> bool: return not guardian.health.is_invulnerable())
	guardian.position.x = 72.0
	guardian.state = Guardian.State.CHASE
	guardian.stagger_resistance_remaining = 1.0
	Input.action_press(&"crouch")
	await _until(func() -> bool: return _player.current_state == "crouch_idle")
	_tap(KEY_X)
	_check(await _until(func() -> bool: return guardian.health.current_hp == 75), "crouched punch reaches the Guardian's lower hurtbox")
	_check(guardian.state == Guardian.State.CHASE, "Guardian's stagger resistance preserves its current state")
	await _until(func() -> bool: return _player.current_state == "crouch_idle")
	_tap(KEY_C)
	_check(await _until(func() -> bool: return guardian.health.current_hp == 63), "crouched kick reaches the Guardian's lower hurtbox")
	Input.action_release(&"crouch")
	guardian.set_physics_process(true)
	_check(await _until(func() -> bool: return _player.health.current_hp < 100), "Guardian recovers and can counterattack")

func _test_posture_and_cancellation() -> void:
	await _setup()
	Input.action_press(&"crouch")
	await _until(func() -> bool: return _player.current_state == "crouch_enter")
	_tap(KEY_C)
	await _until(func() -> bool: return _player.current_state == "crouch_idle")
	_check(_player.stamina.current_stamina == 100.0, "crouch entry discards attacks without a charge")
	var ceiling := _box(Vector2(0, -132), Vector2(180, 26))
	_tap(KEY_C)
	_check(await _until(func() -> bool: return _player.current_state == "crouch_kick_1"), "low attacks work under a ceiling")
	Input.action_release(&"crouch")
	Input.action_press(&"move_left")
	await _ticks(4)
	_check(_player.body_collision.shape.height == 106.0 and _player.hurtbox_collision.shape.height == 106.0
		and is_zero_approx(_player.velocity.x) and not _player.sprite.flip_h, "release and opposite direction preserve low shapes and locked facing")
	_check(await _until(func() -> bool: return _player.current_state == "crouch_walk"), "blocked exit returns to low walking with direction held")
	Input.action_release(&"move_left")
	ceiling.queue_free()
	_check(await _until(func() -> bool: return _player.current_state == "crouch_exit"), "clearance releases the low posture through the exit animation")
	await _until(func() -> bool: return _player.current_state == "idle")

	_player.stamina.try_consume(_player.stamina.current_stamina - 9.0)
	_tap(KEY_C)
	_tap(KEY_X)
	await _ticks(4)
	_check(_player.current_state == "idle" and _player.stamina.current_stamina == 9.0, "insufficient stamina rejects the selected attack without charging")
	_player.stamina.restore_full()
	Input.action_press(&"jump")
	await _ticks(2)
	Input.action_release(&"jump")
	_check(await _until(func() -> bool: return not _player.is_on_floor()), "jump leaves the ground")
	_tap(KEY_X)
	_tap(KEY_C)
	await _ticks(7)
	_check(_player.active_attack == null and _player.stamina.current_stamina == 90.0, "jump rejects both attacks")
	await _until(func() -> bool: return _player.current_state == "idle")
	_player.stamina.restore_full()
	_tap(KEY_X)
	_check(await _until(func() -> bool: return _player.attack_hitbox_active), "punch opens before the interruption test")
	_tap(KEY_X)
	_player.take_damage(DamageHit.new(10, Vector2.ZERO, Vector2.RIGHT, Vector2.ZERO))
	_check(_player.current_state == "hurt" and not _player.attack_hitbox_active and not _player.combo_buffered, "hurt clears an active strike and stored combo")
	await _ticks(30)
	_check(_player.active_attack == null and _player.attack_shape.disabled
		and _player.stamina.current_stamina == 90.0, "interrupted punch is charged once and leaves no hitbox")

	await _setup()
	_tap(KEY_C)
	_check(await _until(func() -> bool: return _player.attack_hitbox_active), "kick opens before the death test")
	_player.take_damage(DamageHit.new(100, Vector2.ZERO, Vector2.RIGHT, Vector2.ZERO))
	await _ticks(3)
	_check(_player.health.is_dead() and _player.active_attack == null and _player.attack_shape.disabled, "death clears the active kick")

	await _setup()
	_tap(KEY_C)
	_check(await _until(func() -> bool: return _player.attack_hitbox_active), "kick opens before the ledge test")
	_floor.queue_free()
	await _ticks(3)
	_check(_player.current_state == "jump_fall" and not _player.attack_hitbox_active and _player.attack_shape.disabled,
		"loss of floor support cancels the terrestrial hitbox")

	await _setup()
	var dummy := DUMMY.instantiate()
	dummy.log_damage = false
	dummy.position.x = -75.0
	_stage.add_child(dummy)
	Input.action_press(&"move_left")
	await _ticks(1)
	_tap(KEY_C)
	_check(await _until(func() -> bool: return dummy.health.current_hp == 85), "standing kick hits to the left")
	_check(_player.attack_hitbox.position.x == -69.0, "standing kick geometry mirrors")
	_check(await _until(func() -> bool: return _player.current_state == "walk"), "kick returns to walking with direction held")
	dummy.queue_free()
	await _ticks(2)
	_tap(KEY_C)
	await _until(func() -> bool: return _player.current_state == "kick_1")
	Input.action_press(&"run")
	_check(await _until(func() -> bool: return _player.current_state == "run_start"), "kick returns to run startup when requested")
	Input.action_release(&"run")
	Input.action_release(&"move_left")

func _setup() -> void:
	if is_instance_valid(_stage):
		_stage.queue_free()
		await _ticks(2)
	Input.action_release(&"crouch")
	_stage = Node2D.new()
	root.add_child(_stage)
	_floor = _box(Vector2(0, 25), Vector2(1000, 50))
	_player = PLAYER.instantiate()
	_player.attack_hit.connect(func(_target: Node, _damage: int, _attack: StringName) -> void:
		_impact_log.append(_player.sprite.frame)
	)
	_stage.add_child(_player)
	_impact_log.clear()
	await _until(func() -> bool: return _player.current_state == "idle" and _player.is_on_floor())

func _box(center: Vector2, size: Vector2) -> StaticBody2D:
	var body := StaticBody2D.new()
	var collider := CollisionShape2D.new()
	var rectangle := RectangleShape2D.new()
	rectangle.size = size
	collider.shape = rectangle
	body.position = center
	body.add_child(collider)
	_stage.add_child(body)
	return body

func _tap(key: Key) -> void:
	_key(key)
	_key(key, false)

func _key(key: Key, pressed := true, echo := false) -> void:
	var event := InputEventKey.new()
	event.physical_keycode = key
	event.pressed = pressed
	event.echo = echo
	Input.parse_input_event(event)

func _ticks(count: int) -> void:
	for i in count:
		await physics_frame

func _until(condition: Callable, timeout := 150) -> bool:
	for i in timeout:
		if condition.call():
			return true
		await physics_frame
	return false

func _check(passed: bool, description: String) -> void:
	if not passed:
		_failures += 1
		printerr("FAIL: ", description)
