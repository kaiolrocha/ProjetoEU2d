extends SceneTree

const Lab := preload("res://tests/elyndor_terrain_lab_v03/elyndor_terrain_lab_v03.tscn")
const Reactive := preload("res://hazards/reactive_thorns.gd")
var failures := 0


func _initialize() -> void:
	run.call_deferred()


func check(ok: bool, label: String) -> void:
	if not ok:
		printerr("FAIL ", label)
		failures += 1


func ticks(count: int) -> void:
	for i in count:
		await physics_frame


func cross(player, trap: Reactive, direction: int, running: bool) -> void:
	var action := "move_right" if direction > 0 else "move_left"
	player.health.heal(trap.damage)
	player.position = trap.position - Vector2(direction * 200, 0)
	player.velocity = Vector2.ZERO
	await ticks(45)
	check(trap.phase == Reactive.Phase.IDLE and not player.health.is_invulnerable(), "partida livre")
	var hp: int = player.health.current_hp
	Input.action_press(action)
	if running:
		Input.action_press("run")
	var speed := 0.0
	var clearance := -INF
	var strike := false
	for i in 150:
		await physics_frame
		if trap.phase == Reactive.Phase.WARNING and speed == 0:
			speed = absf(player.get_real_velocity().x)
		if trap.phase == Reactive.Phase.EXTENDING and clearance == -INF:
			# Meia largura visual (64 u) mais o raio da hurtbox de Frank.
			clearance = direction * (player.position.x - trap.position.x) - 83.0
		strike = strike or trap.phase == Reactive.Phase.STRIKE
		if strike and direction * (player.position.x - trap.position.x) > 165:
			break
	check(direction * (player.position.x - trap.position.x) > 165, "saída do sensor")
	Input.action_release(action)
	Input.action_release("run")
	print("Sentido ", direction, " velocidade ", speed, " folga na projeção ", clearance, " dano ", hp-player.health.current_hp)
	check(strike and absf(speed - (player.run_speed if running else player.speed)) < 1, "velocidade e ataque")
	if running:
		check(clearance >= 25 and player.health.current_hp == hp, "corrida sem dano antes da projeção")
	else:
		check(player.health.current_hp == hp-trap.damage, "caminhada exposta")
	await ticks(120)


func run() -> void:
	var lab := Lab.instantiate()
	var layer := lab.get_node("FormacoesI_Provisorias/PaletaI") as TileMapLayer
	var source := layer.tile_set.get_source(0) as TileSetScenesCollectionSource
	check(source.get_scene_tiles_count() == 12, "paleta I")
	layer.set_cell(Vector2i(10, -18), 0, Vector2i.ZERO, 6)
	root.add_child(lab)
	var player = lab.get_node("Player")
	var fixed = lab.get_node("Armadilhas/EspinheiroPermanente")
	var trap := lab.get_node("Armadilhas/EspinheiroReativo") as Reactive
	await ticks(10)
	check(layer.get_child_count() == 1, "pintura de formação")
	check(lab.get_node("FormacoesI_Provisorias").find_children("*", "CollisionObject2D", true, false).is_empty(), "I sem colisão")
	check(trap.phase == Reactive.Phase.IDLE and not trap.damage_area.monitoring, "repouso")
	player.position = fixed.position
	await ticks(5)
	check(player.health.current_hp == 100-fixed.damage, "contato permanente")
	player.position = trap.position + Vector2(300, 0)
	await ticks(90)
	var hp: int = player.health.current_hp
	player.position = trap.position + Vector2(105, 0)
	await ticks(6)
	check(trap.phase == Reactive.Phase.WARNING and not trap.damage_area.monitoring, "aproximação")
	player.position = trap.position + Vector2(300, 0)
	await ticks(165)
	check(player.health.current_hp == hp and trap.phase == Reactive.Phase.IDLE, "esquiva e retorno")
	player.position = trap.position
	var visited := {}
	for i in 165:
		await physics_frame
		visited[trap.phase] = true
		check(trap.sprite.frame == trap.phase, "sincronia visual")
		check(trap.damage_area.monitoring == (trap.phase == Reactive.Phase.STRIKE), "janela de dano")
		if trap.phase in [Reactive.Phase.WARNING, Reactive.Phase.EXTENDING]:
			check(player.health.current_hp == hp, "aviso seguro")
		if player.health.current_hp < hp:
			player.position = trap.position + Vector2(300, 0)
	check(visited.size() == 6 and trap.phase == Reactive.Phase.IDLE, "seis poses")
	check(player.health.current_hp == hp-trap.damage, "dano reativo")
	for direction in [1, -1]:
		await cross(player, trap, direction, true)
		await cross(player, trap, direction, false)
	print("Espinheiros e formações I: ", failures, " falhas")
	quit(int(failures > 0))
