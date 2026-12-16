extends SceneTree

## Com renderizador, também procura o céu de diagnóstico nas bordas da imagem.
const LAB := preload("res://tests/elyndor_terrain_lab_v03/elyndor_terrain_lab_v03.tscn")
const SPEEDS := [Vector2(0.2, 0.25), Vector2(0.35, 0.45), Vector2(0.55, 0.65), Vector2(0.8, 0.9)]
const SIZE := Vector2(4096, 2304)
var lab
var camera: Camera2D
var forest: Node2D
var failures := 0
var samples := 0


func _initialize() -> void:
	_run.call_deferred()


func check(ok: bool, message: String) -> void:
	if not ok:
		failures += 1
		printerr("FAIL ", message)


func key(code: Key) -> void:
	var event := InputEventKey.new()
	event.keycode = code
	event.pressed = true
	lab._unhandled_key_input(event)


func check_controls() -> void:
	key(KEY_H)
	key(KEY_F2)
	var panel: PanelContainer = lab.get_node("Interface/Floresta")
	check(panel.is_visible_in_tree(), "F2 com legendas ocultas")
	for i in SPEEDS.size():
		var layer := forest.get_child(i) as Parallax2D
		var chat := layer.get_node("CHAT") as Sprite2D
		var gemini := layer.get_node("GEMINI") as Sprite2D
		check(layer.scroll_scale == SPEEDS[i], layer.name + " velocidade")
		check(layer.repeat_size == Vector2(SIZE.x, 0), layer.name + " período")
		check(chat.is_visible_in_tree() and not gemini.visible, layer.name + " padrão")
		for sprite: Sprite2D in [chat, gemini]:
			check(sprite.scale.x == sprite.scale.y and
				(sprite.texture.get_size() * sprite.scale).is_equal_approx(SIZE), sprite.texture.resource_path)
		var row := panel.get_node("Controles/" + layer.name)
		var toggle := row.get_node("Ativa") as CheckBox
		var swap := row.get_node("Versao") as Button
		toggle.button_pressed = false
		swap.pressed.emit()
		check(not layer.visible and not chat.visible and gemini.visible, layer.name + " troca oculta")
		toggle.button_pressed = true
		check(gemini.is_visible_in_tree() and swap.text == "GEMINI", layer.name + " ativação")
		for other in forest.get_children():
			if other != layer:
				check(other.get_node("CHAT").is_visible_in_tree(), other.name + " independente")
		swap.pressed.emit()
		check(chat.visible and not gemini.visible and swap.text == "CHAT", layer.name + " retorno")
	key(KEY_F2)
	check(not panel.visible, "fechar F2")


func check_frame() -> void:
	var image := root.get_texture().get_image()
	var bottom := image.get_height() - 1
	for y in [0, bottom / 2, bottom]:
		for x in image.get_width():
			var pixel := image.get_pixel(x, y)
			if pixel.r > 0.9 and pixel.b > 0.9 and pixel.g < 0.1:
				check(false, "céu exposto em %s, zoom %s, pixel %s" % [
					camera.position, camera.zoom.x, Vector2i(x, y)])
				return


func sweep() -> void:
	for i in 18:
		var zoom := (225 + i * 25) / 1000.0
		check(is_equal_approx(camera.zoom.x, zoom), "zoom %s" % zoom)
		var half_view := root.get_visible_rect().size * 0.5 / camera.zoom
		var bounds: Rect2 = camera.level_bounds
		var begin := bounds.position + half_view
		var end := bounds.end - half_view
		# Percorrer os dois extremos e cruzar a emenda de cada plano no centro da tela.
		var points := [begin, Vector2(begin.x, end.y), end, Vector2(end.x, begin.y)]
		for layer: Parallax2D in forest.get_children():
			var x := (SIZE.x + layer.scroll_offset.x - 320 * (1 - layer.scroll_scale.x)) / layer.scroll_scale.x
			for delta in [-8, 0, 8]:
				points.append(Vector2(x + delta, -150 + delta))
		for point in points:
			camera.position = point
			camera.force_update_scroll()
			await process_frame
			for layer: Parallax2D in forest.get_children():
				var local_center := layer.to_local(camera.position)
				check(local_center.y >= half_view.y and local_center.y + half_view.y <= SIZE.y,
					layer.name + " cobertura vertical")
				var expected := camera.position * layer.scroll_scale + Vector2(320, 180) * (
					Vector2.ONE - layer.scroll_scale) - layer.scroll_offset
				var dx := wrapf(local_center.x - expected.x, -SIZE.x / 2, SIZE.x / 2)
				check(absf(dx) < 0.01 and absf(local_center.y - expected.y) < 0.01,
					layer.name + " deslocamento")
			if DisplayServer.get_name() != "headless":
				await RenderingServer.frame_post_draw
				check_frame()
			samples += 1
		key(KEY_PLUS)


func _run() -> void:
	lab = LAB.instantiate()
	root.add_child(lab)
	camera = lab.camera
	forest = lab.get_node("Ambiente/ENV-A")
	await process_frame
	check(forest.get_child_count() == 4, "quatro planos")
	check(forest.find_children("*", "CollisionObject2D").is_empty(), "sem colisões")
	check_controls()
	# Isolar o fundo apenas nesta instância de teste.
	lab.process_mode = Node.PROCESS_MODE_DISABLED
	for child in lab.get_children():
		if child != lab.get_node("Ambiente") and child != camera:
			child.hide()
	for child in forest.get_parent().get_children():
		if child != forest and child.name != "Ceu":
			child.hide()
	lab.get_node("Ambiente/Ceu").color = Color.MAGENTA
	for version in ["CHAT", "GEMINI"]:
		for layer in forest.get_children():
			layer.get_node("CHAT").visible = version == "CHAT"
			layer.get_node("GEMINI").visible = version == "GEMINI"
		for i in 18:
			key(KEY_MINUS)
		await sweep()
	print("ENV-A ", DisplayServer.get_name(), " · ", samples, " vistas · ", failures, " falhas")
	quit(1 if failures else 0)
