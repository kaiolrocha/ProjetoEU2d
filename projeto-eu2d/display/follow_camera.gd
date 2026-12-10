extends Camera2D

@export var target: CharacterBody2D
@export var target_health: CombatHealth

@export_group("Framing")
## Anchor relative to the target's feet, in world units.
@export var framing_offset := Vector2(0, -120)
## Half width and half height, in world units.
@export var dead_zone_half_size := Vector2(40, 56)
## Playable view rectangle in world coordinates. Leave empty for an unbounded camera.
@export var level_bounds := Rect2()

@export_group("Follow")
@export_range(0.1, 30.0, 0.1) var horizontal_response := 11.0
@export_range(0.1, 30.0, 0.1) var vertical_response := 8.0

@export_group("Look-ahead")
@export_range(0.0, 500.0, 1.0, "suffix:px") var look_ahead_distance := 160.0
@export_range(0.0, 200.0, 1.0, "suffix:px/s") var look_ahead_min_speed := 24.0
@export_range(1.0, 1000.0, 1.0, "suffix:px/s") var look_ahead_full_speed := 400.0
@export_range(0.1, 30.0, 0.1) var look_ahead_response := 5.0

var _follow_center := Vector2.ZERO
var _look_ahead := 0.0


func _ready() -> void:
	if target_health != null:
		target_health.respawned.connect(snap_to_target)
	snap_to_target()


func _physics_process(delta: float) -> void:
	if not is_instance_valid(target):
		return

	var anchor := target.global_position + framing_offset
	var half_view := get_viewport_rect().size * 0.5 / zoom
	var half_zone := dead_zone_half_size.abs()
	var goal := _clamp_center(_follow_center.clamp(anchor - half_zone, anchor + half_zone), half_view)
	# During death, hold the horizontal framing and follow only significant falls.
	if not is_instance_valid(target_health) or target_health.is_alive():
		_follow_center.x = lerpf(_follow_center.x, goal.x, 1.0 - exp(-horizontal_response * delta))
		var speed_x := target.get_real_velocity().x
		var full_speed := maxf(look_ahead_full_speed, look_ahead_min_speed + 1.0)
		var amount := clampf(inverse_lerp(look_ahead_min_speed, full_speed, absf(speed_x)), 0.0, 1.0)
		var look_goal := signf(speed_x) * amount * look_ahead_distance
		_look_ahead = lerpf(_look_ahead, look_goal, 1.0 - exp(-look_ahead_response * delta))

	_follow_center.y = lerpf(_follow_center.y, goal.y, 1.0 - exp(-vertical_response * delta))
	global_position = _clamp_center(_follow_center + Vector2(_look_ahead, 0.0), half_view)


## Use after teleporting a target, including respawn or a future map transition.
func snap_to_target() -> void:
	if not is_instance_valid(target):
		return

	_look_ahead = 0.0
	_follow_center = _clamp_center(target.global_position + framing_offset, get_viewport_rect().size * 0.5 / zoom)
	global_position = _follow_center
	reset_physics_interpolation()
	force_update_scroll()


func _clamp_center(center: Vector2, half_view: Vector2) -> Vector2:
	if not level_bounds.has_area():
		return center

	var midpoint := level_bounds.get_center()
	# Center an axis if the map is smaller than the visible world on that axis.
	var travel := (level_bounds.size * 0.5 - half_view).max(Vector2.ZERO)
	return center.clamp(midpoint - travel, midpoint + travel)
