extends CharacterBody2D

const PlayerController = preload("res://player/player.gd")
enum State { IDLE, WALK_START, PATROL, WALK_STOP, TURN, ALERT, ALERT_IDLE, RUN_START,
	CHASE, RUN_STOP, ATTACK_PREPARE, ATTACK_BITE, ATTACK_RECOVERY, HURT, DEATH, DEAD }
const CLIPS: Array[StringName] = [
	&"idle", &"walk_start", &"walk", &"walk_stop", &"turn", &"alert", &"alert_idle",
	&"run_start", &"run", &"run_stop", &"attack_prepare", &"attack_bite",
	&"attack_recovery", &"hurt", &"death", &"dead_idle"]
const BITE_FIRST_ACTIVE_FRAME := 5
const BITE_CENTERS := [Vector2(83, -37), Vector2(84, -34), Vector2(81, -32)]

@export_group("Movement")
@export var start_facing_left := false
@export_range(0.5, 1.5) var physical_scale := 1.0
@export_range(0.5, 1.5) var visual_scale := 1.0
@export var patrol_speed := 46.0
@export var chase_speed := 142.0
@export var acceleration := 480.0
@export var deceleration := 760.0
@export var idle_duration := 1.4
@export var patrol_range := 155.0
@export var territory_radius := 440.0

@export_group("Perception")
@export var detection_range := 340.0
@export var lose_target_range := 420.0
@export var evaluation_time := 0.42
@export var persistence := 0.65
@export var search_time := 1.1

@export_group("Combat")
@export var max_health := 50
@export var damage_invulnerability := 0.40
@export_range(0.05, 2.0) var hitstun := 0.375
@export var received_knockback := 125.0
@export var applied_knockback := 165.0
@export var bite_damage := 14
@export var bite_distance := 24.0
@export var attack_range := 125.0
@export var attack_height_tolerance := 36.0
@export var attack_cooldown := 0.75

@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var health: CombatHealth = $Health
@onready var hurtbox: CombatHurtbox = $Hurtbox
@onready var detection_area: Area2D = $DetectionArea
@onready var attack_shape: CollisionShape2D = $AttackHitbox/CollisionShape2D
@onready var ground: RayCast2D = $GroundCheck
@onready var _bite_frame_count := sprite.sprite_frames.get_frame_count(&"attack_bite")
@onready var _bite_fps := sprite.sprite_frames.get_animation_speed(&"attack_bite")
@onready var _home := global_position.x

var state := State.IDLE
var facing := 1.0
var attack_active := false
var remaining := 0.0
var memory := 0.0
var cooldown_remaining := 0.0
var sees_target := false
var last_seen := Vector2.ZERO
var _aware := false
var _turn_from := 1.0
var _turn_patrol := false
var _bite_elapsed := 0.0
var _hit_targets: Dictionary[int, bool] = {}
var _offense_query := PhysicsShapeQueryParameters2D.new()


func _enter_tree() -> void:
	var component: CombatHealth = $Health
	component.max_hp = max_health
	component.initial_hp = max_health
	component.damage_invulnerability = damage_invulnerability


func _ready() -> void:
	facing = -1.0 if start_facing_left else 1.0
	sprite.scale = Vector2.ONE * visual_scale
	$CollisionShape2D.shape = $CollisionShape2D.shape.duplicate()
	$CollisionShape2D.shape.size *= physical_scale
	$CollisionShape2D.position *= physical_scale
	$DetectionArea/CollisionShape2D.shape.radius = maxf(detection_range, lose_target_range)
	hurtbox.scale = sprite.scale
	attack_shape.shape = attack_shape.shape.duplicate()
	attack_shape.shape.size *= visual_scale
	_offense_query.shape = attack_shape.shape
	_offense_query.collision_mask = $AttackHitbox.collision_mask
	_offense_query.collide_with_bodies = false
	_offense_query.collide_with_areas = true
	_offense_query.exclude = [hurtbox.get_rid()]
	health.damage_received.connect(_on_damage_received)
	health.died.connect(_on_died)
	sprite.frame_changed.connect(_pose)
	sprite.animation_finished.connect(_finished)
	_enter(State.IDLE)


func _physics_process(delta: float) -> void:
	cooldown_remaining = maxf(0, cooldown_remaining - delta)
	remaining = maxf(0, remaining - delta)
	if not is_on_floor():
		velocity += get_gravity() * delta
	_scan(delta)
	match state:
		State.IDLE:
			if sees_target:
				_orient_or_alert()
			elif remaining <= 0 and patrol_range > 0 and is_on_floor():
				if (global_position.x - _home) * facing >= patrol_range - 1:
					_enter(State.TURN)
				else:
					_enter(State.WALK_START)
		State.WALK_START, State.PATROL:
			var room := patrol_range - (global_position.x - _home) * facing
			if sees_target or room <= _braking_distance(delta) or not _move(patrol_speed, delta, room):
				_turn_patrol = not sees_target
				_enter(State.WALK_STOP)
		State.WALK_STOP, State.RUN_STOP:
			_move(0, delta)
		State.ALERT_IDLE:
			if remaining <= 0 and is_on_floor():
				_decide()
		State.RUN_START, State.CHASE:
			var gap := (last_seen.x - global_position.x) * facing
			# Aim inside the attack range so braking cannot oscillate at its boundary.
			if not (sees_target or memory > 0) or gap <= attack_range - 8.0 + _braking_distance(delta) or not _move(chase_speed, delta):
				_enter(State.RUN_STOP)
		State.ATTACK_BITE:
			var duration := BITE_FIRST_ACTIVE_FRAME / _bite_fps
			var fraction := minf(delta, maxf(0, duration - _bite_elapsed)) / duration
			_travel(facing, bite_distance * fraction, delta)
		State.HURT:
			var speed := move_toward(velocity.x, 0, deceleration * delta)
			_travel(signf(speed), absf(speed) * delta, delta)
	var start := global_position
	move_and_slide()
	if state == State.ATTACK_BITE:
		_advance_bite(delta, start, _bite_elapsed)


func _braking_distance(delta: float) -> float:
	return velocity.x * velocity.x / (2 * maxf(1, deceleration)) + absf(velocity.x) * delta + 0.5


func _move(speed: float, delta: float, limit := INF) -> bool:
	var rate := acceleration if speed > 0 else deceleration
	var step := move_toward(absf(velocity.x), speed, rate * delta) * delta
	_travel(facing, minf(limit, step), delta)
	if state in [State.PATROL, State.CHASE]:
		sprite.speed_scale = absf(velocity.x) / maxf(1, speed)
	return not is_zero_approx(velocity.x)


func _travel(direction: float, step: float, delta: float) -> void:
	velocity.x = 0
	step = minf(step, territory_radius - (global_position.x - _home) * direction)
	if step <= 0 or not is_on_floor():
		return
	ground.position.x = direction * (60 * physical_scale + step)
	ground.force_raycast_update()
	if ground.is_colliding() and ground.get_collision_normal().y < -0.65:
		if not test_move(global_transform, Vector2(direction * step, 0)):
			velocity.x = direction * step / delta


func _scan(delta: float) -> void:
	var limit := maxf(lose_target_range, detection_range) if sees_target or memory > 0 else detection_range
	sees_target = false
	memory = maxf(0, memory - delta)
	for area in detection_area.get_overlapping_areas():
		var player := area.get_parent() as PlayerController
		if player == null or not player.health.is_alive():
			continue
		var point := player.global_position
		var distance := global_position.distance_to(point)
		if distance > limit or absf(point.x - _home) > territory_radius or absf(point.y - global_position.y) > 120:
			continue
		if _has_clear_path(global_position + Vector2(0, -60) * visual_scale, point + Vector2(0, -60), player):
			sees_target = true
			last_seen = point
			limit = distance
			memory = persistence


func _orient_or_alert() -> void:
	if (last_seen.x - global_position.x) * facing < -4:
		_enter(State.TURN)
	else:
		_enter(State.ALERT_IDLE if _aware else State.ALERT)


func _decide() -> void:
	if not sees_target and memory <= 0:
		_aware = false
		if (global_position.x - _home) * facing > 1:
			_enter(State.TURN)
		else:
			_enter(State.IDLE)
		return
	var gap := (last_seen.x - global_position.x) * facing
	if gap < -4:
		_enter(State.TURN)
	elif gap > attack_range:
		_enter(State.RUN_START)
	elif sees_target and cooldown_remaining <= 0 and absf(last_seen.y - global_position.y) <= attack_height_tolerance:
		_enter(State.ATTACK_PREPARE)


func _enter(next: State) -> void:
	if state >= State.DEATH and not (state == State.DEATH and next == State.DEAD):
		return
	state = next
	_set_attack_active(false)
	remaining = 0
	if state not in [State.PATROL, State.CHASE, State.WALK_STOP, State.RUN_STOP, State.HURT]:
		velocity.x = 0
	match state:
		State.IDLE:
			remaining = idle_duration
		State.TURN:
			_turn_from = facing
		State.ALERT:
			_aware = true
		State.ALERT_IDLE:
			remaining = evaluation_time if sees_target else search_time
		State.ATTACK_BITE:
			_hit_targets.clear()
			_bite_elapsed = 0
		State.DEAD:
			sprite.animation = &"dead_idle"
			sprite.stop()
			return
	sprite.speed_scale = 0.375 / hitstun if state == State.HURT else 1.0
	sprite.flip_h = facing < 0
	if state == State.HURT:
		sprite.stop()
	sprite.play(CLIPS[state])
	if state == State.ATTACK_BITE:
		sprite.pause()
	_pose()


func _pose() -> void:
	var head := Vector2(60, -68)
	var torso := Vector2(-15, -79)
	if state == State.TURN:
		facing = _turn_from if sprite.frame < 9 else -_turn_from
		head.x *= absf(sprite.frame - 8.0) / 8.0
	elif state == State.ATTACK_BITE:
		head = Vector2(65, -57)
	elif state == State.ATTACK_PREPARE:
		head.y -= sprite.frame * 4
	elif state == State.HURT and sprite.frame in [2, 3]:
		head.y = -31
		torso.y = -55
	$Hurtbox/Head.position = Vector2(head.x * facing, head.y)
	$Hurtbox/Torso.position = Vector2(torso.x * facing, torso.y)


func _finished() -> void:
	if sprite.animation != CLIPS[state] or sprite.frame != sprite.sprite_frames.get_frame_count(sprite.animation) - 1:
		return
	match state:
		State.WALK_START:
			_enter(State.PATROL)
		State.WALK_STOP:
			if sees_target:
				_orient_or_alert()
			else:
				_enter(State.TURN if _turn_patrol else State.IDLE)
		State.TURN:
			facing = -_turn_from
			if sees_target or _aware:
				_enter(State.ALERT_IDLE if _aware else State.ALERT)
			else:
				_enter(State.IDLE)
		State.ALERT, State.RUN_STOP, State.HURT, State.ATTACK_RECOVERY:
			if state == State.ATTACK_RECOVERY:
				cooldown_remaining = attack_cooldown
			_enter(State.ALERT_IDLE)
		State.RUN_START:
			_enter(State.CHASE)
		State.ATTACK_PREPARE:
			_enter(State.ATTACK_BITE if is_on_floor() else State.ALERT_IDLE)
		State.DEATH:
			_enter(State.DEAD)


func _on_damage_received(hit: DamageHit, _amount: int) -> void:
	if health.is_dead() or state >= State.DEATH:
		return
	if state in [State.ATTACK_PREPARE, State.ATTACK_BITE, State.ATTACK_RECOVERY]:
		cooldown_remaining = attack_cooldown
	var direction := hit.horizontal_direction(global_position)
	var force := minf(absf(hit.knockback.x), received_knockback)
	velocity.x = (direction if direction != 0 else -facing) * force
	_aware = true
	_enter(State.HURT)


func _on_died(_hit: DamageHit) -> void:
	velocity = Vector2.ZERO
	memory = 0
	cooldown_remaining = 0
	sees_target = false
	_aware = false
	_hit_targets.clear()
	_enter(State.DEATH)
	hurtbox.set_receiving_damage(false)
	$Hurtbox/Torso.set_deferred("disabled", true)
	$Hurtbox/Head.set_deferred("disabled", true)
	detection_area.set_deferred("monitoring", false)
	ground.enabled = false
	set_deferred("collision_layer", 0)
	$CollisionShape2D.set_deferred("disabled", true)
	health.set_physics_process(false)
	set_physics_process(false)


func _oriented_point(point: Vector2) -> Vector2:
	return Vector2(point.x * facing, point.y) * visual_scale


func _set_attack_active(active: bool) -> void:
	if active != attack_active:
		attack_active = active
		attack_shape.set_deferred("disabled", not active)


func _has_clear_path(from: Vector2, to: Vector2, player: PlayerController) -> bool:
	if from.is_equal_approx(to):
		return true
	var query := PhysicsRayQueryParameters2D.create(from, to, collision_mask, [get_rid(), player.get_rid()])
	query.hit_from_inside = true
	return get_world_2d().direct_space_state.intersect_ray(query).is_empty()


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
		_enter(State.ATTACK_RECOVERY)


func _hit_with_bite(center: Vector2, origin: Vector2) -> void:
	_offense_query.transform = Transform2D(0.0, origin + _oriented_point(center))
	for overlap: Dictionary in get_world_2d().direct_space_state.intersect_shape(_offense_query):
		var receiver := overlap.collider as CombatHurtbox
		if receiver == null:
			continue
		var player := receiver.get_parent() as PlayerController
		if player == null or not player.health.is_alive() or _hit_targets.has(player.get_instance_id()):
			continue
		if (player.global_position.x - origin.x) * facing <= 0:
			continue
		var height := _offense_query.transform.origin.y
		if not _has_clear_path(Vector2(origin.x, height), Vector2(player.global_position.x, height), player):
			continue
		_hit_targets[player.get_instance_id()] = true
		receiver.take_damage(DamageHit.new(
			bite_damage, origin, Vector2(facing, 0.0), Vector2(applied_knockback, 0.0), self))
		if state != State.ATTACK_BITE:
			return
