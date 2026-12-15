extends SceneTree

func _initialize():
	run.call_deferred()

func run():
	var file = FileAccess.open(ProjectSettings.globalize_path("res://../terreno/abc/fase.csv"),FileAccess.WRITE)
	file.store_line("perfil,vista,carga_ms,quadro_ms,fps,calls,texturas_MiB,objetos_fisicos,formas,nos,processo_ms,fisica_ms")
	for density in [2,4,8]:
		var start = Time.get_ticks_msec()
		var level = load("res://maps/elyndor/elyndor_blockout_v02.tscn").instantiate()
		level.density = density
		root.add_child(level)
		current_scene = level
		var load_ms = Time.get_ticks_msec()-start
		var p = level.get_node("Player")
		for mode in ["chegada","combate"]:
			if mode=="combate":
				p.position = level.get_node("Enemies/BarkStalker").position-Vector2(72,0)
				level.get_node("Camera2D").snap_to_target()
			for i in (100 if mode=="chegada" else 15):
				await process_frame
			var t = Time.get_ticks_usec()
			var calls = 0.0
			var process_ms = 0.0
			var physics_ms = 0.0
			for i in 90:
				if mode=="combate" and i%30==0:
					for down in [true,false]:
						var ev = InputEventAction.new()
						ev.action = "kick"
						ev.pressed = down
						Input.parse_input_event(ev)
				await RenderingServer.frame_post_draw
				calls += Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME)
				process_ms += Performance.get_monitor(Performance.TIME_PROCESS)*1000
				physics_ms += Performance.get_monitor(Performance.TIME_PHYSICS_PROCESS)*1000
			var ms = (Time.get_ticks_usec()-t)/90000.0
			var objects = level.find_children("*","CollisionObject2D",true,false).size()
			var shapes = level.find_children("*","CollisionShape2D",true,false).size()
			file.store_csv_line([str(density),mode,str(load_ms),str(ms),str(1000/ms),str(calls/90),
				str(Performance.get_monitor(Performance.RENDER_TEXTURE_MEM_USED)/1048576.0),
				str(objects),str(shapes),str(Performance.get_monitor(Performance.OBJECT_NODE_COUNT)),
				str(process_ms/90),str(physics_ms/90)])
			file.flush()
			print(density," ",mode," ",p.current_state," ",p.health.current_hp)
		level.free()
		await process_frame
	quit()
