extends Node2D

## Tudo que compõe a pista é persistente. Os atalhos só atuam na sessão F6.
@onready var player := $Player
@onready var camera := $Camera2D
var guides := false


func _ready() -> void:
	$Ensaios.draw.connect(_draw_guides)
	for layer: Parallax2D in $"Ambiente/ENV-A".get_children():
		_add_forest_controls(layer)


func _add_forest_controls(layer: Parallax2D) -> void:
	var row := HBoxContainer.new()
	row.name = layer.name
	$Interface/Floresta/Controles.add_child(row)
	var enabled := CheckBox.new()
	enabled.name = "Ativa"
	enabled.text = layer.name
	enabled.tooltip_text = layer.editor_description
	enabled.focus_mode = Control.FOCUS_NONE
	enabled.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	enabled.add_theme_font_size_override("font_size", 12)
	enabled.button_pressed = layer.visible
	enabled.toggled.connect(layer.set_visible)
	row.add_child(enabled)

	var variant := Button.new()
	variant.name = "Versao"
	var chat := layer.get_node("CHAT") as Sprite2D
	var gemini := layer.get_node("GEMINI") as Sprite2D
	variant.custom_minimum_size.x = 82
	variant.focus_mode = Control.FOCUS_NONE
	variant.add_theme_font_size_override("font_size", 12)
	variant.tooltip_text = "Alternar CHAT e GEMINI"
	variant.text = "GEMINI" if gemini.visible else "CHAT"
	variant.pressed.connect(func():
		gemini.visible = not gemini.visible
		chat.visible = not gemini.visible
		variant.text = "GEMINI" if gemini.visible else "CHAT"
	)
	row.add_child(variant)


func _unhandled_key_input(event: InputEvent) -> void:
	if not event.is_pressed() or event.is_echo():
		return
	var key: Key = event.keycode
	if key >= KEY_0 and key <= KEY_9:
		var marker := get_node_or_null("Ensaios/P%d" % (key - KEY_1 + 1)) as Marker2D
		if marker != null and not player.health.is_dead() and player.traversal.active == null:
			player.global_position = marker.global_position
			player.velocity = Vector2.ZERO
			player.respawn_position = marker.global_position
			player.reset_physics_interpolation()
			camera.snap_to_target()
	elif key == KEY_H:
		$Ensaios.visible = not $Ensaios.visible
		$Interface/Ajuda.visible = $Ensaios.visible
		$Interface/Floresta.hide()
	elif key == KEY_F2:
		$Interface/Floresta.visible = not $Interface/Floresta.visible
	elif key == KEY_F3:
		guides = not guides
		$Ensaios.queue_redraw()
	elif key in [KEY_EQUAL, KEY_PLUS, KEY_KP_ADD, KEY_MINUS, KEY_KP_SUBTRACT]:
		var step := -0.025 if key in [KEY_MINUS, KEY_KP_SUBTRACT] else 0.025
		camera.zoom = Vector2.ONE * clampf(camera.zoom.x + step, 0.225, 0.65)


func _draw_guides() -> void:
	if not guides:
		return
	for shape in find_children("*", "CollisionPolygon2D", true, false):
		if shape.disabled:
			continue
		var points: PackedVector2Array = $Ensaios.global_transform.affine_inverse() * shape.global_transform * shape.polygon
		points.append(points[0])
		var color := Color.GOLD if shape.one_way_collision else Color.AQUAMARINE
		if shape.get_parent().is_in_group(&"terrain_traversal_hazard"):
			color = Color.TOMATO
		$Ensaios.draw_polyline(points, color, 4.0)
