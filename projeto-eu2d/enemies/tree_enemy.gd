extends CharacterBody2D

const PlayerController = preload("res://player/player.gd")
const IMPACT_FRAME := 4
const HIT_FEEDBACK_DURATION := 0.14
const HIT_FEEDBACK_OFFSET := 4.0
const STANDING_HEIGHT := 217.0
# Crown-to-ground reference in the source pixels, measured before the pose changes.
const SOURCE_STANDING_HEIGHT := {
	&"enemy_idle": 944.0,
	&"enemy_walk": 1180.0,
	&"enemy_attack_1": 700.0,
	&"enemy_attack_2": 698.0,
	&"enemy_hurt": 1179.0,
	&"enemy_death": 523.0,
}

enum State { IDLE, PATROL, CHASE, ATTACK_1, ATTACK_2, RECOVERY, HURT, DEATH }

@export_group("Health")
@export_range(1, 1000, 1, "or_greater", "suffix:HP") var max_hp := 100
@export_range(0.0, 10.0, 0.05, "or_greater", "suffix:s") var damage_invulnerability := 0.4
## Seconds after hurt ends in which damage still costs HP but cannot interrupt actions.
@export_range(0.0, 10.0, 0.05, "or_greater", "suffix:s") var stagger_resistance_duration := 2.0
@export_range(0.0, 1.0, 0.01) var knockback_multiplier := 0.4
@export_range(0.0, 1000.0, 1.0, "or_greater", "suffix:px/s") var base_knockback_speed := 180.0
@export_range(1.0, 2000.0, 1.0, "or_greater", "suffix:px/s²") var knockback_deceleration := 900.0
@export_range(0.0, 10.0, 0.1, "or_greater", "suffix:s") var corpse_delay := 3.0

@export_group("Patrol and Chase")
@export_range(1.0, 500.0, 1.0, "or_greater", "suffix:px/s") var patrol_speed := 40.0
@export_range(1.0, 500.0, 1.0, "or_greater", "suffix:px/s") var chase_speed := 55.0
@export_range(1.0, 1000.0, 1.0, "or_greater", "suffix:px") var patrol_radius := 120.0
@export_range(0.0, 10.0, 0.1, "or_greater", "suffix:s") var patrol_pause := 1.0
@export_range(1.0, 1000.0, 1.0, "or_greater", "suffix:px") var detection_distance := 200.0
@export_range(1.0, 1000.0, 1.0, "or_greater", "suffix:px") var abandon_distance := 260.0
@export_range(0.0, 10.0, 0.1, "or_greater", "suffix:s") var lose_target_delay := 2.0

@export_group("Attack")
@export_range(1.0, 200.0, 1.0, "or_greater", "suffix:px") var attack_distance := 74.0
@export_range(0.0, 200.0, 1.0, "or_greater", "suffix:px") var attack_height_tolerance := 34.0
@export_range(1, 1000, 1, "or_greater", "suffix:HP") var attack_1_damage := 15
@export_range(1, 1000, 1, "or_greater", "suffix:HP") var attack_2_damage := 20
@export_range(0.0, 10.0, 0.05, "or_greater", "suffix:s") var attack_1_cooldown := 1.0
@export_range(0.0, 10.0, 0.05, "or_greater", "suffix:s") var attack_2_cooldown := 1.5

@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var sprite_rest_position := sprite.position
@onready var sprite_rest_color := sprite.self_modulate
@onready var body_shape: CollisionShape2D = $CollisionShape2D
@onready var health: CombatHealth = $Health
@onready var hurtbox: CombatHurtbox = $Hurtbox
@onready var attack_hitbox: Area2D = $AttackHitbox
@onready var attack_shape: CollisionShape2D = $AttackHitbox/CollisionShape2D
@onready var detection_area: Area2D = $DetectionArea
@onready var ground_check: RayCast2D = $GroundCheck
@onready var wall_check: RayCast2D = $WallCheck
@onready var attack_right_x := attack_hitbox.position.x
@onready var ground_right_x := ground_check.position.x
@onready var wall_right_x := wall_check.target_position.x

var state := State.IDLE
var spawn_x: float
var facing := 1.0
var patrol_direction := 1.0
var pause_remaining := 0.0
var recovery_remaining := 0.0
var stagger_resistance_remaining := 0.0
var lost_remaining := 0.0
var corpse_remaining := -1.0
var target: PlayerController
var target_visible := false
var hit_targets: Dictionary[int, bool] = {}
var hit_feedback_tween: Tween

func _enter_tree() -> void:
	var health_component: CombatHealth = $Health
	health_component.max_hp = max_hp
	health_component.initial_hp = max_hp
	health_component.damage_invulnerability = damage_invulnerability

func _ready() -> void:
	spawn_x = global_position.x
	var detection_circle: CircleShape2D = $DetectionArea/CollisionShape2D.shape
	detection_circle.radius = detection_distance
	health.damage_received.connect(_on_damage_received)
	health.died.connect(_on_died)
	sprite.frame_changed.connect(_sync_attack_hitbox)
	sprite.animation_finished.connect(_on_animation_finished)
	_face(-1.0 if sprite.flip_h else 1.0)
	patrol_direction = facing
	pause_remaining = patrol_pause
	_play(&"enemy_idle")

func _physics_process(delta: float) -> void:
	if not is_on_floor():
		velocity += get_gravity() * delta
	if state != State.HURT:
		velocity.x = 0.0
	if state != State.DEATH:
		recovery_remaining = maxf(0.0, recovery_remaining - delta)
		stagger_resistance_remaining = maxf(0.0, stagger_resistance_remaining - delta)
		_update_target(delta)

	match state:
		State.IDLE:
			if is_on_floor():
				pause_remaining -= delta
				if is_instance_valid(target):
					_set_state(State.CHASE)
				elif pause_remaining <= 0.0:
					_set_state(State.PATROL)
		State.PATROL:
			_step_patrol(delta)
		State.CHASE:
			_step_chase()
		State.ATTACK_1, State.ATTACK_2:
			if not is_on_floor():
				_begin_recovery()
		State.RECOVERY:
			if recovery_remaining <= 0.0:
				_resume_ai()
		State.HURT:
			if is_on_floor() and not _has_ground_ahead(signf(velocity.x)):
				velocity.x = 0.0
			velocity.x = move_toward(velocity.x, 0.0, knockback_deceleration * delta)
		State.DEATH:
			if corpse_remaining >= 0.0:
				corpse_remaining -= delta
				if corpse_remaining <= 0.0:
					queue_free()
					return

	move_and_slide()
	if _is_attacking() and not is_on_floor():
		_begin_recovery()
	elif _is_impact_frame():
		_apply_attack_hits()

func _step_patrol(delta: float) -> void:
	var next_offset := global_position.x - spawn_x + patrol_direction * patrol_speed * delta
	if is_instance_valid(target):
		_set_state(State.CHASE)
	elif not is_on_floor():
		_pause_patrol()
	elif next_offset * patrol_direction > patrol_radius or not _can_walk(patrol_direction):
		patrol_direction *= -1.0
		_pause_patrol()
	else:
		_face(patrol_direction)
		velocity.x = patrol_direction * patrol_speed

func _step_chase() -> void:
	if not is_instance_valid(target):
		patrol_direction = -signf(global_position.x - spawn_x)
		if is_zero_approx(patrol_direction):
			patrol_direction = facing
		_pause_patrol()
		return

	var offset := target.global_position - global_position
	var direction := signf(offset.x) if not is_zero_approx(offset.x) else facing
	_face(direction)
	if not is_on_floor() or not target_visible:
		_play(&"enemy_idle")
	elif absf(offset.x) <= attack_distance:
		_play(&"enemy_idle")
		if absf(offset.y) <= attack_height_tolerance and _has_clear_strike(target):
			_set_state(State.ATTACK_1 if randi_range(0, 1) == 0 else State.ATTACK_2)
	elif _can_walk(direction):
		velocity.x = direction * chase_speed
		_play(&"enemy_walk")
	else:
		_play(&"enemy_idle")

func _pause_patrol() -> void:
	pause_remaining = patrol_pause
	_set_state(State.IDLE)

func _can_walk(direction: float) -> bool:
	wall_check.target_position.x = direction * wall_right_x
	wall_check.force_raycast_update()
	var next_step := Vector2(direction * maxf(chase_speed, patrol_speed) * get_physics_process_delta_time(), 0.0)
	return not wall_check.is_colliding() and not test_move(global_transform, next_step) and _has_ground_ahead(direction)

func _has_ground_ahead(direction: float) -> bool:
	ground_check.position.x = direction * ground_right_x
	ground_check.force_raycast_update()
	var has_ground := ground_check.is_colliding()
	ground_check.position.x = facing * ground_right_x
	return has_ground

func _update_target(delta: float) -> void:
	var nearest := minf(detection_distance, abandon_distance)
	target_visible = false
	for area in detection_area.get_overlapping_areas():
		var player := _living_player(area)
		if player == null or absf(player.global_position.x - spawn_x) > abandon_distance:
			continue
		var distance := global_position.distance_to(player.global_position)
		if distance <= nearest:
			target = player
			nearest = distance
			target_visible = true
	if target_visible:
		lost_remaining = lose_target_delay
	elif is_instance_valid(target):
		lost_remaining -= delta
		if target.health.is_dead() or lost_remaining <= 0.0:
			target = null

func _living_player(area: Area2D) -> PlayerController:
	var receiver := area as CombatHurtbox
	if receiver != null and receiver.health != null and receiver.health.is_alive():
		return receiver.get_parent() as PlayerController
	return null

func _face(direction: float) -> void:
	facing = direction
	sprite.flip_h = facing < 0.0
	attack_hitbox.position.x = facing * attack_right_x
	wall_check.target_position.x = facing * wall_right_x
	ground_check.position.x = facing * ground_right_x

func _set_state(next: State) -> void:
	if state == State.DEATH or state == next:
		return
	state = next
	_sync_attack_hitbox()
	match state:
		State.PATROL:
			_play(&"enemy_walk")
		State.ATTACK_1:
			hit_targets.clear()
			_play(&"enemy_attack_1")
		State.ATTACK_2:
			hit_targets.clear()
			_play(&"enemy_attack_2")
		State.HURT:
			_play(&"enemy_hurt")
		State.DEATH:
			_play(&"enemy_death")
		_:
			_play(&"enemy_idle")

func _play(animation: StringName) -> void:
	if sprite.animation == animation and sprite.is_playing():
		return
	# Match the reference pose while preserving the scale of each frame within its sheet.
	var canvas_width := float(sprite.sprite_frames.get_frame_texture(animation, 0).get_width())
	sprite.offset.y = -canvas_width * 0.375
	sprite.scale = Vector2.ONE * (STANDING_HEIGHT / float(SOURCE_STANDING_HEIGHT[animation]))
	sprite.play(animation)

func _is_attacking() -> bool:
	return state == State.ATTACK_1 or state == State.ATTACK_2

func _is_impact_frame() -> bool:
	var punching := (
		(state == State.ATTACK_1 and sprite.animation == &"enemy_attack_1")
		or (state == State.ATTACK_2 and sprite.animation == &"enemy_attack_2")
	)
	return punching and sprite.is_playing() and sprite.frame == IMPACT_FRAME and is_on_floor()

func _sync_attack_hitbox() -> void:
	attack_shape.set_deferred("disabled", not _is_impact_frame())

func _has_clear_strike(player: PlayerController) -> bool:
	var origin := Vector2(global_position.x, attack_hitbox.global_position.y)
	var destination := Vector2(player.global_position.x, origin.y)
	var ray := PhysicsRayQueryParameters2D.create(origin, destination, collision_mask, [get_rid(), player.get_rid()])
	return get_world_2d().direct_space_state.intersect_ray(ray).is_empty()

func _apply_attack_hits() -> void:
	var damage := attack_1_damage if state == State.ATTACK_1 else attack_2_damage
	for area in attack_hitbox.get_overlapping_areas():
		var player := _living_player(area)
		if player == null or hit_targets.has(player.get_instance_id()) or not _has_clear_strike(player):
			continue
		hit_targets[player.get_instance_id()] = true
		player.take_damage(DamageHit.new(damage, global_position, Vector2(facing, 0.0), Vector2.INF, self))

func _begin_recovery() -> void:
	recovery_remaining = attack_1_cooldown if state == State.ATTACK_1 else attack_2_cooldown
	_set_state(State.RECOVERY)

func _resume_ai() -> void:
	if recovery_remaining > 0.0:
		_set_state(State.RECOVERY)
	elif is_instance_valid(target):
		_set_state(State.CHASE)
	else:
		if absf(global_position.x - spawn_x) > patrol_radius:
			patrol_direction = -signf(global_position.x - spawn_x)
		_pause_patrol()

func _on_damage_received(hit: DamageHit, _applied_damage: int) -> void:
	if health.is_dead():
		return
	var direction := hit.horizontal_direction(global_position)
	if is_zero_approx(direction):
		direction = -facing
	if state == State.HURT or stagger_resistance_remaining > 0.0:
		_show_resisted_hit(direction)
		return
	if _is_attacking():
		_begin_recovery()
	var horizontal := absf(hit.knockback.x) if is_finite(hit.knockback.x) else base_knockback_speed
	velocity.x = direction * horizontal * knockback_multiplier
	if is_finite(hit.knockback.y):
		velocity.y += hit.knockback.y * knockback_multiplier
	_set_state(State.HURT)

func _show_resisted_hit(direction: float) -> void:
	if hit_feedback_tween != null:
		hit_feedback_tween.kill()
	# Move and tint only the sprite so the punch can keep playing and its hitbox stays stable.
	sprite.position = sprite_rest_position + Vector2(direction * HIT_FEEDBACK_OFFSET, 0.0)
	sprite.self_modulate = sprite_rest_color * Color(1.0, 0.56, 0.40)
	hit_feedback_tween = create_tween().set_parallel()
	hit_feedback_tween.tween_property(sprite, "position", sprite_rest_position, HIT_FEEDBACK_DURATION)
	hit_feedback_tween.tween_property(sprite, "self_modulate", sprite_rest_color, HIT_FEEDBACK_DURATION)

func _on_died(_hit: DamageHit) -> void:
	if hit_feedback_tween != null:
		hit_feedback_tween.kill()
	sprite.position = sprite_rest_position
	sprite.self_modulate = sprite_rest_color
	target = null
	target_visible = false
	recovery_remaining = 0.0
	stagger_resistance_remaining = 0.0
	pause_remaining = 0.0
	lost_remaining = 0.0
	hit_targets.clear()
	velocity.x = 0.0
	_set_state(State.DEATH)
	hurtbox.set_receiving_damage(false)
	detection_area.set_deferred("monitoring", false)
	# Retain floor collisions through the mask while other bodies pass through the corpse.
	set_deferred("collision_layer", 0)
	var support := body_shape.shape as CapsuleShape2D
	var fallen_shape := CircleShape2D.new()
	fallen_shape.radius = support.radius
	body_shape.set_deferred("shape", fallen_shape)
	body_shape.set_deferred("position", body_shape.position + Vector2(0.0, support.height / 2.0 - support.radius))

func _on_animation_finished() -> void:
	match state:
		State.ATTACK_1, State.ATTACK_2:
			_begin_recovery()
		State.HURT:
			stagger_resistance_remaining = stagger_resistance_duration
			_resume_ai()
		State.DEATH:
			corpse_remaining = corpse_delay
