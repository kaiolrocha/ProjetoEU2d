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
	await ticks(145)
	check(player.health.current_hp == hp and trap.phase == Reactive.Phase.IDLE, "esquiva e retorno")
	player.position = trap.position
	var visited := {}
	for i in 145:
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
	print("Espinheiros e formações I: ", failures, " falhas")
	quit(int(failures > 0))
