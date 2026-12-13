extends SceneTree

const Player := preload("res://player/player.gd")
const Terrain := preload("res://player/terrain_traversal.gd")
const PlayerScene := preload("res://player/Player.tscn")
const Trap := preload("res://hazards/spike_trap.tscn")
const HEIGHTS := [3, 4, 5, 8, 11, 12, 13, 15, 16, 17, 23, 24, 25, 31, 32, 33, 42, 43, 56, 63, 64, 65, 66, 96]
const UP := [Terrain.MICRO, Terrain.MICRO, Terrain.LOW_STEP_UP, Terrain.LOW_STEP_UP,
	Terrain.LOW_STEP_UP, Terrain.LOW_STEP_UP, Terrain.MID_STEP_UP, Terrain.MID_STEP_UP, Terrain.MID_STEP_UP, Terrain.MID_STEP_UP,
	Terrain.MID_STEP_UP, Terrain.MID_STEP_UP, Terrain.TOP_STEP_UP, Terrain.TOP_STEP_UP, Terrain.TOP_STEP_UP,
	&"high_step_up", &"high_step_up", &"tall_step_up", &"tall_step_up", &"tall_step_up", &"tall_step_up", &"tall_step_up", &"", &""]
const DOWN := [Terrain.MICRO, Terrain.MICRO, &"micro_step_down", &"micro_step_down",
	&"micro_step_down", &"micro_step_down", &"micro_step_down", &"micro_step_down", &"micro_step_down",
	&"step_down", &"step_down", &"step_down", &"step_down", &"step_down", &"step_down",
	&"high_step_down", &"high_step_down", &"tall_step_down", &"tall_step_down", &"tall_step_down", &"tall_step_down", &"tall_step_down", Terrain.EDGE, Terrain.EDGE]
const INPUTS := [&"move_left", &"move_right", &"run", &"jump", &"crouch"]

var _stage: Node2D
var _player: Player
var _failures := 0
var _assertions := 0
var _stairs_climbs := 0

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
	for direction in [-1.0, 1.0]:
		await _climb(direction)
		await _crouch(direction)
		await _short_tread(direction, 10.0)
		await _short_tread(direction, 16.0)
		await _stop_on_lip(direction)
		await _step_under_one_way(direction)
		for running in [false, true]:
			await _stairs(direction, running, [16, 32, 48, 32, 16])
			await _stairs(direction, running, [8, 40, 96, 63, 31])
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
	var min_stamina := _player.stamina.current_stamina
	var correct_orientation := true
	var still_at_lip := 0
	var correct_sprite := true
	var shown_frames: Array[int] = []
	for i in 135:
		await physics_frame
		var step := _player.traversal.active
		min_stamina = minf(min_stamina, _player.stamina.current_stamina)
		if step != null:
			if not techniques.has(step.technique):
				techniques.append(step.technique)
			correct_orientation = correct_orientation and _player.sprite.flip_h == (direction < 0.0)
			var animated := step.technique in Player.ACTIVE_STEP_ART
			correct_sprite = correct_sprite and ((_player.sprite.animation == step.technique) == animated)
			if animated and _player.sprite.frame not in shown_frames:
				shown_frames.append(_player.sprite.frame)
			if descending and not step.committed() and _player.is_on_floor() and _player.position.distance_to(last) < 0.05:
				still_at_lip += 1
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
	_check(airborne_animation == (expected == Terrain.EDGE), "transição aérea em %s" % label)
	_check(correct_sprite and correct_orientation, "orientação e animação correta em %s" % label)
	if expected in Player.ACTIVE_STEP_ART:
		var last_frame := _player.sprite.sprite_frames.get_frame_count(expected) - 1
		var sorted_frames := shown_frames.duplicate()
		sorted_frames.sort()
		_check(not shown_frames.is_empty() and shown_frames == sorted_frames and shown_frames[-1] == last_frame,
			"progressão até a pose de saída em %s: %s" % [label, shown_frames])
	if descending and height >= 65.0:
		_check(still_at_lip >= 4, "pausa com apoio na borda em %s (ticks: %d)" % [label, still_at_lip])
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
	_check(assisted and air, "vão sem apoio usa aproximação de borda e retorna à queda normal")

func _descending_interruptions() -> void:
	await _setup(Vector2(-100, -64), 64, 1.0, true)
	_press_direction(1.0, false)
	if await _wait_for_step(false):
		while _player.traversal.active != null and _player.traversal.active.elapsed < _player.traversal.active.commit_time - 0.03:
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
		_check(_player.is_on_floor(), "a descida devolve o apoio físico")
		Input.action_press(&"jump")
		await _ticks(2)
		_check(_player.current_state == "jump_start" and _player.traversal.active == null
			and _player.stamina.current_stamina == _player.stamina.max_stamina, "salto volta a responder após o contato inferior")

func _climb(direction: float) -> void:
	await _setup(Vector2(-75 * direction, 0), 96, direction, false)
	_player.stamina.stamina_regeneration_rate = 0.0
	_press_direction(direction, false)
	await _ticks(35)
	_check(_player.traversal.active == null and _player.is_on_floor() and _player.position.x * direction < -17,
		"96 u espera um comando de escalada")
	Input.action_press(&"jump")
	var used_climb := false
	var setup_grounded := 0
	var invalid := false
	for i in 55:
		await physics_frame
		var step := _player.traversal.active
		if step != null and step.technique == Terrain.CLIMB:
			used_climb = true
			if not step.committed() and _player.is_on_floor():
				setup_grounded += 1
		invalid = invalid or _overlaps_solid() or _player.current_state == "jump_start"
	_check(used_climb and setup_grounded >= 5 and _player.is_on_floor() and absf(_player.position.y + 96.0) < 0.22,
		"96 u sobe com preparação apoiada (%d) e termina no topo: %s" % [setup_grounded, _player.position])
	_check(not invalid and _player.stamina.current_stamina == 90.0, "escalada validada cobra um único custo de salto")

func _crouch(direction: float) -> void:
	await _setup(Vector2(-105 * direction, 0), 24, direction, false)
	_solid(Rect2(-48, -166, 96, 22))
	_press_direction(direction, false)
	await _ticks(32)
	_check(_player.position.x * direction < -50 and _player.position.y > -0.22, "teto bloqueia avanço em pé")
	Input.action_press(&"crouch")
	var advanced := false
	var penetration := false
	for i in 110:
		await physics_frame
		advanced = advanced or (_player.traversal.active != null and _player.traversal.active.crouched)
		penetration = penetration or _overlaps_solid()
		if _player.position.x * direction >= 62:
			break
	_check(advanced and not penetration and _player.crouched and _player.position.x * direction >= 62 and absf(_player.position.y + 24.0) < 0.22,
		"cápsula baixa transpõe 24 u sob o teto: %s" % _player.position)

	await _new_stage()
	_solid(Rect2(-400, 0, 386, 140))
	_solid(Rect2(14, 0, 386, 140))
	_solid(Rect2(-150, -166, 300, 22))
	await _spawn(Vector2(-180 * direction, 0))
	Input.action_press(&"crouch")
	await _ticks(30)
	_press_direction(direction, false)
	for i in 135:
		await physics_frame
		if _player.position.x * direction >= -17:
			break
	var before := "%s %s piso=%s rota=%s teto=%s" % [_player.position, _player.current_state, _player.is_on_floor(),
		_player.traversal.active.committed() if _player.traversal.active != null else "sem rota",
		_player.test_move(_player.global_transform, Vector2.UP * 2.0)]
	Input.action_press(&"jump")
	var best := 0.0
	var crouched_in_air := true
	for i in 44:
		await physics_frame
		best = minf(best, _player.position.y)
		crouched_in_air = crouched_in_air and _player.crouched
	_check(crouched_in_air and best <= -31 and best >= -35 and _player.position.x * direction > 14 and _player.is_on_floor(),
		"pulo agachado atravessa 28 u (antes %s, ápice %.2f, posição %s, SP %s)" % [before, best, _player.position, _player.stamina.current_stamina])

func _stop_on_lip(direction: float) -> void:
	await _setup(Vector2(-110 * direction, -42), 42, direction, true)
	_press_direction(direction, true)
	for i in 80:
		await physics_frame
		var step := _player.traversal.active
		if step != null and not step.committed() and _player.position.x * direction >= -8.0:
			break
	var at_edge := _player.position.x * direction
	Input.action_release(&"move_right" if direction > 0.0 else &"move_left")
	await _ticks(25)
	_check(at_edge >= -8.0 and at_edge < 0.0 and _player.is_on_floor() and absf(_player.position.y + 42.0) < 0.22,
		"soltar a direção em corrida para na borda de 42 u (%.2f, posição %s)" % [at_edge, _player.position])

func _short_tread(direction: float, width: float) -> void:
	await _new_stage()
	_solid(Rect2(-400, 0, 800, 110))
	_solid(Rect2(-width * 0.5, -32, width, 32))
	await _spawn(Vector2(-90 * direction, 0))
	_press_direction(direction, false)
	var peak := 0.0
	var plan: Terrain.Step
	var plan_count := 0
	var plan_ticks := 0
	var finish_x := INF
	var air := false
	var overlap := false
	var ticks := 0
	for i in 90:
		await physics_frame
		ticks += 1
		var active := _player.traversal.active
		if active != null and active != plan:
			plan_count += 1
			plan = active
		if active != null:
			plan_ticks += 1
		elif plan != null and is_inf(finish_x):
			finish_x = _player.position.x
		peak = minf(peak, _player.position.y)
		air = air or _player.current_state in ["jump_start", "jump_rise", "jump_fall", "land"]
		overlap = overlap or _overlaps_solid()
		if _player.position.x * direction >= 90:
			break
	_check(peak <= -31.8 and not air and not overlap and ticks <= 75,
		"apoio de %.0f u é transposto a pé sem salto (%.2f de altura, %d ticks)" % [width, peak, ticks])
	_check(plan_count == 1 and plan != null and plan.technique == Terrain.NARROW_STEP_OVER
		and plan.finished() and absf(plan.width - width) < 0.02
		and absf(finish_x - plan.points[-1].x) <= _player.traversal_config.support_tolerance
		and is_equal_approx(_player.stamina.current_stamina, _player.stamina.max_stamina),
		"32 × %.0f u seleciona um plano completo de Narrow Step Over sem custo" % width)
	if plan != null:
		var origin := Vector2(-width * 0.5 * direction, 0.0)
		var points := PackedVector2Array()
		for point in plan.points:
			points.append(Vector2((point.x - origin.x) * direction, point.y))
		print("TR-021 32 × %.0f u, dir %.0f: %.4f s (%d passos) | ΔX %.2f u | topo %.4f s | até borda %.4f s | pontos %s" % [
			width, direction, plan.duration, plan_ticks + 1, absf(finish_x - plan.points[0].x),
			plan.top_time, plan.leave_top_time, points])

func _step_under_one_way(direction: float) -> void:
	await _setup(Vector2(-100 * direction, 0), 32, direction, false)
	_solid(Rect2(-55, -70, 110, 28), true)
	_press_direction(direction, false)
	await _ticks(65)
	_check(_player.position.x * direction > 65 and absf(_player.position.y + 32.0) < 0.22,
		"degrau sólido passa sob uma one-way ao manter os pés abaixo da face")

	await _setup(Vector2(-100 * direction, 0), 32, direction, false)
	_solid(Rect2(-55, -18, 110, 8), true)
	_press_direction(direction, false)
	await _ticks(65)
	_check(_player.position.x * direction < 0.0 and absf(_player.position.y) < 0.22,
		"a assistência de degrau não atravessa a face one-way de baixo para cima")

func _stairs(direction: float, running: bool, heights: Array) -> void:
	await _new_stage()
	_solid(Rect2(-440, 0, 880, 100))
	for index in heights.size():
		_solid(Rect2(-125 + index * 50, -heights[index], 50, heights[index]))
	await _spawn(Vector2(-180 * direction, 0))
	_press_direction(direction, running)
	var peak := 0.0
	var penetrated := false
	var air := false
	var ticks := 0
	_player.stepped_up.connect(func(_height: float) -> void: _stairs_climbs += 1)
	_stairs_climbs = 0
	for i in 220:
		await physics_frame
		ticks += 1
		peak = minf(peak, _player.position.y)
		penetrated = penetrated or _overlaps_solid()
		air = air or _player.current_state in ["jump_fall", "land"]
		if _player.position.x * direction >= 180:
			break
	_check(_stairs_climbs == 3 and peak <= -float(heights.max()) + 0.22 and not penetrated and not air
		and _player.position.x * direction >= 180 and absf(_player.position.y) < 0.22,
		"escada %s dir. %s corrida %s: %d subidas, máximo %.2f, %d ticks, posição %s, ar %s"
		% [heights, direction, running, _stairs_climbs, peak, ticks, _player.position, air])

func _wait_for_step(committed: bool) -> bool:
	for i in 75:
		await physics_frame
		var step := _player.traversal.active
		if step != null and step.committed() == committed:
			return true
	_check(false, "a fase solicitada da transposição não foi alcançada")
	return false

func _setup(spawn: Vector2, height: float, direction: float, descending: bool) -> StaticBody2D:
	await _new_stage()
	var source := -height if descending else 0.0
	var target := 0.0 if descending else -height
	_solid(Rect2(-400.0 if direction > 0.0 else 0.0, source, 400.0, 150.0))
	var landing := _solid(Rect2(0.0 if direction > 0.0 else -400.0, target, 400.0, 150.0))
	await _spawn(spawn)
	return landing

func _new_stage() -> void:
	_release_inputs()
	if _stage != null:
		_stage.queue_free()
		await _ticks(2)
	_stage = Node2D.new()
	root.add_child(_stage)

func _spawn(spawn: Vector2) -> void:
	_player = PlayerScene.instantiate()
	_player.position = spawn
	_stage.add_child(_player)
	await _ticks(30)

func _solid(rect: Rect2, one_way := false) -> StaticBody2D:
	var body := StaticBody2D.new()
	var collider := CollisionShape2D.new()
	var shape := RectangleShape2D.new()
	shape.size = rect.size
	collider.shape = shape
	collider.one_way_collision = one_way
	body.position = rect.get_center()
	body.add_child(collider)
	_stage.add_child(body)
	return body

func _overlaps_solid() -> bool:
	var capsule := _player.body_collision.shape.duplicate() as CapsuleShape2D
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
