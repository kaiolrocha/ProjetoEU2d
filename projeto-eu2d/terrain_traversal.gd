extends RefCounted

const Config := preload("res://terrain_traversal_config.gd")
const MICRO := &"adjusted_locomotion"
const HAZARDS := &"terrain_traversal_hazard"
const FLAT_NORMAL := 0.98
const HEIGHT_EPSILON := 0.02
const OCCUPANCY_SAMPLE := 4.0

# Zero-based frame positions: commitment, weight transfer, release of the old support.
# On descent the leading foot reaches forward before the body leaves the lip.
const EVENTS := {
	&"step_up": Vector3(1.2, 3, 4),
	&"high_step_up": Vector3(1.15, 4, 5),
	&"micro_step_down": Vector3(1.15, 2, 2),
	&"step_down": Vector3(1.8, 3, 3),
	&"high_step_down": Vector3(3, 4, 5),
}
const UP_CONTACT := {&"step_up": 2.0, &"high_step_up": 3.0}
const DESCENT_TIMES := {
	&"micro_step_down": Vector2(1.95, 2.95),
	&"step_down": Vector2(2.75, 4.25),
	&"high_step_down": Vector2(3.9, 6.15),
}

# Sole landmarks on the normalized canvas, starting at the contact frame.
# The visible leading boot is tracked without inferring left/right anatomy.
const LEADING_SOLE := {
	&"step_up": [Vector2(315, 410), Vector2(317, 420), Vector2(301, 411)],
	&"high_step_up": [Vector2(335, 378), Vector2(322, 401), Vector2(314, 401), Vector2(313, 402), Vector2(301, 405)],
	&"micro_step_down": [Vector2(322, 440), Vector2(315, 446), Vector2(290, 444)],
	&"step_down": [Vector2(315, 437), Vector2(290, 445), Vector2(286, 444)],
	&"high_step_down": [Vector2(310, 451), Vector2(281, 446), Vector2(282, 446), Vector2(280, 443)],
}

class Step:
	var technique: StringName
	var source: Vector2
	var landing: Vector2
	var foot_anchor: Vector2
	var landing_rid: RID
	var touchdown_surface: Vector2
	var direction: float
	var height: float
	var start: Vector2
	var contact: Vector2
	var departure: Vector2
	var corner: Vector2
	var touchdown: Vector2
	var finish: Vector2
	var frames: float
	var fps: float
	var elapsed_frames := 0.0
	var events: Vector3
	var corner_frame: float
	var touchdown_frame: float

	func committed() -> bool:
		return elapsed_frames >= events.x

	func landed() -> bool:
		return elapsed_frames >= touchdown_frame

	func departure_frame() -> float:
		return lerpf(events.x, corner_frame, inverse_lerp(contact.x, corner.x, departure.x)) if height > 0.0 else events.x

	func point_at(frame: float) -> Vector2:
		if frame <= events.x:
			return start.lerp(contact, frame / events.x)
		var leaving := departure_frame()
		if frame <= leaving:
			return contact.lerp(departure, inverse_lerp(events.x, leaving, frame))
		if frame <= corner_frame:
			return departure.lerp(corner, inverse_lerp(leaving, corner_frame, frame))
		if frame <= touchdown_frame:
			return corner.lerp(touchdown, inverse_lerp(corner_frame, touchdown_frame, frame))
		return touchdown.lerp(finish, inverse_lerp(touchdown_frame, frames, frame))

var active: Step
var config: Config
var _body: CharacterBody2D
var _collision: CollisionShape2D
var _capsule: CapsuleShape2D
var _ray := PhysicsRayQueryParameters2D.new()
var _occupancy := PhysicsShapeQueryParameters2D.new()

func _init(body: CharacterBody2D, shape: CollisionShape2D, settings: Config) -> void:
	_body = body
	_collision = shape
	_capsule = shape.shape as CapsuleShape2D
	config = settings
	_ray.exclude = [body.get_rid()]
	_occupancy.exclude = [body.get_rid()]
	# Ignore contact with the outer skin when checking one-way geometry, which
	# test_move can legitimately skip on its pass-through side.
	var inset := maxf(body.safe_margin * 2.0, 0.2)
	var inner := _capsule.duplicate() as CapsuleShape2D
	inner.radius -= inset
	inner.height -= 2.0 * inset
	_occupancy.shape = inner

func classify(height: float) -> StringName:
	var size := absf(height) - HEIGHT_EPSILON
	if size <= config.support_tolerance:
		return &""
	if height < 0.0 and size > config.high_step_up_limit:
		return &""
	if height > 0.0 and size > config.high_step_down_limit:
		return &""
	if size <= config.micro_tolerance:
		return MICRO
	if height < 0.0:
		return &"step_up" if size <= config.step_up_limit else &"high_step_up"
	if size <= config.micro_step_down_limit:
		return &"micro_step_down"
	return &"step_down" if size <= config.step_down_limit else &"high_step_down"

func probe(direction: float, frames: SpriteFrames) -> Step:
	if not config.enabled or not _body.get_platform_velocity().is_zero_approx():
		return null
	var origin := _body.global_position
	var feet_offset := _collision.global_position.y - origin.y + _capsule.height * _collision.global_scale.y * 0.5
	var feet := origin + Vector2.DOWN * feet_offset
	var current := _support_at(feet.x, feet.y, _body.floor_snap_length + config.clearance)
	if current.is_empty():
		return null
	var ground: Vector2 = current.position
	var radius := _capsule.radius * _collision.global_scale.x
	var gap := maxf(config.clearance, _body.safe_margin * 3.0)
	var face := _cast(ground + Vector2.UP * gap,
		ground + Vector2(direction * (radius + config.look_ahead), -gap))
	var rise_reference := ground.y
	if not face.is_empty() and face.normal.y < -FLAT_NORMAL:
		# Look past a shallow ramp for an actual riser. The ramp itself stays
		# with move_and_slide, and its height is excluded from the step.
		var ramp_clearance := gap + (radius + config.look_ahead) * 0.21
		face = _cast(ground + Vector2.UP * ramp_clearance,
			ground + Vector2(direction * (radius + config.look_ahead), -ramp_clearance))
		if not face.is_empty() and absf(face.normal.x) >= 0.9:
			var ramp := _support_at(face.position.x - direction * gap * 2.0,
				ground.y - ramp_clearance, ramp_clearance + gap)
			if not ramp.is_empty():
				rise_reference = ramp.position.y
	var lip: float
	var landing: Dictionary
	var step := Step.new()
	if not face.is_empty():
		var normal: Vector2 = face.normal
		if normal.x * direction >= -0.9 or not _is_terrain(face):
			return null
		lip = face.position.x
		landing = _support_at(lip + direction * gap * 2.0, rise_reference - config.high_step_up_limit,
			config.high_step_up_limit + gap)
		if landing.is_empty() or landing.rid != face.rid:
			return null
		var approach := maxf(0.0, (lip - origin.x) * direction - radius - gap - 4.0)
		step.contact = origin if not is_equal_approx(rise_reference, ground.y) else origin + Vector2.RIGHT * direction * approach
		step.departure = step.contact
		step.corner = Vector2(lip - direction * (radius + gap), landing.position.y - feet_offset - gap)
		step.landing = Vector2(lip + direction * config.minimum_depth, landing.position.y)
	else:
		# Locate the first edge within the look-ahead. The near-side sample
		# prevents a second drop or a ramp farther ahead from setting the height.
		var near := 0.0
		var far := config.look_ahead
		if not _support_at(ground.x + direction * far, ground.y, config.support_tolerance).is_empty():
			return null
		for i in 6:
			var sample := (near + far) * 0.5
			if _support_at(ground.x + direction * sample, ground.y, config.support_tolerance).is_empty():
				far = sample
			else:
				near = sample
		lip = ground.x + direction * far
		landing = _support_at(lip + direction * gap * 2.0, ground.y, config.high_step_down_limit + gap)
		if landing.is_empty() or landing.position.y <= ground.y:
			return null
		step.contact = Vector2(lip - direction * gap, origin.y)
		step.departure = Vector2(lip + direction * radius * 0.55, origin.y)
		var initial_drop := minf(radius * 0.3, (landing.position.y - ground.y) * 0.4)
		step.corner = Vector2(lip + direction * (radius + gap), origin.y + initial_drop)
		step.landing = Vector2(lip + direction * (radius + gap + gap * 2.0), landing.position.y)
	step.height = landing.position.y - rise_reference
	step.technique = classify(step.height)
	if step.technique.is_empty():
		return null
	step.direction = direction
	step.start = origin
	step.source = ground
	step.foot_anchor = Vector2(lip + direction * (5.0 if step.height < 0.0 else radius * 1.4), landing.position.y)
	var touchdown_surface := step.landing
	# Continue forward during the descent when the first lower tread is deep
	# enough. Short treads keep the near landing so the next step stays distinct.
	if step.height > 0.0 and _landing_depth_valid(step.landing):
		var distance := config.look_ahead * (0.5 if step.technique == MICRO else 1.0)
		var extended := step.landing + Vector2.RIGHT * direction * distance
		if _landing_depth_valid(extended):
			var extended_finish := extended - Vector2.DOWN * (feet_offset + _body.safe_margin)
			if _clear(step.corner, extended_finish):
				step.landing = extended
				var midpoint := touchdown_surface.lerp(extended, 0.5)
				if _landing_depth_valid(midpoint):
					touchdown_surface = midpoint
	step.touchdown = touchdown_surface - Vector2.DOWN * (feet_offset + _body.safe_margin)
	step.touchdown_surface = touchdown_surface
	step.finish = step.landing - Vector2.DOWN * (feet_offset + _body.safe_margin)
	var support := _support_at(step.landing.x, step.landing.y, config.support_tolerance)
	if support.is_empty() or not _landing_depth_valid(step.landing):
		return null
	step.landing_rid = support.rid
	if step.technique == MICRO:
		step.frames = 4.0
		step.fps = step.frames / config.micro_adjustment_time
		step.events = Vector3(1.5, 2.0, 2.5)
	else:
		step.frames = frames.get_frame_count(step.technique)
		step.fps = frames.get_animation_speed(step.technique)
		step.events = EVENTS[step.technique]
	var times: Vector2 = DESCENT_TIMES.get(step.technique, Vector2(step.events.z, step.frames))
	if step.height > 0.0 and step.technique == MICRO:
		times = Vector2(2.4, 3.5)
	step.corner_frame = times.x
	step.touchdown_frame = times.y
	if (not _clear(step.start, step.contact) or not _clear(step.contact, step.departure) or not _clear(step.departure, step.corner)
		or not _clear(step.corner, step.touchdown) or not _clear(step.touchdown, step.finish)):
		return null
	return step

func begin(step: Step) -> void:
	active = step
	_debug("início")

func visual_offset(scale: Vector2) -> Vector2:
	var anchors: Array = LEADING_SOLE.get(active.technique, [])
	if anchors.is_empty() or config.visual_offset_limit <= 0.0:
		return Vector2.ZERO
	var ascending := active.height < 0.0
	var anchor_start := 2.0 if ascending else active.events.x
	var age := active.elapsed_frames - anchor_start
	var blend_start := -0.35 if ascending else 0.0
	if age <= blend_start:
		return Vector2.ZERO
	var contact_age := maxf(age, 0.0)
	var index := mini(floori(contact_age), anchors.size() - 1)
	var next := mini(index + 1, anchors.size() - 1)
	var local: Vector2 = (anchors[index].lerp(anchors[next], fposmod(contact_age, 1.0)) - Vector2(256, 448)) * scale
	local.x *= active.direction
	var correction := active.foot_anchor - _body.global_position - local
	var weight := minf(smoothstep(blend_start, 0.0 if ascending else 0.75, age),
		1.0 - smoothstep(active.events.z, active.frames, active.elapsed_frames))
	# Keep the sole aligned vertically first. Any remaining correction is
	# available for keeping the boot near its horizontal contact point.
	var limit := config.visual_offset_limit
	correction.y = clampf(correction.y, -limit, limit)
	var horizontal_limit := sqrt(maxf(0.0, limit * limit - correction.y * correction.y))
	correction.x = clampf(correction.x, -horizontal_limit, horizontal_limit)
	return correction * weight

## Advances every crossed path segment, even when a single tick spans several frames.
func advance(delta: float, running: bool) -> bool:
	var landing := _support_at(active.landing.x, active.landing.y, config.support_tolerance)
	if (landing.is_empty() or landing.rid != active.landing_rid or not _landing_depth_valid(active.landing)
		or (not active.landed() and active.touchdown_surface != active.landing and not _landing_depth_valid(active.touchdown_surface))
		or (not active.committed() and _support_at(active.source.x, active.source.y, config.support_tolerance).is_empty())):
		_debug("apoio perdido")
		return false
	var old_frame := active.elapsed_frames
	var rate := config.playback_rate * (config.run_rate if running else 1.0)
	var next_frame := minf(active.frames, old_frame + delta * active.fps * rate)
	for frame: float in [active.events.x, active.departure_frame(), active.corner_frame, active.touchdown_frame, next_frame]:
		if frame <= active.elapsed_frames or frame > next_frame:
			continue
		var target := active.point_at(frame)
		if not _clear(_body.global_position, target):
			_debug("trajetória bloqueada")
			return false
		var motion := target - _body.global_position
		if not motion.is_zero_approx():
			_body.move_and_collide(motion, false, _body.safe_margin)
		if _body.global_position.distance_to(target) > config.support_tolerance:
			_debug("movimento interrompido")
			return false
		active.elapsed_frames = frame
	if config.debug_events:
		var lead_contact: float = UP_CONTACT.get(active.technique, active.touchdown_frame)
		var timeline := [Vector2(active.events.x, 0), Vector2(active.events.y, 1), Vector2(active.events.z, 2), Vector2(lead_contact, 3)]
		timeline.sort_custom(func(a: Vector2, b: Vector2) -> bool: return a.x < b.x or (a.x == b.x and a.y < b.y))
		for event: Vector2 in timeline:
			if old_frame < event.x and next_frame >= event.x:
				_debug(["comprometimento", "transferência", "liberação", "contato líder"][int(event.y)])
	return true

func _landing_depth_valid(point: Vector2) -> bool:
	for offset: float in [-config.minimum_depth * 0.5, 0.0, config.minimum_depth * 0.5]:
		var support := _support_at(point.x + offset, point.y, config.support_tolerance)
		if support.is_empty() or absf(support.position.y - point.y) > config.support_tolerance:
			return false
	return true

func _support_at(x: float, y: float, below: float) -> Dictionary:
	var hit := _cast(Vector2(x, y - config.clearance), Vector2(x, y + below + HEIGHT_EPSILON))
	if hit.is_empty() or hit.normal.y > -FLAT_NORMAL or not _is_terrain(hit):
		return {}
	return hit

func _cast(from: Vector2, to: Vector2) -> Dictionary:
	_ray.from = from
	_ray.to = to
	_ray.collision_mask = _body.collision_mask
	return _body.get_world_2d().direct_space_state.intersect_ray(_ray)

func _is_terrain(hit: Dictionary) -> bool:
	var collider: Object = hit.collider
	if collider is StaticBody2D and not collider is AnimatableBody2D:
		return (not collider.is_in_group(&"no_auto_step_up") and not collider.is_in_group(HAZARDS)
			and collider.constant_linear_velocity.is_zero_approx() and is_zero_approx(collider.constant_angular_velocity)
			and not collider.is_shape_owner_one_way_collision_enabled(collider.shape_find_owner(hit.shape)))
	if (collider is TileMapLayer and not collider.use_kinematic_bodies and collider.physics_quadrant_size == 1
		and not collider.is_in_group(&"no_auto_step_up") and not collider.is_in_group(HAZARDS)):
		var tile: TileData = collider.get_cell_tile_data(collider.get_coords_for_body_rid(hit.rid))
		if tile == null:
			return false
		for layer in collider.tile_set.get_physics_layers_count():
			for polygon in tile.get_collision_polygons_count(layer):
				if tile.is_collision_polygon_one_way(layer, polygon):
					return false
		return true
	return false

func _clear(from: Vector2, to: Vector2) -> bool:
	var motion := to - from
	if not motion.is_zero_approx() and _body.test_move(
		_body.global_transform.translated(from - _body.global_position), motion, null, _body.safe_margin):
		return false
	var shape_transform := _collision.global_transform.translated(from - _body.global_position)
	if _crosses_hazard(shape_transform, motion):
		return false
	var samples := maxi(1, ceili(motion.length() / OCCUPANCY_SAMPLE))
	_occupancy.collision_mask = _body.collision_mask
	var space := _body.get_world_2d().direct_space_state
	for index in range(1, samples + 1):
		_occupancy.transform = shape_transform.translated(motion * (float(index) / samples))
		if not space.intersect_shape(_occupancy, 1).is_empty():
			return false
	return true

func _crosses_hazard(from: Transform2D, motion: Vector2) -> bool:
	for hazard in _body.get_tree().get_nodes_in_group(HAZARDS):
		var area := hazard as Area2D
		if area == null or not area.monitoring:
			continue
		for owner in area.get_shape_owners():
			if area.is_shape_owner_disabled(owner):
				continue
			var shape_transform := area.global_transform * area.shape_owner_get_transform(owner)
			for index in area.shape_owner_get_shape_count(owner):
				var shape := area.shape_owner_get_shape(owner, index)
				if _capsule.collide_with_motion(from, motion, shape, shape_transform, Vector2.ZERO):
					return true
	return false

func _debug(event: String) -> void:
	if config.debug_events:
		print("Terrain Traversal ", event, " ", active.technique, " ", active.height, " u, direção ", active.direction)
