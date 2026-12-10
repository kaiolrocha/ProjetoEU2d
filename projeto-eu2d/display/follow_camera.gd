extends Camera2D

@export var target: CharacterBody2D
@export var target_health: CombatHealth

@export_group("Framing")
## Anchor relative to the target's feet, in world units.
@export var framing_offset := Vector2(0, -120)
## Half width and half height, in world units.
@export var dead_zone_half_size := Vector2(360, 160)
## Playable view rectangle in world coordinates. Leave empty for an unbounded camera.
@export var level_bounds := Rect2()

@export_group("Follow")
@export_range(0.1, 30.0, 0.1) var horizontal_response := 11.0
@export_range(0.1, 30.0, 0.1) var vertical_response := 12.0


func _ready() -> void:
	if target_health != null:
		target_health.respawned.connect(snap_to_target)
	snap_to_target()


func _physics_process(delta: float) -> void:
	if not is_instance_valid(target):
		return

	var anchor := target.global_position + framing_offset
	var half_view := get_viewport_rect().size * 0.5 / zoom
	var half_zone := dead_zone_half_size.abs().min(half_view)
	var center := _clamp_center(global_position, half_view)
	# Follow only the distance past each edge, leaving the camera still inside the zone.
	var goal := _clamp_center(center.clamp(anchor - half_zone, anchor + half_zone), half_view)
	# During death, hold the horizontal framing and follow only significant falls.
	if is_instance_valid(target_health) and target_health.is_dead():
		goal.x = center.x

	global_position = Vector2(
		lerpf(center.x, goal.x, 1.0 - exp(-horizontal_response * delta)),
		lerpf(center.y, goal.y, 1.0 - exp(-vertical_response * delta))
	)


## Use after teleporting a target, including respawn or a future map transition.
func snap_to_target() -> void:
	if not is_instance_valid(target):
		return

	var half_view := get_viewport_rect().size * 0.5 / zoom
	global_position = _clamp_center(target.global_position + framing_offset, half_view)
	reset_physics_interpolation()
	force_update_scroll()


func _clamp_center(center: Vector2, half_view: Vector2) -> Vector2:
	if not level_bounds.has_area():
		return center

	var midpoint := level_bounds.get_center()
	# Center an axis if the map is smaller than the visible world on that axis.
	var travel := (level_bounds.size * 0.5 - half_view).max(Vector2.ZERO)
	return center.clamp(midpoint - travel, midpoint + travel)
