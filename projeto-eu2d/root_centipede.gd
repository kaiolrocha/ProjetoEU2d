extends CharacterBody2D

const PlayerController = preload("res://player.gd")

enum State {
	IDLE, CRAWL_START, CRAWL, CRAWL_FAST, CRAWL_STOP, TURN,
	ATTACK_TELEGRAPH, ATTACK_BITE, ATTACK_RECOVERY, HURT, DEATH, DEATH_IDLE,
}

const ANIMATIONS: Array[StringName] = [
	&"idle", &"crawl_start", &"crawl", &"crawl_fast", &"crawl_stop", &"turn",
	&"attack_telegraph", &"attack_bite", &"attack_recovery", &"hurt", &"death", &"death_idle",
]
const GROUND_REACH := 164.0
const SENSOR_BUFFER := 6.0
const FACING_DEAD_ZONE := 12.0
const TURN_REVERSED_FRAME := 4
const BITE_FIRST_ACTIVE_FRAME := 5
const BITE_CENTERS := [Vector2(141, -79), Vector2(143, -57), Vector2(143, -64)]
const HEAD_POSES := {
	&"turn": [Vector2(133, -55), Vector2(128, -48), Vector2(84, -49), Vector2(46, -40),
		Vector2(-98, -83), Vector2(-103, -82), Vector2(-114, -85), Vector2(-118, -91),
		Vector2(-124, -49), Vector2(-128, -52), Vector2(-132, -57), Vector2(-133, -55)],
	&"attack_telegraph": [Vector2(129, -58), Vector2(129, -72), Vector2(128, -91), Vector2(127, -93),
		Vector2(127, -112), Vector2(113, -124), Vector2(112, -124), Vector2(105, -119),
		Vector2(105, -121), Vector2(102, -124), Vector2(102, -129), Vector2(96, -139)],
	&"attack_bite": [Vector2(126, -143), Vector2(124, -141), Vector2(126, -117), Vector2(133, -105),
		Vector2(135, -101), Vector2(136, -94), Vector2(134, -70), Vector2(134, -72),
		Vector2(134, -69), Vector2(135, -74), Vector2(135, -74), Vector2(134, -71),
		Vector2(135, -88), Vector2(135, -74), Vector2(134, -65), Vector2(133, -63)],
	&"attack_recovery": [Vector2(132, -81), Vector2(132, -72), Vector2(132, -70), Vector2(132, -70),
		Vector2(131, -61), Vector2(131, -59)],
	&"hurt": [Vector2(132, -103), Vector2(130, -100), Vector2(133, -88), Vector2(133, -65)],
}
# Swept silhouette of preparation and bite, measured above the floor pivot.
const ATTACK_CLEARANCE := [
	Rect2(-218, -112, 444, 68),
	Rect2(23, -181, 193, 76),
]

@export_group("Movement")
@export_range(1.0, 500.0, 1.0, "suffix:px/s") var patrol_speed := 26.0
@export_range(1.0, 500.0, 1.0, "suffix:px/s") var chase_speed := 48.0
@export_range(1.0, 3000.0, 1.0, "suffix:px/s²") var acceleration := 96.0
@export_range(1.0, 3000.0, 1.0, "suffix:px/s²") var deceleration := 96.0
@export_range(0.0, 10.0, 0.05, "suffix:s") var idle_duration := 0.75
@export var start_facing_left := false

@export_group("Health")
@export_range(1, 1000, 1, "or_greater", "suffix:HP") var max_health := 60
@export_range(0.0, 5.0, 0.01, "suffix:s") var damage_invulnerability := 0.45
@export_range(0.05, 5.0, 0.01, "suffix:s") var hitstun := 0.30
@export_range(0.0, 500.0, 1.0, "suffix:px/s") var received_knockback := 135.0
@export_range(0.0, 1.0, 0.05) var knockback_resistance := 0.45
@export_range(1.0, 3000.0, 1.0, "suffix:px/s²") var knockback_deceleration := 720.0

@export_group("Attack")
@export_range(1, 1000, 1, "or_greater", "suffix:HP") var bite_damage := 18
@export_range(1.0, 500.0, 1.0, "suffix:px") var attack_range := 206.0
@export_range(0.0, 100.0, 1.0, "suffix:px") var attack_height_tolerance := 24.0
@export_range(0.0, 10.0, 0.05, "suffix:s") var attack_cooldown := 0.85
@export_range(0.0, 500.0, 1.0, "suffix:px/s") var applied_knockback := 162.0
@export_range(0.0, 160.0, 1.0, "suffix:px") var bite_distance := 40.0
@export_range(0.0, 500.0, 1.0, "suffix:px/s") var bite_speed := 132.0
@export_range(0.0, 1.0, 0.01, "suffix:s") var bite_impulse_duration := 0.22
@export_range(1.0, 3000.0, 1.0, "suffix:px/s²") var bite_deceleration := 800.0

@export_group("Territory")
@export_range(0.0, 1000.0, 1.0, "suffix:px") var patrol_range := 110.0
@export_range(1.0, 1500.0, 1.0, "suffix:px") var territory_radius := 216.0

@export_group("Detection")
@export_range(1.0, 1000.0, 1.0, "suffix:px") var detection_range := 400.0
@export_range(1.0, 1500.0, 1.0, "suffix:px") var lose_target_range := 480.0
@export_range(1.0, 500.0, 1.0, "suffix:px") var approach_distance := 188.0
@export_range(0.0, 200.0, 1.0, "suffix:px") var approach_hysteresis := 28.0
@export_range(1.0, 100.0, 1.0, "suffix:px") var target_height_tolerance := 34.0

@export_group("Presentation")
@export_range(0.5, 1.5, 0.01) var visual_scale := 1.0
@export var show_debug := false

@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var health: CombatHealth = $Health
@onready var hurtbox: CombatHurtbox = $Hurtbox
@onready var head_shape: CollisionShape2D = $Hurtbox/Head
@onready var attack_hitbox: Area2D = $AttackHitbox
@onready var attack_shape: CollisionShape2D = $AttackHitbox/CollisionShape2D
@onready var detection_area: Area2D = $DetectionArea
@onready var ground_check: RayCast2D = $GroundCheck
@onready var ledge_check: RayCast2D = $LedgeCheck
@onready var debug_label: Label = $Debug

var state := State.IDLE
var previous_state := State.IDLE
var facing := 1.0
var desired_speed := 0.0
var attack_active := false
var cooldown_remaining := 0.0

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
var _recovery_owed := false
var _bite_elapsed := 0.0
var _bite_remaining := 0.0
var _bite_fps := 32.0
var _bite_frame_count := 16
var _hit_targets: Dictionary[int, bool] = {}
var _offense_query := PhysicsShapeQueryParameters2D.new()
var _clearance_query := PhysicsShapeQueryParameters2D.new()
var _clearance_rectangle := RectangleShape2D.new()


func _enter_tree() -> void:
	var component: CombatHealth = $Health
	component.max_hp = max_health
	component.initial_hp = max_health
	component.damage_invulnerability = damage_invulnerability


func _ready() -> void:
	_home_x = global_position.x
	_patrol_direction = -1.0 if start_facing_left else 1.0
	_face(_patrol_direction)
	_idle_remaining = idle_duration
	var detection_circle: CircleShape2D = $DetectionArea/CollisionShape2D.shape
	detection_circle.radius = maxf(detection_range, lose_target_range)
	sprite.scale = Vector2.ONE * visual_scale
	_bite_fps = sprite.sprite_frames.get_animation_speed(&"attack_bite")
	_bite_frame_count = sprite.sprite_frames.get_frame_count(&"attack_bite")
	attack_shape.shape = attack_shape.shape.duplicate()
	(attack_shape.shape as RectangleShape2D).size *= visual_scale
	_offense_query.shape = attack_shape.shape
	_offense_query.collision_mask = attack_hitbox.collision_mask
	_offense_query.collide_with_bodies = false
	_offense_query.collide_with_areas = true
	_offense_query.exclude = [hurtbox.get_rid()]
	_clearance_query.shape = _clearance_rectangle
	_clearance_query.collision_mask = collision_mask
	health.damage_received.connect(_on_damage_received)
	health.died.connect(_on_died)
	sprite.frame_changed.connect(_sync_head)
	sprite.animation_finished.connect(_on_animation_finished)
	sprite.play(&"idle")
	_sync_head()
	debug_label.visible = show_debug


func _physics_process(delta: float) -> void:
	if state < State.DEATH:
		cooldown_remaining = maxf(0.0, cooldown_remaining - delta)
	if state <= State.CRAWL_STOP:
		_update_target()
		_update_motion(delta)
	else:
		_update_action(delta)
	var bite_start := global_position
	var bite_previous_time := _bite_elapsed
	if not is_on_floor():
		velocity += get_gravity() * delta
	move_and_slide()
	if state == State.ATTACK_BITE:
		_bite_remaining = maxf(0.0, _bite_remaining - absf(global_position.x - bite_start.x))
		_advance_bite(delta, bite_start, bite_previous_time)
	if state == State.DEATH_IDLE and _animation_finished and is_on_floor():
		velocity = Vector2.ZERO
		$CollisionShape2D.set_deferred("disabled", true)
		set_physics_process(false)
	if debug_label.visible != show_debug:
		debug_label.visible = show_debug
		queue_redraw()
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
		direction = _target_facing()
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
	if pursuing and direction == facing and absf(_target.global_position.x - global_position.x) <= approach_distance + lookahead:
		_holding_near_target = true

	if state == State.IDLE:
		_idle_remaining = maxf(0.0, _idle_remaining - delta)
		if not is_on_floor() or (not pursuing and _idle_remaining > 0.0):
			return
		if direction != facing and (pursuing or not blocked):
			_set_state(State.TURN)
			return
		if pursuing and _can_begin_attack():
			_set_state(State.ATTACK_TELEGRAPH)
			return
		if blocked:
			if not pursuing and patrol_range > 0.0:
				_patrol_direction = -direction
				_idle_remaining = idle_duration
			return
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
		var direction := _target_facing() if is_instance_valid(_target) else _patrol_direction
		if direction != facing:
			_set_state(State.TURN)
		else:
			_enter_idle()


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
	return _has_clear_path(from, to, player)


func _has_clear_path(from: Vector2, to: Vector2, player: PlayerController) -> bool:
	if from.is_equal_approx(to):
		return true
	var query := PhysicsRayQueryParameters2D.create(from, to, collision_mask, [get_rid(), player.get_rid()])
	query.hit_from_inside = true
	return get_world_2d().direct_space_state.intersect_ray(query).is_empty()


func _target_facing() -> float:
	var offset := _target.global_position.x - global_position.x
	return signf(offset) if absf(offset) > FACING_DEAD_ZONE else facing


func _can_begin_attack() -> bool:
	if not is_on_floor() or cooldown_remaining > 0.0 or not is_instance_valid(_target):
		return false
	var offset := _target.global_position - global_position
	var distance := offset.x * facing
	return (
		distance >= 108.0 * visual_scale and distance <= attack_range
		and absf(offset.y) <= attack_height_tolerance and _has_leading_support(facing, 0.0)
		and _has_attack_clearance(0.0, _target)
	)


func _has_attack_clearance(step: float, player: PlayerController = null) -> bool:
	var excluded: Array[RID] = [get_rid()]
	if is_instance_valid(player):
		excluded.append(player.get_rid())
	_clearance_query.exclude = excluded
	var space := get_world_2d().direct_space_state
	for bounds: Rect2 in ATTACK_CLEARANCE:
		var center := bounds.get_center() * visual_scale
		center.x = (center.x + step) * facing
		_clearance_rectangle.size = bounds.size * visual_scale
		_clearance_query.transform = Transform2D(0.0, to_global(center))
		if not space.intersect_shape(_clearance_query, 1).is_empty():
			return false
	return true


func _update_action(delta: float) -> void:
	desired_speed = 0.0
	match state:
		State.TURN:
			if _animation_finished:
				_face(-facing)
				_enter_idle()
		State.ATTACK_TELEGRAPH:
			if _animation_finished:
				# A committed attack keeps its direction even if the target retreats.
				if is_on_floor() and _has_leading_support(facing, 0.0) and _has_attack_clearance(0.0, _target):
					_set_state(State.ATTACK_BITE)
				else:
					_set_state(State.ATTACK_RECOVERY)
		State.ATTACK_BITE:
			_step_bite(delta)
		State.ATTACK_RECOVERY:
			_step_reaction(delta, bite_deceleration)
			if _animation_finished and is_zero_approx(velocity.x):
				_recovery_owed = false
				cooldown_remaining = attack_cooldown
				_enter_idle()
		State.HURT:
			_step_reaction(delta, knockback_deceleration)
			if _animation_finished:
				if _recovery_owed:
					_set_state(State.ATTACK_RECOVERY)
				else:
					_enter_idle()
		State.DEATH:
			if _animation_finished:
				_set_state(State.DEATH_IDLE)


func _step_bite(delta: float) -> void:
	var speed := bite_speed
	if _bite_elapsed >= bite_impulse_duration:
		speed = move_toward(absf(velocity.x), 0.0, bite_deceleration * delta)
	var step := minf(speed * delta, minf(_bite_remaining, _remaining_distance(facing, territory_radius)))
	velocity.x = 0.0
	if (step > 0.0 and is_on_floor() and _has_leading_support(facing, step)
			and not test_move(global_transform, Vector2(facing * step, 0.0))
			and _has_attack_clearance(step, _target)):
		velocity.x = facing * step / delta


func _advance_bite(delta: float, start_position: Vector2, start_time: float) -> void:
	var end_time := minf(start_time + delta, _bite_frame_count / _bite_fps)
	_bite_elapsed = end_time
	# Intersect the entire physics interval with every active pose. A slow
	# physics tick can cross all three poses without displaying each of them.
	if is_on_floor():
		for index in BITE_CENTERS.size():
			var frame := index + BITE_FIRST_ACTIVE_FRAME
			var begin := maxf(start_time, frame / _bite_fps)
			var end := minf(end_time, (frame + 1) / _bite_fps)
			if begin < end:
				var sample := lerpf(begin, end, 0.5)
				var origin := start_position.lerp(global_position, (sample - start_time) / delta)
				sprite.set_frame_and_progress(frame, sample * _bite_fps - frame)
				attack_shape.position = _oriented_point(BITE_CENTERS[index])
				_set_attack_active(true)
				_hit_with_bite(BITE_CENTERS[index], origin)
				if state != State.ATTACK_BITE:
					return
	var frame_time := end_time * _bite_fps
	var current_frame := mini(floori(frame_time), _bite_frame_count - 1)
	sprite.set_frame_and_progress(current_frame, minf(frame_time - current_frame, 1.0))
	var active := (
		is_on_floor() and current_frame >= BITE_FIRST_ACTIVE_FRAME
		and current_frame < BITE_FIRST_ACTIVE_FRAME + BITE_CENTERS.size()
	)
	if active:
		attack_shape.position = _oriented_point(BITE_CENTERS[current_frame - BITE_FIRST_ACTIVE_FRAME])
	_set_attack_active(active)
	if frame_time >= _bite_frame_count:
		_set_state(State.ATTACK_RECOVERY)


func _hit_with_bite(center: Vector2, origin: Vector2) -> void:
	_offense_query.transform = Transform2D(0.0, origin + _oriented_point(center))
	for overlap: Dictionary in get_world_2d().direct_space_state.intersect_shape(_offense_query):
		var receiver := overlap.collider as CombatHurtbox
		if receiver == null:
			continue
		var player := receiver.get_parent() as PlayerController
		if player == null or not player.health.is_alive() or _hit_targets.has(player.get_instance_id()):
			continue
		var height := _offense_query.transform.origin.y
		if not _has_clear_path(Vector2(origin.x, height), Vector2(player.global_position.x, height), player):
			continue
		_hit_targets[player.get_instance_id()] = true
		receiver.take_damage(DamageHit.new(
			bite_damage, origin, Vector2(facing, 0.0), Vector2(applied_knockback, 0.0), self))
		if state != State.ATTACK_BITE:
			return


func _step_reaction(delta: float, rate: float) -> void:
	velocity.x = move_toward(velocity.x, 0.0, rate * delta)
	var step := absf(velocity.x) * delta
	if is_on_floor() and step > 0.0 and not _has_leading_support(signf(velocity.x), step):
		velocity.x = 0.0


func _on_damage_received(hit: DamageHit, _amount: int) -> void:
	if health.is_dead() or state >= State.DEATH or state == State.HURT:
		return
	if state == State.ATTACK_TELEGRAPH or state == State.ATTACK_BITE or state == State.ATTACK_RECOVERY:
		cooldown_remaining = attack_cooldown
	_resolve_interrupted_turn()
	var direction := hit.horizontal_direction(global_position)
	var speed := minf(absf(hit.knockback.x), received_knockback) if is_finite(hit.knockback.x) else received_knockback
	velocity.x = (direction if direction != 0.0 else -facing) * speed * (1.0 - knockback_resistance)
	if is_finite(hit.knockback.y):
		velocity.y += hit.knockback.y * (1.0 - knockback_resistance)
	_set_state(State.HURT)


func _on_died(_hit: DamageHit) -> void:
	if state >= State.DEATH:
		return
	_resolve_interrupted_turn()
	_target = null
	_recovery_owed = false
	velocity.x = 0.0
	_set_state(State.DEATH)
	hurtbox.set_receiving_damage(false)
	$Hurtbox/Torso.set_deferred("disabled", true)
	head_shape.set_deferred("disabled", true)
	detection_area.set_deferred("monitoring", false)
	health.set_physics_process(false)


func _resolve_interrupted_turn() -> void:
	if state == State.TURN and sprite.frame >= TURN_REVERSED_FRAME:
		_face(-facing)


func _oriented_point(point: Vector2) -> Vector2:
	return Vector2(point.x * facing, point.y) * visual_scale


func _sync_head() -> void:
	if state >= State.DEATH:
		return
	var poses: Array = HEAD_POSES.get(sprite.animation, [])
	var center: Vector2 = poses[sprite.frame] if sprite.frame < poses.size() else Vector2(133, -55)
	var offset := _oriented_point(center)
	if head_shape.position != offset:
		head_shape.set_deferred("position", offset)


func _set_attack_active(active: bool) -> void:
	if attack_active != active:
		attack_active = active
		attack_shape.set_deferred("disabled", not active)


func _face(direction: float) -> void:
	facing = direction
	sprite.flip_h = facing < 0.0
	ledge_check.position.x = facing * GROUND_REACH


func _enter_idle() -> void:
	velocity.x = 0.0
	_idle_remaining = idle_duration
	_set_state(State.IDLE)


func _set_state(next: State) -> void:
	if state == next or state == State.DEATH_IDLE or (state == State.DEATH and next != State.DEATH_IDLE):
		return
	var keep_phase := (state == State.CRAWL or state == State.CRAWL_FAST) and (next == State.CRAWL or next == State.CRAWL_FAST)
	var phase := 0.0
	if keep_phase:
		var previous_count := sprite.sprite_frames.get_frame_count(ANIMATIONS[state])
		phase = fposmod((sprite.frame + sprite.frame_progress) / previous_count, 1.0)
	previous_state = state
	state = next
	_animation_finished = false
	_set_attack_active(false)
	var animation := ANIMATIONS[state]
	var canvas := sprite.sprite_frames.get_frame_texture(animation, 0).get_size()
	sprite.offset.y = 32.0 - canvas.y * 0.5
	var speed := 1.0
	if state == State.HURT:
		speed = sprite.sprite_frames.get_frame_count(animation) / (sprite.sprite_frames.get_animation_speed(animation) * hitstun)
	sprite.play(animation, speed)
	if state == State.ATTACK_BITE:
		_recovery_owed = true
		_bite_elapsed = 0.0
		_bite_remaining = bite_distance
		_hit_targets.clear()
		sprite.pause()
	if keep_phase:
		var frame_in_cycle := phase * sprite.sprite_frames.get_frame_count(animation)
		var frame := floori(frame_in_cycle)
		sprite.set_frame_and_progress(frame, frame_in_cycle - frame)
	_sync_head()


func _on_animation_finished() -> void:
	# The physics tick consumes the completion only for the currently active clip.
	if state != State.ATTACK_BITE and sprite.animation == ANIMATIONS[state]:
		_animation_finished = true


func _update_debug() -> void:
	var tracking := is_instance_valid(_target)
	var distance := global_position.distance_to(_target.global_position) if tracking else -1.0
	var clearance := state < State.DEATH and _has_attack_clearance(0.0, _target)
	if state > State.CRAWL_STOP and state < State.DEATH:
		_scan_ahead(facing, _lookahead(get_physics_process_delta_time()))
	debug_label.text = (
		"%s ← %s | %s %d\nDir %+.0f | Espelho %s | VX %.1f / %.1f\n"
		+ "Vida %d/%d | Invuln. %s | Hurtbox %s\n"
		+ "Alvo %s (%.1f u) | Bote disponível %s | Intervalo %.2f s\n"
		+ "Janela %s | Atingidos %s | Folga %s\nPiso %s | Parede %s | Borda %s"
	) % [
		State.keys()[state], State.keys()[previous_state], sprite.animation, sprite.frame + 1,
		facing, sprite.flip_h, velocity.x, desired_speed,
		health.current_hp, health.max_hp, health.is_invulnerable(), hurtbox.monitorable,
		tracking, distance, state == State.IDLE and _can_begin_attack(), cooldown_remaining,
		attack_active, _hit_targets.keys(), clearance,
		ground_check.is_colliding(), _wall_ahead, _ledge_ahead,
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
	if hurtbox.monitorable:
		var torso: CollisionShape2D = $Hurtbox/Torso
		var torso_size := (torso.shape as RectangleShape2D).size
		draw_rect(Rect2(torso.position - torso_size * 0.5, torso_size), Color.GREEN, false, 1.0)
		draw_arc(head_shape.position, (head_shape.shape as CircleShape2D).radius, 0.0, TAU, 32, Color.GREEN)
	if attack_active:
		var bite_size := (attack_shape.shape as RectangleShape2D).size
		draw_rect(Rect2(attack_shape.position - bite_size * 0.5, bite_size), Color.RED, false, 2.0)
