extends CharacterBody2D

const PlayerController = preload("res://player/player.gd")
const ATTACK_TRAVEL_FRACTIONS := [0.065, 0.167, 0.324, 0.287, 0.130, 0.027]
const FACING_DEAD_ZONE := 4.0
const HEAD_POSES := {
	&"run": [Vector2(37, -39), Vector2(38, -39), Vector2(37, -40), Vector2(37, -40),
		Vector2(38, -40), Vector2(37, -40), Vector2(37, -42), Vector2(36, -42)],
	&"attack_telegraph": [Vector2(38, -52), Vector2(37, -47), Vector2(34, -42), Vector2(33, -34)],
	&"attack": [Vector2(35, -43), Vector2(36, -48), Vector2(39, -51),
		Vector2(41, -46), Vector2(33, -40), Vector2(34, -33)],
	&"attack_recovery": [Vector2(35, -39), Vector2(35, -43), Vector2(35, -46), Vector2(35, -49)],
	&"hurt": [Vector2(37, -60), Vector2(34, -68), Vector2(38, -49), Vector2(36, -49)],
}

enum State { IDLE, PATROL, APPROACH, ATTACK_TELEGRAPH, ATTACK, ATTACK_RECOVERY, HURT, RETURN_TO_TERRITORY, DEAD }

@export_group("Health")
@export_range(1, 1000, 1, "or_greater", "suffix:HP") var max_health := 55
@export_range(0.0, 5.0, 0.01, "suffix:s") var damage_invulnerability := 0.24

@export_group("Movement")
@export_range(1.0, 500.0, 1.0, "suffix:px/s") var walk_speed := 58.0
@export_range(1.0, 500.0, 1.0, "suffix:px/s") var run_speed := 148.0
@export_range(1.0, 3000.0, 1.0, "suffix:px/s²") var acceleration := 900.0
@export_range(1.0, 3000.0, 1.0, "suffix:px/s²") var deceleration := 1200.0
@export_range(0.1, 3.0, 0.05) var gravity_scale := 1.0

@export_group("Territory")
@export_range(1.0, 1000.0, 1.0, "suffix:px") var patrol_range := 106.0
@export_range(1.0, 1500.0, 1.0, "suffix:px") var territory_radius := 260.0
@export_range(0.0, 10.0, 0.05, "suffix:s") var idle_duration := 0.85

@export_group("Detection")
@export_range(1.0, 1000.0, 1.0, "suffix:px") var detection_range := 200.0
@export_range(1.0, 1500.0, 1.0, "suffix:px") var lose_target_range := 250.0

@export_group("Attack")
@export_range(1, 1000, 1, "or_greater", "suffix:HP") var attack_damage := 18
@export_range(1.0, 200.0, 1.0, "suffix:px") var attack_range := 90.0
@export_range(0.0, 100.0, 1.0, "suffix:px") var attack_height_tolerance := 42.0
## Starts when recovery ends, or when the preparation is interrupted.
@export_range(0.0, 10.0, 0.05, "suffix:s") var attack_cooldown := 0.65
@export_range(0.1, 5.0, 0.01, "suffix:s") var telegraph_duration := 0.5
@export_range(0.25, 2.0, 0.05) var attack_playback_rate := 1.0
## Nominal travel on clear ground. Solid bodies, ledges and territory can shorten it.
@export_range(0.0, 160.0, 1.0, "suffix:px") var attack_distance := 60.0
## Inclusive, zero-based frame indices.
@export var active_window := Vector2i(2, 3)
@export_range(0.1, 5.0, 0.01, "suffix:s") var recovery_duration := 0.5

@export_group("Damage Reaction")
@export_range(0.1, 5.0, 0.01, "suffix:s") var hurt_duration := 1.0 / 3.0
@export_range(0.0, 1.0, 0.01) var knockback_resistance := 0.35
@export_range(0.0, 1000.0, 1.0, "suffix:px/s") var knockback_speed := 180.0
@export_range(1.0, 3000.0, 1.0, "suffix:px/s²") var knockback_deceleration := 780.0
@export_range(1, 1000, 1, "suffix:HP") var stagger_threshold := 10
@export_range(1, 1000, 1, "suffix:HP") var active_stagger_threshold := 15

@export_group("Death")
## Time on the last frame. Set to -1 to retain the corpse indefinitely.
@export_range(-1.0, 20.0, 0.1, "suffix:s") var corpse_delay := 3.0

@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var health: CombatHealth = $Health
@onready var hurtbox: CombatHurtbox = $Hurtbox
@onready var torso_shape: CollisionShape2D = $Hurtbox/Torso
@onready var torso_right_x := torso_shape.position.x
@onready var head_shape: CollisionShape2D = $Hurtbox/Head
@onready var head_center := head_shape.position
@onready var attack_hitbox: Area2D = $AttackHitbox
@onready var attack_shape: CollisionShape2D = $AttackHitbox/CollisionShape2D
@onready var attack_right_x := attack_hitbox.position.x
@onready var detection_area: Area2D = $DetectionArea
@onready var ground_check: RayCast2D = $GroundCheck
@onready var ground_right_x := ground_check.position.x

var state := State.IDLE
var facing := 1.0
var cooldown_remaining := 0.0
var attack_active := false

var _origin_x: float
var _patrol_direction := 1.0
var _idle_remaining := 0.0
var _target: PlayerController
var _recovery_owed := false
var _returning := false
var _lunge_remaining := 0.0
var _corpse_remaining := -1.0
var _hit_targets: Dictionary[int, bool] = {}
var _attack_query := PhysicsShapeQueryParameters2D.new()


func _enter_tree() -> void:
	var component: CombatHealth = $Health
	component.max_hp = max_health
	component.initial_hp = max_health
	component.damage_invulnerability = damage_invulnerability


func _ready() -> void:
	_origin_x = global_position.x
	var detection_circle: CircleShape2D = $DetectionArea/CollisionShape2D.shape
	detection_circle.radius = maxf(detection_range, lose_target_range)
	var last_attack_frame := sprite.sprite_frames.get_frame_count(&"attack") - 1
	active_window.x = clampi(active_window.x, 0, last_attack_frame)
	active_window.y = clampi(active_window.y, active_window.x, last_attack_frame)
	_attack_query.shape = attack_shape.shape
	_attack_query.collision_mask = attack_hitbox.collision_mask
	_attack_query.collide_with_bodies = false
	_attack_query.collide_with_areas = true
	_attack_query.exclude = [hurtbox.get_rid()]
	health.damage_received.connect(_on_damage_received)
	health.died.connect(_on_died)
	sprite.frame_changed.connect(_sync_pose)
	sprite.animation_finished.connect(_on_animation_finished)
	_face(-1.0 if sprite.flip_h else 1.0)
	_patrol_direction = facing
	_enter_idle()


func _physics_process(delta: float) -> void:
	if not is_on_floor():
		velocity += get_gravity() * gravity_scale * delta
	if state == State.DEAD:
		move_and_slide()
		if _corpse_remaining >= 0.0:
			_corpse_remaining -= delta
			if _corpse_remaining <= 0.0:
				queue_free()
		return

	cooldown_remaining = maxf(0.0, cooldown_remaining - delta)
	if not _returning and absf(global_position.x - _origin_x) > territory_radius:
		_target = null
		_returning = true
		if state in [State.IDLE, State.PATROL, State.APPROACH]:
			_begin_return()
	if not _returning:
		_update_target()

	match state:
		State.IDLE:
			_step_idle(delta)
		State.PATROL:
			_step_patrol(delta)
		State.APPROACH:
			_step_approach(delta)
		State.ATTACK:
			_step_lunge(delta)
		State.HURT:
			_step_hurt(delta)
		State.RETURN_TO_TERRITORY:
			_step_return(delta)

	var previous_x := global_position.x
	move_and_slide()
	if state == State.ATTACK:
		_lunge_remaining = maxf(0.0, _lunge_remaining - absf(global_position.x - previous_x))
	_sync_attack_hitbox()
	if attack_active:
		_apply_attack_hits()


func _step_idle(delta: float) -> void:
	if not is_on_floor():
		return
	_idle_remaining -= delta
	if is_instance_valid(_target):
		_set_state(State.APPROACH)
	elif _idle_remaining <= 0.0:
		_set_state(State.PATROL)


func _step_patrol(delta: float) -> void:
	if is_instance_valid(_target):
		_set_state(State.APPROACH)
		return
	var limit := minf(patrol_range, territory_radius)
	var room := limit - (global_position.x - _origin_x) * _patrol_direction
	if room <= 0.5 or not _can_advance(_patrol_direction, walk_speed * delta):
		_patrol_direction *= -1.0
		_face(_patrol_direction)
		_enter_idle()
		return
	_face(_patrol_direction)
	_step_locomotion(&"walk", walk_speed, delta, room)


func _step_approach(delta: float) -> void:
	if not is_instance_valid(_target):
		_begin_return()
		return
	var offset := _target.global_position - global_position
	if absf(offset.x) > FACING_DEAD_ZONE:
		_face(signf(offset.x))
	var room := _territory_room(facing)
	if absf(offset.x) <= attack_range:
		_step_locomotion(&"run", 0.0, delta)
		if is_on_floor() and absf(offset.y) <= attack_height_tolerance and cooldown_remaining <= 0.0:
			_set_state(State.ATTACK_TELEGRAPH)
		return
	if room <= 0.5:
		_begin_return()
	else:
		_step_locomotion(&"run", run_speed, delta)


func _step_return(delta: float) -> void:
	var offset := _origin_x - global_position.x
	if absf(offset) <= 1.0:
		_returning = false
		_enter_idle()
		return
	_face(signf(offset))
	_step_locomotion(&"walk", walk_speed, delta, absf(offset))


func _begin_return() -> void:
	_target = null
	_returning = true
	_set_state(State.RETURN_TO_TERRITORY)


func _step_locomotion(animation: StringName, desired_speed: float, delta: float, distance_limit := INF) -> void:
	var rate := acceleration if desired_speed > absf(velocity.x) else deceleration
	var speed := move_toward(absf(velocity.x), desired_speed, rate * delta)
	var step := minf(speed * delta, minf(distance_limit, _territory_room(facing)))
	velocity.x = facing * step / delta if step > 0.0 and _can_advance(facing, step) else 0.0
	if absf(velocity.x) < 1.0:
		_play(&"idle")
	else:
		_play(animation)
		var full_speed := walk_speed if animation == &"walk" else run_speed
		sprite.speed_scale = absf(velocity.x) / full_speed


func _step_lunge(delta: float) -> void:
	# Weight travel by the displayed pose. The peak coincides with front-leg extension.
	var frame := mini(sprite.frame, ATTACK_TRAVEL_FRACTIONS.size() - 1)
	var fps := sprite.sprite_frames.get_animation_speed(&"attack") * attack_playback_rate
	var step := attack_distance * float(ATTACK_TRAVEL_FRACTIONS[frame]) * fps * delta
	step = minf(step, minf(_lunge_remaining, _territory_room(facing)))
	velocity.x = facing * step / delta if _has_ground_ahead(facing, step) else 0.0


func _step_hurt(delta: float) -> void:
	if is_on_floor() and not is_zero_approx(velocity.x):
		var step := absf(velocity.x) * delta
		if not _has_ground_ahead(signf(velocity.x), step):
			velocity.x = 0.0
	velocity.x = move_toward(velocity.x, 0.0, knockback_deceleration * delta)


func _can_advance(direction: float, step: float) -> bool:
	return _has_ground_ahead(direction, step) and not test_move(global_transform, Vector2(direction * step, 0.0))


func _has_ground_ahead(direction: float, step: float) -> bool:
	if not is_on_floor():
		return false
	ground_check.position.x = direction * (ground_right_x + step)
	ground_check.force_raycast_update()
	var supported := ground_check.is_colliding() and ground_check.get_collision_normal().y < -0.65
	ground_check.position.x = facing * ground_right_x
	return supported


func _territory_room(direction: float) -> float:
	return maxf(0.0, territory_radius - (global_position.x - _origin_x) * direction)


func _update_target() -> void:
	if is_instance_valid(_target) and _can_track(_target, maxf(detection_range, lose_target_range)):
		return
	var had_target := is_instance_valid(_target)
	_target = null
	var nearest := detection_range
	for area in detection_area.get_overlapping_areas():
		var player := _living_player(area)
		if player == null or not _can_track(player, nearest):
			continue
		nearest = global_position.distance_to(player.global_position)
		_target = player
	if had_target and _target == null and state in [State.ATTACK_TELEGRAPH, State.ATTACK, State.ATTACK_RECOVERY, State.HURT]:
		# Finish committed actions, then return without acquiring another target along the way.
		_returning = true


func _can_track(player: PlayerController, distance: float) -> bool:
	return (
		player.health.is_alive()
		and absf(player.global_position.x - _origin_x) <= territory_radius
		and global_position.distance_squared_to(player.global_position) <= distance * distance
		and _has_clear_path(global_position + Vector2(0.0, -42.0),
			player.global_position + Vector2(0.0, -54.0), player)
	)


func _living_player(area: Area2D) -> PlayerController:
	var receiver := area as CombatHurtbox
	if receiver != null and receiver.health != null and receiver.health.is_alive():
		return receiver.get_parent() as PlayerController
	return null


func _has_clear_path(from: Vector2, to: Vector2, player: PlayerController) -> bool:
	if from.is_equal_approx(to):
		return true
	var ray := PhysicsRayQueryParameters2D.create(from, to, collision_mask, [get_rid(), player.get_rid()])
	return get_world_2d().direct_space_state.intersect_ray(ray).is_empty()


func _face(direction: float) -> void:
	if facing == direction:
		return
	velocity.x = 0.0
	facing = direction
	sprite.flip_h = facing < 0.0
	attack_hitbox.position.x = facing * attack_right_x
	torso_shape.position.x = facing * torso_right_x
	ground_check.position.x = facing * ground_right_x
	_sync_pose()


func _enter_idle() -> void:
	_idle_remaining = idle_duration
	_set_state(State.IDLE)


func _set_state(next: State) -> void:
	if state == State.DEAD:
		return
	state = next
	if next != State.HURT:
		velocity.x = 0.0
	match state:
		State.ATTACK_TELEGRAPH:
			_play(&"attack_telegraph", telegraph_duration)
		State.ATTACK:
			_recovery_owed = true
			_hit_targets.clear()
			_lunge_remaining = attack_distance
			_play(&"attack", 0.0, attack_playback_rate)
		State.ATTACK_RECOVERY:
			_play(&"attack_recovery", recovery_duration)
		State.HURT:
			_play(&"hurt", hurt_duration)
		State.DEAD:
			_play(&"death")
		_:
			_play(&"idle")
	_sync_attack_hitbox()


func _play(animation: StringName, duration := 0.0, playback_rate := 1.0) -> void:
	if sprite.animation == animation and sprite.is_playing():
		return
	sprite.speed_scale = 1.0
	if duration > 0.0:
		var frames := sprite.sprite_frames
		playback_rate = frames.get_frame_count(animation) / (frames.get_animation_speed(animation) * duration)
	sprite.play(animation, playback_rate)
	_sync_pose()


func _sync_pose() -> void:
	# The idle source has a separate calibration around the same ground pivot.
	var center := Vector2(33.0, -45.0) if sprite.animation == &"idle" else head_center
	var poses: Array = HEAD_POSES.get(sprite.animation, [])
	if sprite.frame < poses.size():
		center = poses[sprite.frame]
	head_shape.set_deferred("position", Vector2(center.x * facing, center.y))
	_sync_attack_hitbox()


func _sync_attack_hitbox() -> void:
	var active := (
		state == State.ATTACK and sprite.animation == &"attack" and sprite.is_playing() and is_on_floor()
		and sprite.frame >= active_window.x and sprite.frame <= active_window.y
	)
	if active != attack_active:
		attack_active = active
		attack_shape.set_deferred("disabled", not active)


func _apply_attack_hits() -> void:
	# Sample the current attack pose after movement instead of using the area's previous overlap list.
	_attack_query.transform = attack_shape.global_transform
	var space := get_world_2d().direct_space_state
	for overlap in space.intersect_shape(_attack_query):
		var receiver := overlap.collider as CombatHurtbox
		var player := _living_player(receiver)
		if player == null or _hit_targets.has(player.get_instance_id()):
			continue
		var from := Vector2(global_position.x, attack_hitbox.global_position.y)
		if not _has_clear_path(from, Vector2(player.global_position.x, from.y), player):
			continue
		_hit_targets[player.get_instance_id()] = true
		receiver.take_damage(DamageHit.new(attack_damage, global_position, Vector2(facing, 0.0), Vector2.INF, self))


func _on_damage_received(hit: DamageHit, applied_damage: int) -> void:
	if health.is_dead():
		return
	var threshold := maxi(active_stagger_threshold, stagger_threshold) if attack_active else stagger_threshold
	if applied_damage < threshold:
		return
	if state == State.ATTACK_TELEGRAPH:
		cooldown_remaining = attack_cooldown
	var direction := hit.horizontal_direction(global_position)
	var multiplier := 1.0 - knockback_resistance
	var horizontal := absf(hit.knockback.x) if is_finite(hit.knockback.x) else knockback_speed
	velocity.x = (direction if direction != 0.0 else -facing) * horizontal * multiplier
	if is_finite(hit.knockback.y):
		velocity.y += hit.knockback.y * multiplier
	_set_state(State.HURT)


func _on_died(_hit: DamageHit) -> void:
	_target = null
	_set_state(State.DEAD)
	hurtbox.set_receiving_damage(false)
	torso_shape.set_deferred("disabled", true)
	head_shape.set_deferred("disabled", true)
	detection_area.set_deferred("monitoring", false)
	# Keep the floor in the corpse's mask while letting living bodies pass through it.
	set_deferred("collision_layer", 0)


func _resume_ai() -> void:
	var outside_patrol := absf(global_position.x - _origin_x) > minf(patrol_range, territory_radius)
	if _returning or (outside_patrol and not is_instance_valid(_target)):
		_begin_return()
	elif is_instance_valid(_target):
		_set_state(State.APPROACH)
	else:
		_enter_idle()


func _on_animation_finished() -> void:
	match state:
		State.ATTACK_TELEGRAPH:
			if is_on_floor():
				_set_state(State.ATTACK)
			else:
				_resume_ai()
		State.ATTACK:
			_set_state(State.ATTACK_RECOVERY)
		State.ATTACK_RECOVERY:
			_recovery_owed = false
			cooldown_remaining = attack_cooldown
			_resume_ai()
		State.HURT:
			if _recovery_owed:
				_set_state(State.ATTACK_RECOVERY)
			else:
				_resume_ai()
		State.DEAD:
			_corpse_remaining = corpse_delay
