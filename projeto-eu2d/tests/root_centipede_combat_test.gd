extends SceneTree
## godot --headless --path projeto-eu2d --fixed-fps 60 --script res://tests/root_centipede_combat_test.gd

const Centipede := preload("res://enemies/root_centipede.gd")
const Player := preload("res://player/player.gd")
const State = Centipede.State
const ENEMY := preload("res://enemies/root_centipede.tscn")
const HERO := preload("res://player/Player.tscn")

var _stage: Node2D
var _enemy: Centipede
var _player: Player
var _checks := 0
var _failures := 0
var _impact_frames: Array[int] = []


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	await _test_cycle(1.0)
	await _test_cycle(-1.0)
	Engine.physics_ticks_per_second = 8
	await _test_cycle(1.0)
	Engine.physics_ticks_per_second = 60
	await _test_dodge()
	await _test_turn(1.0)
	await _test_turn(-1.0)
	await _test_hurt()
	await _test_lethal_priority()
	await _test_environment()
	await _test_player_attacks()
	await _test_elyndor()
	print("Root Centipede combat: %d checks, %d failures" % [_checks, _failures])
	quit(1 if _failures else 0)


func _test_cycle(direction: float) -> void:
	await _setup(181.0 * direction, direction < 0.0)
	_player.health.damage_invulnerability = 0.0
	_enemy.applied_knockback = 0.0
	_check(await _until(func() -> bool: return _enemy.state == State.ATTACK_TELEGRAPH), "enters telegraph")
	var start_x := _enemy.position.x
	_check(await _until(func() -> bool: return _enemy.state == State.ATTACK_BITE), "telegraph completes into bite")
	_check(_player.health.current_hp == 100 and _enemy.facing == direction, "telegraph does no damage and locks direction")
	_check(await _until(func() -> bool: return _enemy.state == State.ATTACK_RECOVERY), "bite completes into recovery")
	_check(_impact_frames.size() == 1 and _player.health.current_hp == 82
		and _impact_frames[0] in [5, 6, 7], "one hit per bite in an active pose, including coarse physics ticks")
	_check(not _enemy.attack_active and _enemy.attack_shape.disabled, "recovery removes attack shape")
	_check((_enemy.position.x - start_x) * direction > 10.0
		and absf(_enemy.position.x - start_x) <= _enemy.bite_distance + 0.1, "lunge travel stays within its budget")
	_check(await _until(func() -> bool: return _enemy.state == State.IDLE), "recovery completes")
	_check(_enemy.cooldown_remaining > 0.0, "cooldown begins after recovery")
	_player.position.x = _enemy.position.x + 187.0 * direction
	await _ticks(3)
	_check(_enemy.state != State.ATTACK_TELEGRAPH, "cooldown prevents immediate reattack")


func _test_dodge() -> void:
	await _setup(181.0)
	await _until(func() -> bool: return _enemy.state == State.ATTACK_TELEGRAPH)
	_player.position.x = -185.0
	_check(await _until(func() -> bool: return _enemy.state == State.ATTACK_RECOVERY), "dodged attack completes")
	_check(_player.health.current_hp == 100 and _enemy.facing == 1.0, "dodge behind attack avoids all damage")
	await _setup(181.0)
	_enemy.bite_damage = 100
	_check(await _until(func() -> bool: return _player.health.is_dead()), "bite can trigger the real player's death")


func _test_turn(initial: float) -> void:
	await _setup(-185.0 * initial, initial < 0.0)
	_check(await _until(func() -> bool: return _enemy.state == State.TURN), "starts animating a turn")
	var x := _enemy.position.x
	_player.position.x = 185.0 * initial
	await _ticks(16)
	_check(_enemy.state == State.TURN and _enemy.sprite.frame > 0 and _enemy.facing == initial
		and _enemy.sprite.flip_h == (initial < 0.0) and is_equal_approx(_enemy.position.x, x),
		"same uninterrupted turn pose despite target crossing")
	_player.position.x = -185.0 * initial
	_check(await _until(func() -> bool: return _enemy.state == State.IDLE), "turn returns to idle")
	_check(_enemy.facing == -initial and _enemy.sprite.flip_h == (initial > 0.0)
		and signf(_enemy.ledge_check.position.x) == -initial, "turn commits logical and visual orientation once")


func _test_hurt() -> void:
	for interruption in [State.ATTACK_TELEGRAPH, State.ATTACK_BITE, State.ATTACK_RECOVERY, State.TURN]:
		await _setup(-195.0 if interruption == State.TURN else 198.0)
		_check(await _until(func() -> bool: return _enemy.state == interruption), "reaches state for nonlethal interruption")
		if interruption == State.TURN:
			await _until(func() -> bool: return _enemy.sprite.frame >= 4)
		if interruption == State.ATTACK_BITE:
			await _until(func() -> bool: return _enemy.attack_active)
		var hp := _player.health.current_hp
		var old_facing := _enemy.facing
		_check(_enemy.hurtbox.take_damage(DamageHit.new(9, Vector2(180, 0), Vector2.LEFT)),
			"hurtbox receives nonlethal damage")
		_check(_enemy.state == State.HURT and not _enemy.attack_active and _enemy.velocity.x < 0.0
			and _enemy.health.current_hp == 51, "hurt interrupts and applies world-space knockback")
		var x := _enemy.position.x
		_check(not _enemy.hurtbox.take_damage(DamageHit.new(9)), "immediate repeat respects invulnerability")
		await _ticks(7)
		_check(_enemy.position.x < x and _player.health.current_hp == hp and _enemy.attack_shape.disabled,
			"hurt moves the body and leaves the offense disabled")
		if interruption == State.TURN:
			_check(_enemy.facing == -old_facing and _enemy.sprite.flip_h == (_enemy.facing < 0.0),
				"late interrupted turn uses the direction already shown")
		_player.position.x = 700.0
		_check(await _until(func() -> bool: return _enemy.state == State.IDLE), "hurt returns to a valid state after any owed recovery")


func _test_lethal_priority() -> void:
	await _setup(900.0)
	_player.queue_free()
	_enemy.set_physics_process(false)
	var actors: Array[Centipede] = []
	for living_state in range(State.DEATH):
		var enemy := ENEMY.instantiate() as Centipede
		enemy.position.x = (living_state - 5) * 420.0
		enemy.patrol_range = 0.0
		_stage.add_child(enemy)
		actors.append(enemy)
	await _ticks(3)
	for index in actors.size():
		var enemy := actors[index]
		enemy._set_state(index)
		_check(enemy.hurtbox.take_damage(DamageHit.new(100)) and enemy.state == State.DEATH
			and not enemy.attack_active, "lethal hit wins over state " + str(index))
		_check(not enemy.hurtbox.take_damage(DamageHit.new(100)), "death rejects subsequent damage")
	await _ticks(175)
	for enemy in actors:
		_check(enemy.state == State.DEATH_IDLE and enemy.sprite.frame == 3 and not enemy.sprite.is_playing()
			and not enemy.is_physics_processing() and enemy.attack_shape.disabled
			and not enemy.hurtbox.monitorable and not enemy.detection_area.monitoring
			and enemy.get_node("CollisionShape2D").disabled and absf(enemy.position.y) < 0.2,
			"grounded corpse retains the last frame with collision and AI off")


func _test_environment() -> void:
	await _setup(191.0, false, 192.0)
	await _until(func() -> bool: return _enemy.state == State.ATTACK_RECOVERY)
	_check(_enemy.position.x < 28.0 and _enemy.is_on_floor(), "forward supports limit a bite at the ledge")

	await _setup(189.0)
	await _until(func() -> bool: return _enemy.state == State.ATTACK_TELEGRAPH)
	_box(Rect2(163, -210, 8, 210))
	await _ticks(55)
	_check(_enemy.state == State.ATTACK_RECOVERY and _player.health.current_hp == 100
		and absf(_enemy.position.x) < 0.2, "wall introduced during anticipation prevents bite and travel")

	await _setup(185.0)
	_enemy.cooldown_remaining = 20.0
	_enemy._enter_idle()
	Input.action_press(&"crouch")
	_check(await _until(func() -> bool: return _player.current_state == "crouch_idle"), "player takes the low posture before entering the tunnel")
	# Build the ceiling after the player lowers.
	_box(Rect2(-350, -192, 700, 64))
	_enemy.cooldown_remaining = 0.0
	await _ticks(135)
	_check(_enemy.state == State.IDLE and _player.health.current_hp == 100
		and _enemy._target == _player, "128-unit clearance suppresses offense against a detected player")
	_enemy.hurtbox.take_damage(DamageHit.new(100))
	await _ticks(165)
	_check(_enemy.state == State.DEATH_IDLE and _enemy.get_node("CollisionShape2D").disabled,
		"corpse in the tunnel leaves the passage physically open")
	Input.action_release(&"crouch")


func _test_player_attacks() -> void:
	for key: Key in [KEY_X, KEY_C]:
		await _setup(185.0)
		_enemy.cooldown_remaining = 20.0
		_enemy._enter_idle()
		_player.sprite.flip_h = true
		Input.action_press(&"crouch")
		_check(await _until(func() -> bool: return _player.current_state == "crouch_idle"), "player reaches low attack posture")
		_tap(key)
		_check(await _until(func() -> bool: return _enemy.health.current_hp < 60), "player's low attack hits the torso")
		Input.action_release(&"crouch")

	await _setup(176.0)
	_enemy.cooldown_remaining = 20.0
	_enemy._enter_idle()
	await _until(func() -> bool: return _player.current_state == "idle")
	_player.sprite.flip_h = true
	_tap(KEY_C)
	_check(await _until(func() -> bool: return _enemy.health.current_hp == 45), "standing kick catches the body with its lower impact pose")

	await _setup(169.0)
	_player.sprite.flip_h = true
	await _until(func() -> bool: return _enemy.state == State.ATTACK_TELEGRAPH and _enemy.sprite.frame >= 3)
	_tap(KEY_X)
	_check(await _until(func() -> bool: return _enemy.health.current_hp == 50), "standing jab can hit the raised head")
	await _until(func() -> bool: return _player.current_state == "attack_1" and _player.sprite.frame >= 4)
	_tap(KEY_X)
	_check(await _until(func() -> bool: return _player.current_state == "attack_2", 65), "real player can chain the cross after the jab")


func _test_elyndor() -> void:
	_stage.queue_free()
	await process_frame
	var location := load("res://maps/elyndor/elyndor_blockout_v01.tscn") as PackedScene
	_stage = location.instantiate()
	_enemy = _stage.get_node("Enemies/RootCentipede")
	_player = _stage.get_node("Player")
	_player.position = _enemy.position + Vector2(183, 0)
	root.add_child(_stage)
	_check(await _until(func() -> bool: return _enemy.state == State.ATTACK_TELEGRAPH),
		"existing Elyndor encounter can start combat on the open side")
	_check(await _until(func() -> bool: return _player.health.current_hp == 82),
		"existing encounter can hit the protagonist on the actual level floor")


func _setup(player_x: float, facing_left := false, floor_end := 2400.0) -> void:
	Input.action_release(&"crouch")
	if is_instance_valid(_stage):
		_stage.queue_free()
		await process_frame
	_stage = Node2D.new()
	root.add_child(_stage)
	_box(Rect2(-2400, 0, floor_end + 2400, 64))
	_enemy = ENEMY.instantiate() as Centipede
	_enemy.start_facing_left = facing_left
	_enemy.patrol_range = 0.0
	_stage.add_child(_enemy)
	_player = HERO.instantiate() as Player
	_player.position.x = player_x
	_stage.add_child(_player)
	_impact_frames.clear()
	_player.health.damage_received.connect(func(hit: DamageHit, _amount: int) -> void:
		if hit.attacker == _enemy:
			_impact_frames.append(_enemy.sprite.frame)
	)
	await _ticks(3)


func _box(rect: Rect2) -> void:
	var body := StaticBody2D.new()
	var collider := CollisionShape2D.new()
	var rectangle := RectangleShape2D.new()
	rectangle.size = rect.size
	collider.shape = rectangle
	body.position = rect.get_center()
	body.add_child(collider)
	_stage.add_child(body)


func _tap(key: Key) -> void:
	for pressed: bool in [true, false]:
		var event := InputEventKey.new()
		event.physical_keycode = key
		event.pressed = pressed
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


func _check(ok: bool, description: String) -> void:
	_checks += 1
	if not ok:
		_failures += 1
		push_error(description)
