extends CharacterBody2D

const PlayerController = preload("res://player.gd")

enum State { IDLE, CRAWL_START, CRAWL, CRAWL_FAST, CRAWL_STOP }

const ANIMATIONS: Array[StringName] = [&"idle", &"crawl_start", &"crawl", &"crawl_fast", &"crawl_stop"]
const GROUND_REACH := 164.0
const SENSOR_BUFFER := 6.0

@export_group("Movement")
@export_range(1.0, 500.0, 1.0, "suffix:px/s") var patrol_speed := 24.0
@export_range(1.0, 500.0, 1.0, "suffix:px/s") var chase_speed := 34.0
@export_range(1.0, 3000.0, 1.0, "suffix:px/s²") var acceleration := 74.0
@export_range(1.0, 3000.0, 1.0, "suffix:px/s²") var deceleration := 74.0
@export_range(0.0, 10.0, 0.05, "suffix:s") var idle_duration := 0.75
@export var start_facing_left := false

@export_group("Territory")
@export_range(0.0, 1000.0, 1.0, "suffix:px") var patrol_range := 110.0
@export_range(1.0, 1500.0, 1.0, "suffix:px") var territory_radius := 216.0

@export_group("Detection")
@export_range(1.0, 1000.0, 1.0, "suffix:px") var detection_range := 400.0
@export_range(1.0, 1500.0, 1.0, "suffix:px") var lose_target_range := 480.0
@export_range(1.0, 500.0, 1.0, "suffix:px") var approach_distance := 228.0
@export_range(0.0, 200.0, 1.0, "suffix:px") var approach_hysteresis := 28.0
@export_range(1.0, 100.0, 1.0, "suffix:px") var target_height_tolerance := 34.0

@export_group("Presentation")
@export_range(0.5, 1.5, 0.01) var visual_scale := 1.0
@export var show_debug := false

@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var detection_area: Area2D = $DetectionArea
@onready var ground_check: RayCast2D = $GroundCheck
@onready var ledge_check: RayCast2D = $LedgeCheck
@onready var debug_label: Label = $Debug

var state := State.IDLE
var facing := 1.0
var desired_speed := 0.0

var _home_x := 0.0
var _patrol_direction := 1.0
var _idle_remaining := 0.0
var _animation_finished := false
var _target: PlayerController
var _holding_near_target := false
var _wall_ahead := false
var _ledge_ahead := false
var _wall_probe_length := 0.0
var _wall_probe_direction := 1.0


func _ready() -> void:
	_home_x = global_position.x
	_patrol_direction = -1.0 if start_facing_left else 1.0
	_face(_patrol_direction)
	_idle_remaining = idle_duration
	var detection_circle: CircleShape2D = $DetectionArea/CollisionShape2D.shape
	detection_circle.radius = maxf(detection_range, lose_target_range)
	sprite.scale = Vector2.ONE * visual_scale
	sprite.animation_finished.connect(_on_animation_finished)
	sprite.play(&"idle")
	debug_label.visible = show_debug


func _physics_process(delta: float) -> void:
	_update_target()
	_update_motion(delta)
	if not is_on_floor():
		velocity += get_gravity() * delta
	move_and_slide()
	debug_label.visible = show_debug
	if show_debug:
		_update_debug()


func _update_motion(delta: float) -> void:
	desired_speed = 0.0
	if state == State.CRAWL_STOP:
		_scan_ahead(facing, _lookahead(delta))
		_brake(delta)
		return

	var pursuing := is_instance_valid(_target)
	var direction := _patrol_direction
	var room: float
	if pursuing:
		var offset := _target.global_position.x - global_position.x
		var threshold := approach_distance + (approach_hysteresis if _holding_near_target else 0.0)
		_holding_near_target = absf(offset) <= threshold
		direction = signf(offset) if not _holding_near_target else facing
		room = 0.0 if _holding_near_target else absf(offset) - approach_distance
		room = minf(room, _remaining_distance(direction, territory_radius))
	else:
		var range_limit := minf(patrol_range, territory_radius)
		if state == State.IDLE and absf(global_position.x - _home_x) > range_limit:
			_patrol_direction = signf(_home_x - global_position.x)
		direction = _patrol_direction
		room = _remaining_distance(direction, range_limit)

	var lookahead := _lookahead(delta)
	_scan_ahead(direction, lookahead)
	var blocked := _wall_ahead or _ledge_ahead or room <= lookahead
	if pursuing and absf(_target.global_position.x - global_position.x) <= approach_distance + lookahead:
		_holding_near_target = true

	if state == State.IDLE:
		_idle_remaining = maxf(0.0, _idle_remaining - delta)
		if not is_on_floor() or (not pursuing and _idle_remaining > 0.0):
			return
		if blocked:
			if not pursuing and patrol_range > 0.0:
				_patrol_direction = -direction
				_idle_remaining = idle_duration
			return
		# Provisional turn. The previous stop is complete and horizontal speed is zero.
		_face(direction)
		_set_state(State.CRAWL_START)

	if not is_on_floor() or blocked or direction != facing:
		if not pursuing and blocked:
			_patrol_direction = -direction
		# Finish the start clip even if its movement has to brake early.
		if state != State.CRAWL_START or _animation_finished:
			_set_state(State.CRAWL_STOP)
		_brake(delta)
		return

	desired_speed = facing * (maxf(chase_speed, patrol_speed) if pursuing else patrol_speed)
	var rate := acceleration if absf(desired_speed) > absf(velocity.x) else deceleration
	velocity.x = move_toward(velocity.x, desired_speed, rate * delta)
	# Never take a step beyond the hard floor check or the current movement limit.
	if not _has_leading_support(facing, absf(velocity.x) * delta):
		velocity.x = 0.0
	else:
		velocity.x = facing * minf(absf(velocity.x), room / delta)
	if state != State.CRAWL_START or _animation_finished:
		_set_state(State.CRAWL_FAST if pursuing else State.CRAWL)


func _brake(delta: float) -> void:
	velocity.x = move_toward(velocity.x, 0.0, deceleration * delta)
	var step := absf(velocity.x) * delta
	if step > 0.0:
		if (not is_on_floor()
				or not _has_leading_support(facing, step)
				or test_move(global_transform, Vector2(facing * step, 0.0))):
			velocity.x = 0.0

	if state == State.CRAWL_STOP and _animation_finished and is_zero_approx(velocity.x) and is_on_floor():
		_set_state(State.IDLE)
		_idle_remaining = idle_duration


func _remaining_distance(direction: float, radius: float) -> float:
	return radius - (global_position.x - _home_x) * direction


func _lookahead(delta: float) -> float:
	return velocity.x * velocity.x / (2.0 * deceleration) + absf(velocity.x) * delta + SENSOR_BUFFER


func _scan_ahead(direction: float, distance: float) -> void:
	_wall_probe_length = distance
	_wall_probe_direction = direction
	_wall_ahead = distance > 0.0 and test_move(global_transform, Vector2(direction * distance, 0.0))
	_ledge_ahead = not _has_leading_support(direction, distance)


func _has_leading_support(direction: float, distance: float) -> bool:
	ledge_check.position.x = direction * (GROUND_REACH + distance)
	ledge_check.force_raycast_update()
	return ledge_check.is_colliding() and ledge_check.get_collision_normal().y < -0.65


func _update_target() -> void:
	if is_instance_valid(_target) and _can_track(_target, maxf(lose_target_range, detection_range)):
		return

	_target = null
	_holding_near_target = false
	var nearest := detection_range
	for area in detection_area.get_overlapping_areas():
		var player := area.get_parent() as PlayerController
		if player != null and _can_track(player, nearest):
			_target = player
			nearest = global_position.distance_to(player.global_position)


func _can_track(player: PlayerController, distance: float) -> bool:
	if not player.health.is_alive() or absf(player.global_position.y - global_position.y) > target_height_tolerance:
		return false
	if global_position.distance_squared_to(player.global_position) > distance * distance:
		return false
	var from := global_position + Vector2(0.0, -26.0)
	var to := player.global_position + Vector2(0.0, -26.0)
	if from.is_equal_approx(to):
		return true
	var query := PhysicsRayQueryParameters2D.create(from, to, collision_mask, [get_rid(), player.get_rid()])
	return get_world_2d().direct_space_state.intersect_ray(query).is_empty()


func _face(direction: float) -> void:
	facing = direction
	sprite.flip_h = facing < 0.0
	ledge_check.position.x = facing * GROUND_REACH


func _set_state(next: State) -> void:
	if state == next:
		return
	var keep_phase := (state == State.CRAWL or state == State.CRAWL_FAST) and (next == State.CRAWL or next == State.CRAWL_FAST)
	var previous_frame := sprite.frame
	var previous_progress := sprite.frame_progress
	state = next
	_animation_finished = false
	sprite.play(ANIMATIONS[state])
	if keep_phase:
		sprite.set_frame_and_progress(previous_frame, previous_progress)


func _on_animation_finished() -> void:
	# The physics tick consumes the completion only for the currently active clip.
	if state in [State.CRAWL_START, State.CRAWL_STOP] and sprite.animation == ANIMATIONS[state]:
		_animation_finished = true


func _update_debug() -> void:
	debug_label.text = "%s / %s %d\nDir %+.0f | VX %.1f / %.1f\nAlvo %s | Piso %s | Parede %s | Borda %s" % [
		State.keys()[state], sprite.animation, sprite.frame + 1, facing, velocity.x, desired_speed,
		is_instance_valid(_target), ground_check.is_colliding(), _wall_ahead, _ledge_ahead,
	]
	queue_redraw()


func _draw() -> void:
	if not show_debug or not is_node_ready():
		return
	draw_line(ground_check.position, ground_check.position + ground_check.target_position, Color.GREEN, 2.0)
	var ledge_origin := Vector2(_wall_probe_direction * (GROUND_REACH + _wall_probe_length), ledge_check.position.y)
	draw_line(ledge_origin, ledge_origin + ledge_check.target_position, Color.YELLOW, 2.0)
	var wall_origin := Vector2(_wall_probe_direction * 136.0, -29.0)
	draw_line(wall_origin, wall_origin + Vector2(_wall_probe_direction * _wall_probe_length, 0.0), Color.RED, 2.0)
	draw_arc(Vector2.ZERO, detection_range, 0.0, TAU, 64, Color.CYAN, 1.0)
