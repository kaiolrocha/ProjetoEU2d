extends "res://tests/terrain_traversal_test.gd"
## Bancada da física vigente. Executar com --fixed-fps 60 e -- --ticks=30 ou 60.

const MATRIX_HEIGHTS := [4, 8, 16, 24, 32, 42, 56, 65]
const MATRIX_WIDTHS := [4, 8, 10, 16, 24, 32, 38, 50, 64]
const START_X := -160.0
const EXIT_MARGIN := 48.0

var trace := false

func _run() -> void:
	var tick_rate := 60
	for argument in OS.get_cmdline_user_args():
		if argument.begins_with("--ticks="):
			tick_rate = argument.trim_prefix("--ticks=").to_int()
		elif argument == "--trace":
			trace = true
	if tick_rate not in [30, 60]:
		printerr("Use --ticks=30 ou --ticks=60.")
		quit(2)
		return
	Engine.physics_ticks_per_second = tick_rate
	print("Hz;H;W;dir;nominal;passou;t;dx;subida;descida;elevacao_maxima;vx_entrada;vx_saida;contato_topo;ar;intersecao;contatos_move_and_slide")
	if trace:
		print("trajetoria;Hz;H;W;dir;nominal;tick;X;Y;vx;chao;intersecao;contatos_move_and_slide")
	for height in MATRIX_HEIGHTS:
		for width in MATRIX_WIDTHS:
			for direction in [-1.0, 1.0]:
				for running in [false, true]:
					await _sample(height, width, direction, running)
	quit()

func _sample(height: float, width: float, direction: float, running: bool) -> void:
	await _new_stage()
	_solid(Rect2(-500, 0, 1000, 150))
	_solid(Rect2(0.0 if direction > 0.0 else -width, -height, width, height))
	await _spawn(Vector2(START_X * direction, 0))
	_press_direction(direction, running)

	var rate := Engine.physics_ticks_per_second
	var nominal_speed := 400 if running else 200
	var up := &"-"
	var down := &"-"
	var peak := 0.0
	var top_contact := false
	var airborne_animation := false
	var overlap := false
	var slide_contacts := 0
	var start_tick := -1
	var start_x := 0.0
	var entry_speed := 0.0
	var last_x := _player.position.x * direction
	var exit_speed := 0.0
	var crossed := false
	var tick := 0
	for sample in range(rate * 3):
		await physics_frame
		tick = sample
		var x := _player.position.x * direction
		exit_speed = (x - last_x) * rate
		if start_tick < 0 and x >= -50.0:
			start_tick = tick
			start_x = x
			entry_speed = exit_speed
		last_x = x
		var step := _player.traversal.active
		if step != null and step.height < 0.0:
			up = step.technique
		elif step != null:
			down = step.technique
		peak = maxf(peak, -_player.position.y)
		top_contact = top_contact or (x > 0.0 and x < width and _player.is_on_floor()
			and absf(_player.position.y + height) < 0.22)
		airborne_animation = airborne_animation or _player.current_state in ["jump_fall", "land"]
		var overlaps_now := _overlaps_solid()
		var contacts_now := _player.get_slide_collision_count()
		overlap = overlap or overlaps_now
		slide_contacts += contacts_now
		if trace:
			print("trajetoria;%d;%d;%d;%d;%d;%d;%.3f;%.3f;%.2f;%d;%d;%d" % [
				rate, height, width, direction, nominal_speed, tick, x, _player.position.y, exit_speed,
				int(_player.is_on_floor()), int(overlaps_now), contacts_now])
		if x >= width + EXIT_MARGIN and _player.is_on_floor() and absf(_player.position.y) < 0.22:
			crossed = true
			break

	var elapsed := float(tick - start_tick) / rate if start_tick >= 0 else -1.0
	var distance := last_x - start_x if start_tick >= 0 else -1.0
	print("%d;%d;%d;%d;%d;%d;%.4f;%.3f;%s;%s;%.3f;%.2f;%.2f;%d;%d;%d;%d" % [
		rate, height, width, direction, nominal_speed, int(crossed), elapsed, distance,
		up, down, peak, entry_speed, exit_speed, int(top_contact), int(airborne_animation),
		int(overlap), slide_contacts])
