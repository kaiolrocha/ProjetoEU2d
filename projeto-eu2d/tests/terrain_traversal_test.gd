extends SceneTree

const Player := preload("res://player.gd")
const Terrain := preload("res://terrain_traversal.gd")
const PlayerScene := preload("res://Player.tscn")
const Trap := preload("res://spike_trap.tscn")
const HEIGHTS := [3, 4, 5, 8, 15, 16, 17, 31, 32, 33, 42, 63, 64, 65, 96]
const UP := [Terrain.MICRO, Terrain.MICRO, &"step_up", &"step_up", &"step_up", &"step_up", &"step_up",
	&"step_up", &"step_up", &"high_step_up", &"high_step_up", &"high_step_up", &"high_step_up", &"", &""]
const DOWN := [Terrain.MICRO, Terrain.MICRO, &"micro_step_down", &"micro_step_down", &"micro_step_down", &"micro_step_down",
	&"step_down", &"step_down", &"step_down", &"high_step_down", &"high_step_down", &"high_step_down", &"high_step_down", &"", &""]
const INPUTS := [&"move_left", &"move_right", &"run", &"jump", &"crouch"]

var _stage: Node2D
var _player: Player
var _failures := 0
var _assertions := 0

func _initialize() -> void:
	_run.call_deferred()

func _run() -> void:
	for index in HEIGHTS.size():
		for direction in [-1, 1]:
			for running in [false, true]:
				await _cross(HEIGHTS[index], direction, running, false, UP[index])
				await _cross(HEIGHTS[index], direction, running, true, DOWN[index])
	await _interruptions()
	await _descending_interruptions()
	await _unsafe_destinations()
	print("Terrain Traversal: %d verificações, %d falhas" % [_assertions, _failures])
	quit(1 if _failures else 0)

func _cross(height: float, direction: float, running: bool, descending: bool, expected: StringName) -> void:
	var ground_y := -height if descending else 0.0
	var target_y := 0.0 if descending else -height
	await _setup(Vector2(-105.0 * direction, ground_y), height, direction, descending)
	_press_direction(direction, running)
	var techniques: Array[StringName] = []
	var airborne_animation := false
	var overlapped := false
	var furthest_tick := 0.0
	var last := _player.position
	var peak_frame := -1
	var min_stamina := _player.stamina.current_stamina
	var correct_orientation := true
	for i in 135:
		await physics_frame
		var step := _player.traversal.active
		min_stamina = minf(min_stamina, _player.stamina.current_stamina)
		if step != null:
			if not techniques.has(step.technique):
				techniques.append(step.technique)
			if step.technique != Terrain.MICRO:
				peak_frame = maxi(peak_frame, _player.sprite.frame)
				correct_orientation = correct_orientation and _player.sprite.flip_h == (direction < 0.0)
		airborne_animation = airborne_animation or _player.current_state in ["jump_fall", "land"]
		overlapped = overlapped or _overlaps_solid()
		furthest_tick = maxf(furthest_tick, _player.position.distance_to(last))
		last = _player.position
		if _player.position.x * direction > 67.0 and _player.is_on_floor():
			break
	var label := "%d u, dir. %d, corrida %s, descida %s" % [height, direction, running, descending]
	_check(techniques == ([] if expected.is_empty() else [expected]), "técnica em %s: %s" % [label, techniques])
	_check(not overlapped and furthest_tick < 12.5, "movimento contínuo em %s (av. %.2f u)" % [label, furthest_tick])
	if descending or not expected.is_empty():
		_check(absf(_player.position.y - target_y) < 0.22 and _player.position.x * direction > 67.0,
			"apoio de saída em %s: %s" % [label, _player.position])
	else:
		_check(_player.position.x * direction < 0.0 and absf(_player.position.y) < 0.25, "bloqueio em %s" % label)
	_check(airborne_animation == (descending and expected.is_empty()), "transição aérea em %s" % label)
	if not expected.is_empty() and expected != Terrain.MICRO:
		_check(peak_frame == _player.sprite.sprite_frames.get_frame_count(expected) - 1 and correct_orientation,
			"ordem e espelhamento em %s" % label)
	if not running:
		_check(_player.stamina.current_stamina == _player.stamina.max_stamina, "0 SP em %s" % label)
	else:
		_check(min_stamina < _player.stamina.max_stamina, "consumo da corrida em %s" % label)

func _interruptions() -> void:
	for action in [&"release", &"reverse", &"jump", &"crouch", &"attack", &"kick"]:
		await _setup(Vector2(-100, 0), 64, 1.0, false)
		_press_direction(1.0, false)
		if not await _wait_for_step(false):
			continue
		match action:
			&"release": Input.action_release(&"move_right")
			&"reverse":
				Input.action_release(&"move_right")
				Input.action_press(&"move_left")
			&"attack", &"kick": _player.attack_requested = action
			_: Input.action_press(action)
		await _ticks(2)
		var expected := {&"release": "idle", &"reverse": "walk", &"jump": "jump_start",
			&"crouch": "crouch_enter", &"attack": "attack_1", &"kick": "kick_1"}
		_check(_player.traversal.active == null and _player.current_state == expected[action] and _player.position.y > -1.0,
			"interrupção antes do contato: %s / %s" % [action, _player.current_state])

	for action in [&"release", &"reverse", &"jump", &"kick", &"damage", &"death", &"remove_support", &"obstruct"]:
		var landing := await _setup(Vector2(-100, 0), 64, 1.0, false)
		_press_direction(1.0, false)
		if not await _wait_for_step(true):
			continue
		var stamina := _player.stamina.current_stamina
		match action:
			&"release": Input.action_release(&"move_right")
			&"reverse":
				Input.action_release(&"move_right")
				Input.action_press(&"move_left")
			&"jump": Input.action_press(&"jump")
			&"kick": _player.attack_requested = action
			&"damage", &"death":
				var damage := 100 if action == &"death" else 10
				_player.take_damage(DamageHit.new(damage, Vector2.ZERO, Vector2.LEFT, Vector2(100.0, 0.0)))
			&"remove_support": landing.queue_free()
			&"obstruct": _solid(Rect2(-4, -237, 80, 40))
		await _ticks(12 if action == &"obstruct" else 4)
		if action in [&"damage", &"death", &"remove_support", &"obstruct"]:
			_check(_player.traversal.active == null and _player.sprite.position == Vector2.ZERO,
				"cancelamento prioritário: %s" % action)
			if action == &"death":
				_release_inputs()
				await _ticks(90)
				_player.respawn()
				await _ticks(4)
				_check(not _player.health.is_dead() and _player.traversal.active == null and _player.stamina.get_stamina_ratio() == 1.0,
					"respawn limpa a transferência e restaura stamina")
		else:
			_check(_player.traversal.active != null and _player.stamina.current_stamina == stamina,
				"comprometimento preservado sem gasto discreto: %s" % action)
			for i in 36:
				if _player.traversal.active == null:
					break
				await physics_frame
			_check(_player.position.y <= -63.75 and _player.is_on_floor(), "transferência termina em apoio: %s" % action)

func _unsafe_destinations() -> void:
	await _setup(Vector2(-100, -42), 42, 1.0, true)
	var trap := Trap.instantiate() as Node2D
	trap.position = Vector2(53, 0)
	_stage.add_child(trap)
	_press_direction(1.0, false)
	var assisted := false
	var air := false
	for i in 62:
		await physics_frame
		assisted = assisted or _player.traversal.active != null
		air = air or _player.current_state == "jump_fall"
	_check(not assisted and air and _player.health.current_hp < _player.health.max_hp, "espinhos vetam assistência e continuam causando dano")

	var landing := await _setup(Vector2(-100, -42), 42, 1.0, true)
	landing.position.x += 90
	_press_direction(1.0, false)
	assisted = false
	air = false
	for i in 60:
		await physics_frame
		assisted = assisted or _player.traversal.active != null
		air = air or _player.current_state == "jump_fall"
	_check(not assisted and air, "vão sem apoio permanece em queda")

func _descending_interruptions() -> void:
	await _setup(Vector2(-100, -64), 64, 1.0, true)
	_press_direction(1.0, false)
	if await _wait_for_step(false):
		while _player.traversal.active != null and _player.traversal.active.elapsed_frames < 2.6:
			await physics_frame
		Input.action_release(&"move_right")
		Input.action_press(&"move_left")
		await _ticks(2)
		_check(_player.traversal.active == null and _player.is_on_floor() and _player.position.y < -63.8
			and _player.sprite.flip_h, "a descida mantém o apoio superior até o comprometimento")

	await _setup(Vector2(-100, -64), 64, 1.0, true)
	_press_direction(1.0, false)
	if await _wait_for_step(true):
		while _player.traversal.active != null and not _player.traversal.active.landed():
			await physics_frame
		_check(_player.traversal.active != null and _player.is_on_floor(), "a descida alcança chão durante a recuperação")
		Input.action_press(&"jump")
		await _ticks(2)
		_check(_player.current_state == "jump_start" and _player.traversal.active == null
			and _player.stamina.current_stamina == _player.stamina.max_stamina, "salto volta a responder após o contato inferior")

func _wait_for_step(committed: bool) -> bool:
	for i in 75:
		await physics_frame
		var step := _player.traversal.active
		if step != null and step.committed() == committed:
			return true
	_check(false, "a fase solicitada da transposição não foi alcançada")
	return false

func _setup(spawn: Vector2, height: float, direction: float, descending: bool) -> StaticBody2D:
	_release_inputs()
	if _stage != null:
		_stage.queue_free()
		await _ticks(2)
	_stage = Node2D.new()
	root.add_child(_stage)
	var source := -height if descending else 0.0
	var target := 0.0 if descending else -height
	_solid(Rect2(-400.0 if direction > 0.0 else 0.0, source, 400.0, 150.0))
	var landing := _solid(Rect2(0.0 if direction > 0.0 else -400.0, target, 400.0, 150.0))
	_player = PlayerScene.instantiate()
	_player.position = spawn
	_stage.add_child(_player)
	await _ticks(30)
	return landing

func _solid(rect: Rect2) -> StaticBody2D:
	var body := StaticBody2D.new()
	var collider := CollisionShape2D.new()
	var shape := RectangleShape2D.new()
	shape.size = rect.size
	collider.shape = shape
	body.position = rect.get_center()
	body.add_child(collider)
	_stage.add_child(body)
	return body

func _overlaps_solid() -> bool:
	var capsule := _player.standing_shape.duplicate() as CapsuleShape2D
	capsule.height -= 0.40
	capsule.radius -= 0.20
	var query := PhysicsShapeQueryParameters2D.new()
	query.shape = capsule
	query.transform = _player.body_collision.global_transform
	query.collision_mask = _player.collision_mask
	query.exclude = [_player.get_rid()]
	return not _player.get_world_2d().direct_space_state.intersect_shape(query, 1).is_empty()

func _press_direction(direction: float, running: bool) -> void:
	Input.action_press(&"move_right" if direction > 0 else &"move_left")
	if running:
		Input.action_press(&"run")

func _release_inputs() -> void:
	for action in INPUTS:
		Input.action_release(action)

func _ticks(amount: int) -> void:
	for i in amount:
		await physics_frame

func _check(passed: bool, message: String) -> void:
	_assertions += 1
	if not passed:
		_failures += 1
		printerr("FAIL: ", message)
