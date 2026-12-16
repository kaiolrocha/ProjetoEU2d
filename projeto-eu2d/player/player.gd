extends CharacterBody2D

signal attack_hit(target: Node, damage: int, attack: StringName)
signal stepped_up(height: float)

const RUN_STATES := ["run_start", "run", "run_stop"]
const TRAVERSAL_STATES := ["idle", "walk", "run_start", "run", "run_stop"]
const TerrainTraversal := preload("res://player/terrain_traversal.gd")
const TraversalConfig := preload("res://player/terrain_traversal_config.gd")
const STEP_UP_CONTACT_FRAMES := {
	TerrainTraversal.LOW_STEP_UP: 3.0, TerrainTraversal.MID_STEP_UP: 4.0, TerrainTraversal.TOP_STEP_UP: 5.0,
	TerrainTraversal.HIGH_STEP_UP: 3.0, TerrainTraversal.TALL_STEP_UP: 6.0,
}
const STEP_PREPARATION_FRAMES := {
	&"step_down": 2.0, TerrainTraversal.HIGH_STEP_DOWN: 2.0, TerrainTraversal.TALL_STEP_DOWN: 3.0,
}
const ACTIVE_STEP_ART := [
	TerrainTraversal.LOW_STEP_UP, TerrainTraversal.MID_STEP_UP, TerrainTraversal.TOP_STEP_UP,
	TerrainTraversal.HIGH_STEP_UP, TerrainTraversal.TALL_STEP_UP,
	&"micro_step_down", &"step_down", TerrainTraversal.HIGH_STEP_DOWN, TerrainTraversal.TALL_STEP_DOWN,
]
const NORMALIZED_SPRITE_STATES := [
	"idle", "walk", "run_start", "run", "run_stop",
	"jump_start", "jump_rise", "jump_apex", "jump_fall", "land",
	"crouch_enter", "crouch_idle", "crouch_walk", "crouch_exit",
	"attack_1", "attack_2", "crouch_attack_1", "crouch_kick_1", "kick_1",
	"hurt", "death", "death_2",
	"step_up_low", "step_up_mid", "step_up_32", "step_up", "high_step_up", "tall_step_up",
	"micro_step_down", "step_down", "high_step_down", "tall_step_down",
]
const RUN_START_DURATION := 4.0 / 16.0
const RUN_STOP_DURATION := 4.0 / 8.0
const RUN_FRAME_DURATION := 1.0 / 16.0

@export var speed: float = 200.0
@export var run_speed: float = 400.0
@export_range(0.0, 1.0, 0.01) var crouch_speed_ratio: float = 0.45
@export_range(38.0, 168.0, 1.0, "suffix:px") var crouch_collision_height: float = 106.0
@export var jump_velocity: float = -520.0
@export_range(0.0, 200.0, 1.0, "suffix:px/s") var jump_apex_speed_margin: float = 80.0

@export var traversal_config: TraversalConfig = TraversalConfig.new()

@export_group("Attack")
## These ranges use zero-based, inclusive indexes into SpriteFrames.
@export var combo_frames := Vector2i(3, 7)
@export var impact_frames := Vector2i(3, 4)
@export var attack_1_damage: int = 10
@export var attack_2_damage: int = 15
@export var crouch_attack_1: PlayerMeleeAttack
@export var crouch_kick_1: PlayerMeleeAttack
@export var kick_1: PlayerMeleeAttack

@export_group("Damage Reaction")
@export_range(0.0, 1000.0, 1.0, "or_greater", "suffix:px/s") var knockback_speed: float = 180.0
@export var knockback_vertical: float = 0.0
@export_range(1.0, 2000.0, 1.0, "or_greater", "suffix:px/s²") var knockback_deceleration: float = 900.0
@export_range(0.0, 1.0, 0.01) var fatal_knockback_multiplier: float = 0.75

@export_group("Respawn")
@export var auto_respawn := true
@export_range(0.0, 10.0, 0.05, "or_greater", "suffix:s") var respawn_delay: float = 2.0
@export_range(0.01, 1.0, 0.01) var respawn_health_ratio: float = 1.0
## Vertical distance below the spawn point that triggers recovery from a fall.
@export_range(1.0, 3000.0, 1.0, "or_greater", "suffix:px") var fall_respawn_distance: float = 1000.0

@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var legacy_sprite_position := sprite.position
@onready var legacy_sprite_scale := sprite.scale
@onready var legacy_sprite_offset := sprite.offset
@onready var body_collision: CollisionShape2D = $CollisionShape2D
@onready var traversal := TerrainTraversal.new(self, body_collision, traversal_config)
@onready var standing_shape := body_collision.shape as CapsuleShape2D
@onready var standing_center_y := body_collision.position.y
@onready var attack_hitbox: Area2D = $AttackHitbox
@onready var attack_shape: CollisionShape2D = $AttackHitbox/CollisionShape2D
@onready var health: CombatHealth = $Health
@onready var stamina: PlayerStamina = $Stamina
@onready var hurtbox: CombatHurtbox = $Hurtbox
@onready var hurtbox_collision: CollisionShape2D = $Hurtbox/CollisionShape2D
@onready var standing_hurtbox := hurtbox_collision.shape as CapsuleShape2D
@onready var hurtbox_center_y := hurtbox_collision.position.y
@onready var initial_collision_layer := collision_layer
@onready var initial_flip_h := sprite.flip_h

## Set a new world-space position here when a spawn system is added.
var respawn_position: Vector2

var current_state := ""
var ground_locomotion_state := "idle"
var melee_attacks: Dictionary[String, PlayerMeleeAttack] = {}
var active_attack: PlayerMeleeAttack
var attack_query := PhysicsShapeQueryParameters2D.new()
var attack_requested: StringName
var combo_buffered := false
var attack_finished := false
var attack_hitbox_active := false
var hit_targets: Dictionary[int, bool] = {}
var run_start_direction := 0.0
var run_transition_remaining := 0.0
var run_transition_finished := false
var run_stop_contact_remaining := -1.0
var slowing_to_walk := false
var run_requires_new_press := false
var crouched := false
var crouch_transition_backwards := false
var crouched_shape: CapsuleShape2D
var stand_clearance := PhysicsShapeQueryParameters2D.new()
var crouched_hurtbox: CapsuleShape2D
var fallen_shape: CapsuleShape2D
var spawn_clearance := PhysicsShapeQueryParameters2D.new()
var death_animation := ""
var death_visual_finished := false
var respawn_remaining := 0.0
var respawn_requested := false

func _ready() -> void:
	sprite.animation_finished.connect(_on_animation_finished)
	sprite.frame_changed.connect(_sync_attack_hitbox)
	melee_attacks = {
		"attack_1": _standing_punch(attack_1_damage, stamina.attack_1_stamina_cost),
		"attack_2": _standing_punch(attack_2_damage, stamina.attack_2_stamina_cost),
		"crouch_attack_1": crouch_attack_1,
		"crouch_kick_1": crouch_kick_1,
		"kick_1": kick_1,
	}
	attack_shape.shape = attack_shape.shape.duplicate()
	attack_query.shape = attack_shape.shape
	attack_query.collision_mask = attack_hitbox.collision_mask
	attack_query.collide_with_bodies = false
	attack_query.collide_with_areas = true
	attack_query.exclude = [hurtbox.get_rid()]
	crouched_shape = standing_shape.duplicate() as CapsuleShape2D
	crouched_shape.height = clampf(crouch_collision_height, standing_shape.radius * 2.0, standing_shape.height)
	# The upper capsule shares the standing capsule's top and covers the entire added region.
	var standing_top := standing_shape.duplicate() as CapsuleShape2D
	standing_top.height = standing_shape.height - crouched_shape.height + standing_shape.radius * 2.0
	stand_clearance.shape = standing_top
	stand_clearance.exclude = [get_rid()]
	crouched_hurtbox = standing_hurtbox.duplicate() as CapsuleShape2D
	crouched_hurtbox.height = minf(crouched_shape.height, standing_hurtbox.height)
	fallen_shape = standing_shape.duplicate() as CapsuleShape2D
	fallen_shape.height = standing_shape.radius * 2.0
	spawn_clearance.shape = standing_shape
	spawn_clearance.exclude = [get_rid()]
	respawn_position = global_position
	health.damage_received.connect(_on_damage_received)
	if health.is_dead():
		_begin_death(0.0, -1.0 if sprite.flip_h else 1.0)
	else:
		_play_state("idle")

func _standing_punch(damage: int, stamina_cost: float) -> PlayerMeleeAttack:
	var punch := PlayerMeleeAttack.new()
	punch.damage = damage
	punch.stamina_cost = stamina_cost
	punch.hitbox_offset = attack_hitbox.position
	punch.hitbox_size = (attack_shape.shape as RectangleShape2D).size
	punch.impact_frames = impact_frames
	return punch

func _unhandled_input(event: InputEvent) -> void:
	var punch_pressed := event.is_action_pressed(&"attack")
	var kick_pressed := event.is_action_pressed(&"kick")
	if (not punch_pressed and not kick_pressed) or not death_animation.is_empty() or current_state == "hurt":
		return
	if traversal.active != null and traversal.active.committed() and not traversal.active.landed():
		return
	if active_attack != null:
		# Read the displayed frame at the press, including the final combo frame.
		var inside_combo_window := sprite.frame >= combo_frames.x and sprite.frame <= combo_frames.y
		if current_state == "attack_1" and punch_pressed and inside_combo_window and sprite.is_playing() and is_on_floor():
			combo_buffered = true
		return
	var recovering := current_state in ["land", "crouch_enter", "crouch_exit"] and sprite.is_playing()
	if current_state != "jump_start" and not recovering and is_on_floor():
		# Punch wins when both inputs arrive before the same physics step.
		if punch_pressed or attack_requested.is_empty():
			attack_requested = &"attack" if punch_pressed else &"kick"

func _physics_process(delta: float) -> void:
	var requested_attack := attack_requested
	attack_requested = &""
	var direction := Input.get_axis("move_left", "move_right")
	if traversal.active != null:
		var step := traversal.active
		var wants_jump := Input.is_action_just_pressed("jump") and stamina.can_consume(stamina.jump_stamina_cost)
		var wants_crouch := Input.is_action_pressed("crouch")
		var changes_posture := wants_crouch != step.crouched and (wants_crouch or _can_stand())
		var changes_direction := direction * step.direction <= 0.0 and step.technique != TerrainTraversal.CLIMB
		var interrupt := changes_direction or wants_jump or changes_posture or not requested_attack.is_empty()
		if is_on_floor() and (not step.committed() or step.landed()) and interrupt:
			traversal.active = null
			if changes_direction and step.height > 0.0:
				velocity.x = 0.0
				ground_locomotion_state = "idle"
			_play_state(_traversal_locomotion(direction))
		else:
			_step_traversal(delta, direction)
			return
	var grounded_before := is_on_floor()
	if not grounded_before:
		velocity += get_gravity() * delta

	if not death_animation.is_empty():
		_step_death(delta)
		return
	if run_requires_new_press and stamina.can_run() and Input.is_action_just_pressed(&"run"):
		run_requires_new_press = false
	if current_state == "hurt":
		if sprite.is_playing():
			_step_knockback(delta)
			stamina.advance_recovery(delta)
			return
		if not grounded_before:
			_play_state(_air_state(true))

	if active_attack != null:
		if not grounded_before:
			_play_state(_air_state(false))
		elif not attack_finished:
			_step_attack(delta)
			return
		elif current_state == "attack_1" and combo_buffered and _try_start_attack("attack_2"):
			_step_attack(delta)
			return

	# Godot stops playback at the end of the final non-looping frame.
	var preparing_jump := grounded_before and current_state == "jump_start"
	var jump_ready := preparing_jump and not sprite.is_playing()
	var jumping := jump_ready and stamina.try_consume(stamina.jump_stamina_cost)
	var recovering := current_state == "land" and sprite.is_playing()
	var crouch_active := crouched
	if grounded_before and not preparing_jump and not recovering:
		crouch_active = _update_crouch(Input.is_action_pressed("crouch"), direction)
	var changing_posture := current_state in ["crouch_enter", "crouch_exit"] and sprite.is_playing()
	if (grounded_before and not preparing_jump and Input.is_action_just_pressed("jump")
		and stamina.can_consume(stamina.jump_stamina_cost)):
		if crouched and not changing_posture:
			# Under a roof, launch only if the capsule can actually leave the floor.
			if not test_move(global_transform, Vector2.UP * 2.0):
				jumping = stamina.try_consume(stamina.jump_stamina_cost)
		elif not crouch_active:
			if not recovering and direction != 0.0:
				var climb := traversal.probe(signf(direction), speed, false, true)
				if climb != null and stamina.try_consume(stamina.jump_stamina_cost):
					sprite.flip_h = direction < 0.0
					traversal.begin(climb)
					_step_traversal(delta, direction)
					return
			_play_state("jump_start")
			preparing_jump = true
			recovering = false

	if not requested_attack.is_empty() and grounded_before and not preparing_jump and not jumping and not recovering and not changing_posture:
		var attack := "attack_1" if requested_attack == &"attack" else "kick_1"
		if crouched:
			attack = "crouch_" + attack
		if _try_start_attack(attack):
			_step_attack(delta)
			return

	if jumping:
		velocity.y = -traversal_config.crouch_hop_speed if crouched else jump_velocity

	var wants_run := Input.is_action_pressed(&"run") and stamina.can_run() and not run_requires_new_press
	if grounded_before and not jumping and not crouch_active:
		ground_locomotion_state = _update_ground_locomotion(direction, wants_run, delta)
	else:
		if crouch_active:
			_update_crouch_velocity(direction, delta)
		else:
			velocity.x = direction * speed
		ground_locomotion_state = "idle"
		run_stop_contact_remaining = -1.0
		slowing_to_walk = false
	if crouch_active and direction != 0.0:
		sprite.flip_h = direction < 0.0
	elif velocity.x != 0.0:
		sprite.flip_h = velocity.x < 0.0
	if (grounded_before and not preparing_jump and not jumping and not recovering and not changing_posture
		and active_attack == null and (current_state in TRAVERSAL_STATES or crouched) and direction * velocity.x > 0.0
		and is_zero_approx(velocity.y)):
		var walking := not crouched and ground_locomotion_state == "walk" and not slowing_to_walk
		var step := traversal.probe(signf(direction), absf(velocity.x), crouched, false, walking)
		if step != null:
			traversal.begin(step)
			_step_traversal(delta, direction)
			return
	var regular_snap := floor_snap_length
	if grounded_before and not jumping and get_tree().has_group(&"elyndor_slope"):
		floor_snap_length = traversal.slope_snap(velocity.x * delta)
	move_and_slide()
	floor_snap_length = regular_snap

	# The existing run animation can persist briefly while braking for the next foot contact.
	var running := (grounded_before and is_on_floor() and not preparing_jump and not recovering
		and wants_run and direction != 0.0 and ground_locomotion_state in ["run_start", "run"]
		and absf(get_real_velocity().x) > 1.0)
	if running:
		stamina.spend_running(delta)
		run_requires_new_press = stamina.is_exhausted()
	elif not jumping or stamina.jump_stamina_cost == 0.0:
		stamina.advance_recovery(delta)

	if crouched and (not is_on_floor() or not grounded_before):
		_play_state(_traversal_locomotion(direction))
	elif not is_on_floor():
		_play_state(_air_state(jumping))
	elif not grounded_before and not current_state.is_empty():
		_play_state("land")
	elif (preparing_jump and not jump_ready) or recovering or crouch_active:
		return
	else:
		if absf(get_real_velocity().x) <= 1.0:
			if ground_locomotion_state == "walk" or (is_on_wall() and ground_locomotion_state in ["run", "run_start"]):
				ground_locomotion_state = "idle"
				run_stop_contact_remaining = -1.0
		_play_state(ground_locomotion_state)

func _step_traversal(delta: float, direction: float) -> void:
	var step := traversal.active
	var running := (direction * step.direction > 0.0 and Input.is_action_pressed("run")
		and not step.crouched and step.technique != TerrainTraversal.CLIMB and stamina.can_run()
		and not run_requires_new_press and ground_locomotion_state in ["run_start", "run"])
	var start := global_position
	var valid := traversal.advance(delta)
	var completed := valid and step.finished()
	var ground_snap := floor_snap_length
	var entry_speed := velocity.x
	# move_and_collide does not refresh CharacterBody2D's floor state. Use the
	# regular snap only at a supported phase or when handing back to locomotion.
	velocity = Vector2.ZERO
	floor_snap_length = 0.0
	move_and_slide()
	floor_snap_length = ground_snap
	if not step.committed() or step.landed() or not valid:
		apply_floor_snap()
	velocity.x = entry_speed
	if running and absf(global_position.x - start.x) > delta:
		stamina.spend_running(delta)
		run_requires_new_press = stamina.is_exhausted()
	else:
		stamina.advance_recovery(delta)
	if traversal.active != step:
		return

	if valid and not completed:
		if step.technique == TerrainTraversal.NARROW_STEP_OVER:
			var rising := step.elapsed < step.top_time
			var animation := "step_up_32" if rising else "step_down"
			var phase := inverse_lerp(0.0, step.top_time, step.elapsed) if rising else (
				inverse_lerp(step.top_time, step.duration, step.elapsed))
			_play_state(animation)
			sprite.pause()
			var count := sprite.sprite_frames.get_frame_count(animation)
			sprite.set_frame_and_progress(mini(count - 1, floori(phase * count)), 0.0)
		elif step.technique in ACTIVE_STEP_ART and not step.crouched and sprite.sprite_frames.has_animation(step.technique):
			_play_state(String(step.technique))
			sprite.pause()
			var count := sprite.sprite_frames.get_frame_count(step.technique)
			# Keep preparation on the source support and follow the capsule's transfer.
			var preparation: float = STEP_PREPARATION_FRAMES.get(step.technique, 1.0)
			var frame: float
			if step.elapsed < step.commit_time:
				frame = preparation * step.elapsed / step.commit_time
			elif STEP_UP_CONTACT_FRAMES.has(step.technique):
				# Time the leading sole's contact to the capsule clearing the lip.
				var contact_frame: float = STEP_UP_CONTACT_FRAMES[step.technique]
				var contact_time := step.times[-2]
				if step.elapsed < contact_time:
					frame = lerpf(preparation, contact_frame, inverse_lerp(step.commit_time, contact_time, step.elapsed))
				else:
					frame = lerpf(contact_frame, float(count), inverse_lerp(contact_time, step.duration, step.elapsed))
			else:
				frame = lerpf(preparation, float(count), inverse_lerp(step.commit_time, step.duration, step.elapsed))
			if step.duration - step.elapsed <= delta:
				frame = count - 1
			sprite.set_frame_and_progress(mini(count - 1, floori(frame)), fposmod(frame, 1.0))
		elif step.technique == TerrainTraversal.CLIMB or (not step.crouched and not step.committed()
			and absf(global_position.x - start.x) < 0.1):
			_play_state("idle")
		else:
			_play_state(_traversal_locomotion(step.direction))
		return

	if step.technique == TerrainTraversal.NARROW_STEP_OVER:
		traversal.report_narrow_end(completed)
	traversal.active = null
	sprite.position = Vector2.ZERO
	if not is_on_floor():
		# Preserve the actual horizontal travel when handing off from a disrupted route.
		velocity.x = (global_position.x - start.x) / delta
		_play_state(_traversal_locomotion(direction) if crouched else _air_state(false))
		return
	if completed and step.height < 0.0:
		stepped_up.emit(-step.height)
		if not death_animation.is_empty() or current_state == "hurt":
			return
	var wants_run := Input.is_action_pressed("run") and stamina.can_run() and not run_requires_new_press
	if direction != 0.0:
		sprite.flip_h = direction < 0.0
	if not crouched:
		ground_locomotion_state = _update_ground_locomotion(direction, wants_run, delta)
	_play_state(_traversal_locomotion(direction))

func _traversal_locomotion(direction: float) -> String:
	if crouched:
		return "crouch_walk" if direction != 0.0 else "crouch_idle"
	return ground_locomotion_state

func _try_start_attack(attack: String) -> bool:
	var settings := melee_attacks.get(attack) as PlayerMeleeAttack
	if settings == null or not stamina.try_consume(settings.stamina_cost):
		return false
	ground_locomotion_state = "idle"
	run_stop_contact_remaining = -1.0
	slowing_to_walk = false
	_play_state(attack)
	return true

func _step_attack(delta: float) -> void:
	stamina.advance_recovery(delta, true)
	if crouched:
		velocity.x = 0.0
	else:
		var frames := sprite.sprite_frames
		var fps := frames.get_animation_speed(current_state)
		# Use the ground braking rate, increasing it if playback ends sooner.
		var deceleration := maxf(run_speed, speed) * maxf(1.0 / RUN_STOP_DURATION, fps / frames.get_frame_count(current_state))
		velocity.x = move_toward(velocity.x, 0.0, deceleration * delta)
	move_and_slide()
	if not is_on_floor():
		_play_state(_air_state(false))
		return
	_sync_attack_hitbox()
	if attack_hitbox_active:
		_apply_attack_hits()

func _sync_attack_hitbox() -> void:
	var active := (
		active_attack != null and sprite.animation == StringName(current_state)
		and sprite.is_playing() and not attack_finished and is_on_floor()
		and sprite.frame >= active_attack.impact_frames.x and sprite.frame <= active_attack.impact_frames.y
	)
	if active and not active_attack.hitbox_overrides.is_empty():
		_update_attack_geometry(sprite.frame)
	_set_attack_hitbox_active(active)

func _update_attack_geometry(frame: int) -> void:
	var size := active_attack.hitbox_size
	var offset := active_attack.hitbox_offset
	if active_attack.hitbox_overrides.has(frame):
		var hitbox: Rect2 = active_attack.hitbox_overrides[frame]
		size = hitbox.size
		offset = hitbox.get_center()
	if sprite.flip_h:
		offset.x = -offset.x
	if attack_hitbox.position != offset:
		attack_hitbox.position = offset
	var rectangle := attack_shape.shape as RectangleShape2D
	if rectangle.size != size:
		rectangle.size = size

func _set_attack_hitbox_active(active: bool) -> void:
	if attack_hitbox_active == active:
		return
	attack_hitbox_active = active
	attack_shape.set_deferred("disabled", not active)

func _apply_attack_hits() -> void:
	# As with the Bark Stalker, query the current pose after movement, without waiting for an Area2D overlap update.
	attack_query.transform = attack_shape.global_transform
	var space := get_world_2d().direct_space_state
	var settings := active_attack
	var attack := StringName(current_state)
	var direction := Vector2.LEFT if sprite.flip_h else Vector2.RIGHT
	for overlap: Dictionary in space.intersect_shape(attack_query):
		if not attack_hitbox_active:
			break
		var receiver := overlap.collider as CombatHurtbox
		if receiver == null or is_ancestor_of(receiver):
			continue
		var target := receiver.get_parent()
		var target_id := target.get_instance_id()
		if hit_targets.has(target_id) or not _has_clear_strike(space, receiver, overlap.shape):
			continue
		hit_targets[target_id] = true
		receiver.take_damage(DamageHit.new(settings.damage, global_position, direction, settings.knockback, self))
		attack_hit.emit(target, settings.damage, attack)

func _has_clear_strike(space: PhysicsDirectSpaceState2D, receiver: CombatHurtbox, shape_index: int) -> bool:
	var owner := receiver.shape_find_owner(shape_index)
	var target_center := receiver.to_global(receiver.shape_owner_get_transform(owner).origin)
	var half_size := (attack_shape.shape as RectangleShape2D).size * 0.5
	var point := attack_shape.to_local(target_center).clamp(-half_size, half_size)
	var to := attack_shape.to_global(point)
	var from := Vector2(global_position.x, to.y)
	if from.is_equal_approx(to):
		return true
	var excluded: Array[RID] = [get_rid()]
	var target := receiver.get_parent() as CollisionObject2D
	if target != null:
		excluded.append(target.get_rid())
	var ray := PhysicsRayQueryParameters2D.create(from, to, collision_mask, excluded)
	ray.hit_from_inside = true
	return space.intersect_ray(ray).is_empty()

func take_damage(hit: DamageHit) -> bool:
	return hurtbox.take_damage(hit)

func _on_damage_received(hit: DamageHit, _applied_damage: int) -> void:
	var facing := -1.0 if sprite.flip_h else 1.0
	var impact_direction := hit.horizontal_direction(global_position)
	var fatal := health.is_dead()
	_cancel_actions()
	var horizontal := absf(hit.knockback.x) if is_finite(hit.knockback.x) else knockback_speed
	var vertical := hit.knockback.y if is_finite(hit.knockback.y) else knockback_vertical
	var push_direction := impact_direction if impact_direction != 0.0 else -facing
	velocity.x = push_direction * horizontal
	velocity.y += vertical
	if fatal:
		velocity.x *= fatal_knockback_multiplier
		_begin_death(impact_direction, facing)
	else:
		_play_state("hurt", true)

func _cancel_actions() -> void:
	traversal.active = null
	attack_requested = &""
	combo_buffered = false
	attack_finished = false
	hit_targets.clear()
	_set_attack_hitbox_active(false)
	ground_locomotion_state = "idle"
	run_start_direction = 0.0
	run_transition_remaining = 0.0
	run_transition_finished = false
	run_stop_contact_remaining = -1.0
	slowing_to_walk = false
	crouch_transition_backwards = false

func _begin_death(impact_direction: float, facing: float) -> void:
	death_animation = "death_2" if impact_direction * facing > 0.0 else "death"
	hurtbox.set_receiving_damage(false)
	_play_state(death_animation if is_on_floor() else _air_state(true))

func _step_knockback(delta: float) -> void:
	move_and_slide()
	velocity.x = move_toward(velocity.x, 0.0, knockback_deceleration * delta)

func _step_death(delta: float) -> void:
	if death_visual_finished:
		# Keep floor contact while removing the corpse from other bodies' collision masks.
		if body_collision.shape != fallen_shape:
			body_collision.shape = fallen_shape
			body_collision.position.y = standing_center_y + (standing_shape.height - fallen_shape.height) * 0.5
			collision_layer = 0
		respawn_remaining = maxf(0.0, respawn_remaining - delta)

	var fell_out := global_position.y > respawn_position.y + fall_respawn_distance
	var delay_elapsed := death_visual_finished and respawn_remaining <= 0.0
	if respawn_requested or (auto_respawn and (fell_out or delay_elapsed)):
		if _try_respawn():
			return

	_step_knockback(delta)
	if current_state != death_animation:
		_play_state(death_animation if is_on_floor() else _air_state(false))

## Queue a manual respawn. Placement is checked during the physics step.
func respawn() -> void:
	if not death_animation.is_empty():
		respawn_requested = true

func _try_respawn() -> bool:
	var collider_transform := body_collision.global_transform
	var standing_center := Vector2(body_collision.position.x, standing_center_y)
	# A slight upward margin avoids treating the supporting floor as an obstruction.
	collider_transform.origin = respawn_position + global_transform.basis_xform(standing_center) + Vector2.UP * safe_margin
	spawn_clearance.transform = collider_transform
	spawn_clearance.collision_mask = collision_mask
	if not get_world_2d().direct_space_state.intersect_shape(spawn_clearance, 1).is_empty():
		return false

	_cancel_actions()
	death_animation = ""
	death_visual_finished = false
	respawn_remaining = 0.0
	respawn_requested = false
	velocity = Vector2.ZERO
	global_position = respawn_position
	reset_physics_interpolation()
	collision_layer = initial_collision_layer
	_set_crouched(false)
	hurtbox.set_receiving_damage(true)
	sprite.flip_h = initial_flip_h
	_play_state("idle", true)
	run_requires_new_press = false
	stamina.restore_full()
	health.reset_health(respawn_health_ratio)
	return true

func _update_crouch(wants_crouch: bool, direction: float) -> bool:
	var stay_low := wants_crouch or (crouched and not _can_stand())
	var entering := current_state == "crouch_enter"
	if (entering or current_state == "crouch_exit") and sprite.is_playing():
		var backwards := entering != stay_low
		if backwards != crouch_transition_backwards:
			_set_crouched(stay_low)
			# Reverse the visible sequence in place when the command changes mid-transition.
			var frame := sprite.frame
			var progress := sprite.frame_progress
			sprite.play(current_state, -1.0 if backwards else 1.0, backwards)
			sprite.set_frame_and_progress(frame, progress)
			crouch_transition_backwards = backwards
		return true

	if stay_low and crouched:
		_play_state("crouch_walk" if direction != 0.0 else "crouch_idle")
	elif stay_low != crouched:
		_set_crouched(stay_low)
		crouch_transition_backwards = false
		_play_state("crouch_enter" if stay_low else "crouch_exit", true)
		return true
	return stay_low

func _update_crouch_velocity(direction: float, delta: float) -> void:
	var target := direction * speed * crouch_speed_ratio
	if current_state == "crouch_enter" and not crouch_transition_backwards:
		var frames := sprite.sprite_frames
		var fps := frames.get_animation_speed("crouch_enter")
		var frame_count := frames.get_frame_count("crouch_enter")
		var deceleration := maxf(run_speed, speed) * fps / frame_count
		velocity.x = move_toward(velocity.x, target, deceleration * delta)
	else:
		velocity.x = target

func _can_stand() -> bool:
	var clearance_offset := Vector2(0.0, standing_shape.radius - standing_shape.height * 0.5)
	stand_clearance.transform = body_collision.global_transform.translated_local(clearance_offset)
	stand_clearance.collision_mask = collision_mask
	return get_world_2d().direct_space_state.intersect_shape(stand_clearance, 1).is_empty()

func _set_crouched(next_crouched: bool) -> void:
	crouched = next_crouched
	var shape := crouched_shape if crouched else standing_shape
	body_collision.shape = shape
	body_collision.position.y = standing_center_y + (standing_shape.height - shape.height) * 0.5
	var hurtbox_shape := crouched_hurtbox if crouched else standing_hurtbox
	hurtbox_collision.shape = hurtbox_shape
	hurtbox_collision.position.y = hurtbox_center_y + (standing_hurtbox.height - hurtbox_shape.height) * 0.5

func _air_state(jumping: bool) -> String:
	if velocity.y < -jump_apex_speed_margin:
		return "jump_rise"
	# Only a rising jump passes through the apex. Stepping off a ledge
	# starts in fall even while vertical speed is still close to zero.
	if velocity.y <= jump_apex_speed_margin and (jumping or current_state in ["jump_rise", "jump_apex"]):
		return "jump_apex"
	return "jump_fall"

func _update_ground_locomotion(direction: float, wants_to_run: bool, delta: float) -> String:
	if direction == 0.0:
		var should_brake := slowing_to_walk or ground_locomotion_state in RUN_STATES
		slowing_to_walk = false
		if should_brake:
			return _brake_to_idle(delta)
		velocity.x = 0.0
		return "idle"

	var was_waiting_for_contact := run_stop_contact_remaining >= 0.0
	run_stop_contact_remaining = -1.0
	if wants_to_run:
		slowing_to_walk = false
		return _accelerate_to_run(direction, was_waiting_for_contact, delta)

	var walk_target := direction * speed
	if slowing_to_walk or ground_locomotion_state in RUN_STATES:
		var deceleration := maxf(run_speed, speed) / RUN_STOP_DURATION
		velocity.x = move_toward(velocity.x, walk_target, deceleration * delta)
		slowing_to_walk = not is_equal_approx(velocity.x, walk_target)
	else:
		velocity.x = walk_target
	return "walk"

func _accelerate_to_run(direction: float, was_waiting_for_contact: bool, delta: float) -> String:
	var run_target := direction * run_speed
	if ground_locomotion_state == "run" and velocity.x * direction > 0.0 and not was_waiting_for_contact:
		velocity.x = run_target
		return "run"

	var turning := ground_locomotion_state == "run_start" and signf(direction) != run_start_direction
	if ground_locomotion_state != "run_start" or turning:
		run_start_direction = signf(direction)
		_begin_run_transition(RUN_START_DURATION)
		if turning and current_state == "run_start":
			sprite.set_frame_and_progress(0, 0.0)
			sprite.play("run_start")
	elif _run_transition_done():
		velocity.x = run_target
		return "run"
	_step_run_transition(run_target, delta)
	return "run_start"

func _brake_to_idle(delta: float) -> String:
	if ground_locomotion_state == "run_stop":
		if _run_transition_done():
			velocity.x = 0.0
			return "idle"
	elif is_zero_approx(velocity.x):
		return "idle"
	else:
		if ground_locomotion_state == "run":
			if run_stop_contact_remaining < 0.0:
				run_stop_contact_remaining = _time_until_run_contact()
			if run_stop_contact_remaining > 0.0:
				var step := minf(run_stop_contact_remaining, delta)
				var braking_time := RUN_STOP_DURATION + run_stop_contact_remaining
				velocity.x = move_toward(velocity.x, 0.0, absf(velocity.x) * step / braking_time)
				run_stop_contact_remaining -= step
				return "run"
		run_stop_contact_remaining = -1.0
		_begin_run_transition(RUN_STOP_DURATION)
	_step_run_transition(0.0, delta)
	return "run_stop"

func _time_until_run_contact() -> float:
	# Frames 4 and 8 are airborne poses. The next frame starts a new contact.
	if sprite.animation == &"run" and sprite.is_playing() and sprite.frame % 4 == 3:
		return (1.0 - sprite.frame_progress) * RUN_FRAME_DURATION
	return 0.0

func _begin_run_transition(duration: float) -> void:
	run_transition_remaining = duration
	run_transition_finished = false

func _step_run_transition(target: float, delta: float) -> void:
	var time_left := maxf(delta, run_transition_remaining)
	velocity.x = move_toward(velocity.x, target, absf(target - velocity.x) * delta / time_left)
	run_transition_remaining -= delta

func _run_transition_done() -> bool:
	# The deadline also releases the state if playback fails to emit its signal.
	return run_transition_remaining <= 0.0 and (
		current_state != ground_locomotion_state or run_transition_finished
		or run_transition_remaining <= -RUN_FRAME_DURATION
	)

func _on_animation_finished() -> void:
	if sprite.animation != StringName(current_state):
		return
	if not death_animation.is_empty():
		if current_state == death_animation and not death_visual_finished:
			death_visual_finished = true
			respawn_remaining = respawn_delay
	elif active_attack != null:
		attack_finished = true
		_set_attack_hitbox_active(false)
	elif current_state == "run_start" or current_state == "run_stop":
		run_transition_finished = true

func _play_state(next_state: String, restart: bool = false) -> void:
	if next_state == current_state:
		if not restart:
			return
		sprite.stop()
	if active_attack != null:
		combo_buffered = false
		attack_finished = false
		hit_targets.clear()
		_set_attack_hitbox_active(false)
	active_attack = melee_attacks.get(next_state) as PlayerMeleeAttack
	if active_attack != null:
		_update_attack_geometry(0)
	if next_state in NORMALIZED_SPRITE_STATES:
		# Align the centered 512 px texture's pivot (256, 448) to the body's feet.
		sprite.position = Vector2.ZERO
		sprite.scale = Vector2(0.515, 0.515)
		sprite.offset = Vector2(0, -192)
	elif current_state in NORMALIZED_SPRITE_STATES:
		sprite.position = legacy_sprite_position
		sprite.scale = legacy_sprite_scale
		sprite.offset = legacy_sprite_offset
	current_state = next_state
	var frames := sprite.sprite_frames
	if frames != null and frames.has_animation(next_state) and frames.get_frame_count(next_state) > 0:
		sprite.play(next_state)
	else:
		sprite.stop()
		if frames != null and frames.has_animation(next_state):
			sprite.animation = next_state
		else:
			sprite.visible = false
		return
	sprite.visible = true
	if active_attack != null:
		_sync_attack_hitbox()
