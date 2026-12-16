extends SceneTree

const LAB := preload("res://tests/elyndor_terrain_lab_v03/elyndor_terrain_lab_v03.tscn")
var lab
var player
var visual
var failures := 0


func _initialize() -> void:
	_run.call_deferred()


func check(ok: bool, message: String) -> void:
	if not ok:
		failures += 1
		printerr("FAIL ", message, " ", player.position, " ", player.current_state)


func ticks(count: int) -> void:
	for i in count:
		await physics_frame


func place(x: float) -> void:
	for action in ["move_left", "move_right", "jump", "run", "crouch"]:
		Input.action_release(action)
	player.position = Vector2(x, -0.1)
	player.velocity = Vector2.ZERO
	await ticks(40)


func clip(name_: String, mirrored := false) -> void:
	await ticks(3)
	check(visual.visible and not player.sprite.visible and visual.animation == name_
		and visual.flip_h == mirrored, name_ + " visto " + str(visual.animation))
	await ticks(22)
	check(not visual.visible and player.sprite.visible, "saída de " + name_)


func animations() -> void:
	await place(840)
	Input.action_press("move_right")
	await clip("walk_start")
	Input.action_release("move_right")
	await clip("walk_stop")
	Input.action_press("move_left")
	await clip("idle_turn")
	Input.action_release("move_left")
	Input.action_press("move_right")
	await clip("walk_turn", true)
	Input.action_press("run")
	await clip("walk_to_run")
	Input.action_release("move_right")
	Input.action_press("move_left")
	await clip("run_turn")
	Input.action_release("run")
	await clip("run_to_walk", true)
	Input.action_release("move_left")
	Input.action_press("crouch")
	await ticks(35)
	Input.action_press("move_left")
	await clip("crouch_walk_start", true)
	Input.action_release("move_left")
	Input.action_press("move_right")
	await clip("crouch_turn", true)
	Input.action_release("move_right")
	await clip("crouch_walk_stop")
	Input.action_release("crouch")
	await ticks(40)
	Input.action_press("move_right")
	await ticks(3)
	Input.action_press("jump")
	await ticks(2)
	check(not visual.visible and player.current_state == "jump_start", "salto interrompe transição")
	await ticks(90)
	await place(840)
	Input.action_press("move_right")
	await ticks(3)
	var attack := InputEventAction.new()
	attack.action = &"attack"
	attack.pressed = true
	Input.parse_input_event(attack)
	await ticks(3)
	check(player.current_state == "attack_1" and not visual.visible, "ataque interrompe a partida")
	attack.pressed = false
	Input.parse_input_event(attack)
	await ticks(54)


func encounters() -> void:
	await place(23520)
	Input.action_press("move_right")
	var defeated := {}
	for tick in 4200:
		await physics_frame
		for enemy in lab.get_node("Inimigos").get_children():
			if enemy.health.is_dead():
				defeated[enemy.name] = true
				continue
			var distance: float = enemy.position.x - player.position.x
			if distance > 0 and distance < (198 if enemy.name == "RootCentipede" else 106) and tick % 5 == 0:
				for down in [true, false]:
					var event := InputEventAction.new()
					event.action = &"kick"
					event.pressed = down
					Input.parse_input_event(event)
		if player.health.is_dead() or player.position.x > 29480:
			break
	Input.action_release("move_right")
	print("Encontros ", defeated, " HP ", player.health.current_hp)
	check(defeated.size() == 4 and player.position.x > 29480, "combate e chegada")


func cross_track(a: int, b: int, mode := "", ramp := false) -> void:
	await place(a)
	var sign_x := signi(b-a)
	if mode != "":
		Input.action_press(mode)
		await ticks(28)
	Input.action_press("move_right" if sign_x > 0 else "move_left")
	var unsupported := 0
	var wrong_step := 0
	var last_x := a
	var stuck := 0
	for tick in 4500:
		await physics_frame
		if ramp:
			if not player.is_on_floor():
				unsupported += 1
			if player.traversal.active != null:
				wrong_step += 1
			if (unsupported == 1 and not player.is_on_floor()) or (wrong_step == 1 and player.traversal.active != null):
				print("Contato ", player.position, player.velocity, player.current_state)
		if (player.position.x - b) * sign_x >= 0:
			break
		stuck = stuck + 1 if int(player.position.x) == last_x else 0
		last_x = int(player.position.x)
		if stuck > 100:
			break
	print("Trecho ", a, " → ", b, " ", mode, " fim ", player.position, " ar/TR ", unsupported, "/", wrong_step)
	check((player.position.x-b)*sign_x >= 0, "travessia")
	check(unsupported == 0 and wrong_step == 0, "apoio contínuo")


func _run() -> void:
	lab = LAB.instantiate()
	player = lab.get_node("Player")
	visual = player.get_node("LocomotionTransitions")
	# Inspecionar a cena antes de _ready e conferir que a edição sobrevive.
	var tilemap := lab.get_node("Terreno/Paleta") as TileMapLayer
	var fill := lab.get_node("FundoMineral/Preenchimento") as TileMapLayer
	check(fill.get_used_cells().size() > 1000, "preenchimento persistente")
	var count := 0
	for i in tilemap.tile_set.get_source_count():
		var source := tilemap.tile_set.get_source(i) as TileSetScenesCollectionSource
		count += source.get_scene_tiles_count()
	check(count == 124, "biblioteca A–H")
	var cell := Vector2i(20, -18)
	tilemap.set_cell(cell, 0, Vector2i.ZERO, 1)
	var moved := lab.get_node("Organicos").get_child(0) as Node2D
	moved.position = Vector2(24, 66)
	root.add_child(lab)
	await ticks(5)
	check(tilemap.get_child_count() == 1 and moved.position == Vector2(24, 66), "edição manual")
	tilemap.erase_cell(cell)
	await ticks(3)
	check(tilemap.get_child_count() == 0, "remoção de módulo")
	check(lab.get_node("Inimigos").get_child_count() == 4, "quatro encontros")
	check(lab.get_node("Organicos").find_children("*", "CollisionObject2D").is_empty(), "decoração livre")
	await animations()
	player.stamina.run_stamina_cost_per_second = 0
	for mode in ["", "run", "crouch"]:
		await cross_track(1680, 6580, mode, true)
		await cross_track(6580, 1680, mode, true)
	await cross_track(6930, 10700)
	await cross_track(10700, 6930)
	await cross_track(10920, 11320)
	await place(11396)
	Input.action_press("move_right")
	Input.action_press("jump")
	await ticks(2)
	check(player.traversal.active != null and player.traversal.active.technique == &"assisted_climb", "escalada")
	await ticks(68)
	check(absf(player.position.y+96) < 1, "topo de 96")
	await place(13256)
	Input.action_press("jump")
	await ticks(2)
	Input.action_release("jump")
	await ticks(75)
	check(player.is_on_floor() and absf(player.position.y + 96) < 1, "salto e pouso unilateral")
	await place(14680)
	Input.action_press("jump")
	var blocked := false
	for i in 80:
		await physics_frame
		blocked = blocked or player.is_on_ceiling()
		if i == 2:
			Input.action_release("jump")
	check(blocked and player.is_on_floor() and absf(player.position.y) < 1, "face inferior sólida")
	await cross_track(16160, 18940)
	await cross_track(18940, 19500, "crouch")
	await cross_track(19900, 23200)
	await encounters()
	print("V3: ", failures, " falhas")
	quit(1 if failures else 0)
