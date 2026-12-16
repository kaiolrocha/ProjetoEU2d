extends Node2D

## Tudo que compõe a pista é persistente. Os atalhos só atuam na sessão F6.
@onready var player := $Player
@onready var camera := $Camera2D
var guides := false


func _ready() -> void:
	$Ensaios.draw.connect(_draw_guides)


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
		$Interface.visible = $Ensaios.visible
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
