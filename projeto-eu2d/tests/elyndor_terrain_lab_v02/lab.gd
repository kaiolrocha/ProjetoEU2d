extends "res://tests/elyndor_terrain_lab_v01/lab.gd"

const MODULE_PATH := "res://sprites/environment/ancient_forest/terrain_lab_v02/%s/%d/%s.png"
const MODES := [TEXTURE_FILTER_NEAREST, TEXTURE_FILTER_LINEAR,
	TEXTURE_FILTER_NEAREST_WITH_MIPMAPS, TEXTURE_FILTER_LINEAR_WITH_MIPMAPS]
const TITLES := ["Nearest", "Linear", "Nearest + mip", "Linear + mip"]
var span := 8
var density := 16
var corrected := true
var borders := false
var seams := false
var modules := {}
const PRESETS := [200, 225, 250, 275, 300, 325, 350, 500]
var slider := HSlider.new()
var zoom_label := Label.new()
var choices: Array[Button] = []
var heights := {}
var last_tick := 0
var frame_ms := 0.0
var stats := Label.new()
@onready var info: Label = $Interface/Panel/Info
@onready var actor: AnimatedSprite2D = $Player/AnimatedSprite2D


func _ready() -> void:
	sector = 4
	filtering = 0
	_build_controls()
	super._ready()


func _build_controls() -> void:
	var dock := PanelContainer.new()
	dock.name = "ZoomDock"
	$Interface.add_child(dock)
	dock.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
	dock.offset_left = 8
	dock.offset_right = -8
	dock.offset_top = -57
	dock.offset_bottom = -5
	var stack := VBoxContainer.new()
	dock.add_child(stack)
	var selection := HBoxContainer.new()
	stack.add_child(selection)
	for option in [[KEY_1, "1 · 16 px"], [KEY_2, "2 · 32 px"], [KEY_3, "3 · 64 px"],
			[KEY_7, "7 · 4×4"], [KEY_8, "8 · 8×8"]]:
		var button := _button(selection, option[1])
		button.pressed.connect(_select.bind(option[0]))
	zoom_label.add_theme_font_size_override("font_size", 12)
	zoom_label.custom_minimum_size.x = 85
	selection.add_child(zoom_label)
	slider.name = "Zoom"
	slider.focus_mode = Control.FOCUS_NONE
	slider.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	slider.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	# Integer thousandths avoid rounding drift during repeated adjustments.
	slider.min_value = 150
	slider.max_value = 500
	slider.step = 5
	slider.value = 225
	slider.value_changed.connect(_zoom_changed)
	selection.add_child(slider)
	var presets := HBoxContainer.new()
	stack.add_child(presets)
	for value in PRESETS:
		var button := _button(presets, "%.3f" % (value / 1000.0))
		button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		button.pressed.connect(_set_zoom.bind(value))
	stats.add_theme_font_size_override("font_size", 12)
	var lines := VBoxContainer.new()
	$Interface/Panel.add_child(lines)
	info.reparent(lines)
	lines.add_child(stats)


func _button(row: Control, caption: String) -> Button:
	var button := Button.new()
	button.text = caption
	button.focus_mode = Control.FOCUS_NONE
	button.add_theme_font_size_override("font_size", 12)
	row.add_child(button)
	choices.append(button)
	return button


func _set_zoom(value: int) -> void:
	slider.value = value


func _zoom_changed(value: float) -> void:
	camera.zoom = Vector2.ONE * (value / 1000.0)
	# A sudden 0.150 -> 0.500 jump can otherwise leave the player outside the view.
	# Preserve follow lag during movement unless the new framing would clip the sprite.
	var half_view := get_viewport_rect().size * 0.5 / camera.zoom
	var offset: Vector2 = $Player/CollisionShape2D.global_position - camera.global_position
	if $Player.velocity.is_zero_approx() or absf(offset.x) + 64 > half_view.x or absf(offset.y) + 100 > half_view.y:
		camera.snap_to_target()
	guides.queue_redraw()
	_highlight()


func _highlight() -> void:
	zoom_label.text = "  Zoom %.3f" % camera.zoom.x
	var active := [density == 16, density == 32, density == 64, span == 4, span == 8]
	for value in PRESETS:
		active.append(slider.value == value)
	for i in choices.size():
		choices[i].self_modulate = Color("87efd3") if active[i] else Color.WHITE


func _height(texture: Texture2D) -> int:
	if heights.has(texture):
		return heights[texture]
	var image := texture.get_image()
	if image.is_compressed():
		image.decompress()
	var rect := image.get_used_rect()
	var top := rect.position.y
	var bottom := rect.end.y - 1
	while top <= bottom and not _opaque_row(image, rect, top):
		top += 1
	while bottom >= top and not _opaque_row(image, rect, bottom):
		bottom -= 1
	heights[texture] = bottom - top + 1
	return heights[texture]


func _opaque_row(image: Image, rect: Rect2i, y: int) -> bool:
	for x in range(rect.position.x, rect.end.x):
		if image.get_pixel(x, y).a >= 0.5:
			return true
	return false


func _process(_delta: float) -> void:
	var now := Time.get_ticks_usec()
	if last_tick:
		frame_ms = (now - last_tick) / 1000.0
	last_tick = now
	if not $Interface.visible:
		return
	var view := get_viewport_rect().size / camera.zoom
	var px := get_viewport().get_screen_transform().get_scale().y * camera.zoom.y
	var texture := actor.sprite_frames.get_frame_texture(actor.animation, actor.frame)
	var height := _height(texture) * absf(actor.global_scale.y)
	stats.text = "  Zoom %.3f×   |   Vista %.1f × %.1f u   |   Herói %.1f px (%.1f%%)   |   %d FPS · %.2f ms  \n" % [
		camera.zoom.x, view.x, view.y, height * px, 100 * height / view.y,
		Engine.get_frames_per_second(), frame_ms]
	stats.text += "  Célula %.1f px   ·   4×4 %.1f px   ·   8×8 %.1f px   |   F filtro   T borda   Z alternar   ± zoom   H painel  " % [
		CELL * px, CELL * 4 * px, CELL * 8 * px]


func _unhandled_key_input(event: InputEvent) -> void:
	if not event.is_pressed():
		return
	var key: Key = event.keycode
	if event.physical_keycode in [KEY_1, KEY_2, KEY_3, KEY_4, KEY_7, KEY_8]:
		key = event.physical_keycode
	if key in [KEY_PLUS, KEY_EQUAL, KEY_KP_ADD, KEY_MINUS, KEY_KP_SUBTRACT]:
		slider.value += -5 if key in [KEY_MINUS, KEY_KP_SUBTRACT] else 5
	elif event.is_echo():
		return
	elif key == KEY_Z:
		_set_zoom(500 if slider.value < 400 else 225)
	elif key in [KEY_H, KEY_G, KEY_V, KEY_I, KEY_N]:
		if key == KEY_N:
			borders = false
			seams = false
		super._unhandled_key_input(event)
		return
	elif not _select(key):
		return
	get_viewport().set_input_as_handled()


func _select(key: Key) -> bool:
	match key:
		KEY_1, KEY_KP_1: density = 16
		KEY_2, KEY_KP_2: density = 32
		KEY_3, KEY_KP_3: density = 64
		KEY_4, KEY_KP_4, KEY_7, KEY_KP_7: span = 4
		KEY_8, KEY_KP_8: span = 8
		KEY_M: span = 12 - span
		KEY_F: filtering = (filtering + 1) % MODES.size()
		KEY_T: corrected = not corrected
		KEY_B: borders = not borders
		KEY_E: seams = not seams
		_: return false
	_refresh()
	return true


func _refresh() -> void:
	for piece in ["surface", "fill", "wall"]:
		modules[piece] = load(MODULE_PATH % ["fixed" if corrected else "raw", span * density, piece])
	terrain.texture_filter = MODES[filtering]
	terrain.queue_redraw()
	guides.queue_redraw()
	var flags := ""
	var guides_enabled := {"G": grid, "V": colliders, "I": labels, "B": borders, "E": seams}
	for key in guides_enabled:
		if guides_enabled[key]:
			flags += key
	_highlight()
	info.text = "  %d×%d · %d u | %d px/cél · %d px | %s | %s | %s  \n" % [
		span, span, span * CELL, density, span * density, TITLES[filtering],
		"corrigida" if corrected else "bruta", flags if flags else "normal"]
	info.text += "  G grade   V colisores   B módulos   I nomes   E juntas   N limpar   |   Matriz na reta inicial  "


# The control course keeps v01's backing. The matrix never hides gaps with a second layer.
func _backfill(start: Vector2i, width: int, block: int) -> void:
	if start.y != 0:
		super._backfill(start, width, block)


func _draw_modules() -> void:
	for x in range(0, 64, span):
		for y in range(0, DEPTH, span):
			var piece := "surface" if y == 0 else ("wall" if x == 0 else "fill")
			var pos := Vector2(x, y) * CELL - Vector2(0, 2 * span)
			terrain.draw_texture_rect(modules[piece], Rect2(pos, Vector2.ONE * span * CELL), false)


func _draw_guides() -> void:
	var line := 1.0 / camera.zoom.x
	if grid:
		for x in 129:
			guides.draw_line(Vector2(x, -32) * CELL, Vector2(x, DEPTH) * CELL, Color(1,1,1,0.35), line)
		for y in range(-32, DEPTH + 1):
			guides.draw_line(Vector2(0, y) * CELL, Vector2(128, y) * CELL, Color(1,1,1,0.35), line)
	if colliders:
		for body in $Geometry.get_children():
			var rect := Rect2(body.position - body.shape.size / 2, body.shape.size)
			guides.draw_rect(rect, Color.YELLOW if body.one_way_collision else Color.CYAN, false, 2 * line)
	var offset := Vector2(0, -2 * span)
	for x in range(0, 64, span):
		if borders:
			for y in range(0, DEPTH, span):
				var rect := Rect2(Vector2(x, y) * CELL + offset, Vector2.ONE * span * CELL)
				guides.draw_rect(rect, Color(1, 0.7, 0.25, 0.7), false, line)
		if seams:
			for y in range(0, DEPTH, span):
				var point := Vector2(x, y) * CELL + offset
				guides.draw_line(point - Vector2(0, 12 * line), point, Color.MAGENTA, 2 * line)
	if labels:
		for x in range(0, 64, 16):
			_tag(Vector2(x + 1, -2), "surface")
			_tag(Vector2(x + span + 1, span + 2), "fill")
		_tag(Vector2(0, span + 2), "wall")
		_tag(Vector2(65, -7), "v01 · 16 px/cél")
