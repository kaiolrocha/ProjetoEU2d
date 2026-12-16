extends RefCounted

const Config := preload("res://player/terrain_traversal_config.gd")
const MICRO := &"adjusted_locomotion"
const LOW_STEP_UP := &"step_up_low"
const MID_STEP_UP := &"step_up_mid"
const TOP_STEP_UP := &"step_up_32"
const HIGH_STEP_UP := &"high_step_up"
const HIGH_STEP_DOWN := &"high_step_down"
const TALL_STEP_UP := &"tall_step_up"
const TALL_STEP_DOWN := &"tall_step_down"
const LOW_STEP_UP_LIMIT := 12.0
const MID_STEP_UP_LIMIT := 24.0
const HIGH_STEP_ART_LIMIT := 42.0
const EDGE := &"edge_drop"
const CLIMB := &"assisted_climb"
const NARROW_STEP_OVER := &"narrow_step_over_mid"
const HAZARDS := &"terrain_traversal_hazard"
const FLAT_NORMAL := 0.98
const HEIGHT_EPSILON := 0.02
const OCCUPANCY_SAMPLE := 4.0

class Step:
	var technique: StringName
	var source: Vector2
	var support: Vector2
	var support_rid: RID
	var direction: float
	var height: float
	var crouched: bool
	var points := PackedVector2Array()
	var times := PackedFloat32Array()
	var elapsed := 0.0
	var commit_time := 0.0
	var duration := 0.0
	var width := 0.0
	var top := Vector2.ZERO
	var top_rid := RID()
	var top_time := 0.0
	var leave_top_time := 0.0

	func add_point(point: Vector2, horizontal: float, vertical: float) -> void:
		if not points.is_empty():
			var motion := (point - points[-1]).abs()
			if motion.length_squared() < 0.0001:
				return
			duration += maxf(motion.x / horizontal, motion.y / vertical)
		points.append(point)
		times.append(duration)

	func hold(seconds: float) -> void:
		if seconds > 0.0:
			duration += seconds
			points.append(points[-1])
			times.append(duration)

	func committed() -> bool:
		return elapsed >= commit_time - 0.00001

	func landed() -> bool:
		return technique != EDGE and finished()

	func finished() -> bool:
		return elapsed >= duration - 0.00001

var active: Step
var config: Config
var _body: CharacterBody2D
var _collision: CollisionShape2D
var _occupancy_shape: CapsuleShape2D
var _ray := PhysicsRayQueryParameters2D.new()
var _occupancy := PhysicsShapeQueryParameters2D.new()

func _init(body: CharacterBody2D, shape: CollisionShape2D, settings: Config) -> void:
	_body = body
	_collision = shape
	config = settings
	_ray.exclude = [body.get_rid()]
	_occupancy.exclude = [body.get_rid()]

func classify(height: float) -> StringName:
	var size := absf(height) - HEIGHT_EPSILON
	if size <= config.support_tolerance:
		return &""
	if height < 0.0 and size > config.high_step_up_limit:
		return &""
	if height > 0.0 and size > config.high_step_down_limit:
		return EDGE
	if size <= config.micro_tolerance:
		return MICRO
	if height < 0.0:
		if size <= config.step_up_limit:
			if size <= LOW_STEP_UP_LIMIT:
				return LOW_STEP_UP
			return MID_STEP_UP if size <= MID_STEP_UP_LIMIT else TOP_STEP_UP
		return HIGH_STEP_UP if size <= HIGH_STEP_ART_LIMIT else TALL_STEP_UP
	if size <= config.micro_step_down_limit:
		return &"micro_step_down"
	if size <= config.step_down_limit:
		return &"step_down"
	return HIGH_STEP_DOWN if size <= HIGH_STEP_ART_LIMIT else TALL_STEP_DOWN

func probe(direction: float, speed: float, crouched: bool, climb_pressed := false, walking := false) -> Step:
	if not config.enabled or is_zero_approx(direction) or not _body.get_platform_velocity().is_zero_approx():
		return null
	var capsule := _collision.shape as CapsuleShape2D
	var origin := _body.global_position
	var feet_offset := _collision.global_position.y - origin.y + capsule.height * absf(_collision.global_scale.y) * 0.5
	var current := _support_at(origin.x, origin.y + feet_offset, _body.floor_snap_length + config.clearance)
	if current.is_empty():
		return null
	var radius := capsule.radius * absf(_collision.global_scale.x)
	var gap := maxf(config.clearance, _body.safe_margin * 3.0)
	var ground: Vector2 = current.position
	var face := _cast(ground + Vector2.UP * gap, ground + Vector2(direction * (radius + config.look_ahead), -gap))
	var rise_reference := ground.y
	if not face.is_empty() and face.normal.y < -FLAT_NORMAL:
		# Keep ramps in normal movement, but measure a riser from the slope at its foot.
		var ramp_clearance := gap + (radius + config.look_ahead) * 0.21
		face = _cast(ground + Vector2.UP * ramp_clearance,
			ground + Vector2(direction * (radius + config.look_ahead), -ramp_clearance))
		if not face.is_empty() and absf(face.normal.x) >= 0.9:
			var ramp := _support_at(face.position.x - direction * gap * 2.0,
				ground.y - ramp_clearance, ramp_clearance + gap)
			if not ramp.is_empty():
				rise_reference = ramp.position.y
	var step := Step.new()
	step.direction = direction
	step.source = ground
	step.crouched = crouched
	step.points.append(origin)
	step.times.append(0.0)
	if not face.is_empty():
		if face.normal.x * direction >= -0.9 or not _is_terrain(face):
			return null
		if not _plan_rise(step, face, rise_reference, feet_offset, radius, gap, speed, climb_pressed):
			return null
		if walking and step.technique == TOP_STEP_UP and absf(step.height + 32.0) <= HEIGHT_EPSILON:
			_try_narrow_step_over(step, face, feet_offset, radius, gap, speed)
	elif climb_pressed or not _plan_descent(step, feet_offset, radius, gap, speed):
		return null
	for i in range(1, step.points.size()):
		if not _clear(step.points[i - 1], step.points[i]):
			return null
	return step

func _try_narrow_step_over(step: Step, face: Dictionary, feet_offset: float, radius: float,
		gap: float, speed: float) -> void:
	var direction := step.direction
	var lip: Vector2 = face.position
	var middle_y := step.source.y + step.height * 0.5
	var back := _cast(Vector2(lip.x + direction * (16.0 + gap), middle_y),
		Vector2(lip.x + direction * gap, middle_y))
	if back.is_empty() or back.rid != face.rid or back.shape != face.shape or back.normal.x * direction < 0.9:
		return
	var width: float = (back.position.x - lip.x) * direction
	if width < 10.0 - HEIGHT_EPSILON or width > 16.0 + HEIGHT_EPSILON:
		return
	var top := _at_level(step.support.x, step.support.y)
	if top.is_empty() or top.rid != face.rid or top.shape != face.shape:
		return
	var descent := Step.new()
	descent.direction = direction
	descent.source = step.support
	descent.add_point(step.points[-1], speed, speed)
	if not _plan_descent(descent, feet_offset, radius, gap, speed) or descent.technique == EDGE:
		return
	if absf(descent.support.y - step.source.y) > HEIGHT_EPSILON:
		return
	for i in range(1, descent.points.size()):
		if not _clear(descent.points[i - 1], descent.points[i]):
			return
	step.technique = NARROW_STEP_OVER
	step.width = width
	step.top = step.support
	step.top_rid = step.support_rid
	step.top_time = step.duration
	step.leave_top_time = step.duration + descent.commit_time
	for i in range(1, descent.points.size()):
		step.points.append(descent.points[i])
		step.times.append(step.duration + descent.times[i])
	step.duration += descent.duration
	step.support = descent.support
	step.support_rid = descent.support_rid

func _plan_rise(step: Step, face: Dictionary, ground_y: float, feet_offset: float, radius: float,
		gap: float, speed: float, climb_pressed: bool) -> bool:
	var direction := step.direction
	var lip: float = face.position.x
	var max_rise := config.crouched_step_limit if step.crouched else config.high_step_up_limit
	if climb_pressed and not step.crouched:
		max_rise = config.climb_limit
	var top := _support_at(lip + direction * gap * 2.0, ground_y - max_rise, max_rise + gap)
	if top.is_empty() or top.rid != face.rid:
		return false
	step.height = top.position.y - ground_y
	if -step.height > max_rise + HEIGHT_EPSILON:
		return false
	var climbing := climb_pressed and -step.height > config.high_step_up_limit + HEIGHT_EPSILON
	if climb_pressed and not climbing:
		return false
	step.technique = CLIMB if climbing else classify(step.height)
	if step.technique.is_empty():
		return false
	var desired_depth := config.climb_support_depth if climbing else 12.0
	# A short lip still supports the rounded foot when its centre reaches the top.
	var finish_x := lip + direction * desired_depth
	var support := _at_level(finish_x, top.position.y)
	var narrow := support.is_empty() and not climbing
	if narrow:
		finish_x = lip + direction * gap * 3.0
		support = _at_level(finish_x, top.position.y)
	if support.is_empty() or (climbing and _at_level(lip + direction * desired_depth * 1.5, top.position.y).is_empty()):
		return false
	step.support = support.position
	step.support_rid = support.rid
	var origin := step.points[0]
	var approach_x := lip - direction * (radius + gap)
	if not is_equal_approx(ground_y, step.source.y) or (approach_x - origin.x) * direction < 0.0:
		approach_x = origin.x
	var top_y: float = support.position.y - feet_offset
	var tall := -step.height > HIGH_STEP_ART_LIMIT
	var horizontal := speed * (config.tall_speed_ratio if tall else config.shallow_speed_ratio)
	var vertical := 250.0 if climbing else (460.0 if narrow else clampf(horizontal * 1.55, 275.0, 465.0))
	step.add_point(Vector2(approach_x, origin.y), speed, vertical)
	if climbing:
		step.hold(config.climb_preparation)
	elif tall and step.duration < 0.055:
		step.hold(0.055 - step.duration)
	step.commit_time = step.duration
	var knee_y := minf(origin.y, top_y + radius * 0.42)
	step.add_point(Vector2(approach_x, knee_y), horizontal, vertical)
	var corner_x := lip - direction * radius * 0.5
	if (corner_x - approach_x) * direction < 0.0:
		corner_x = approach_x
	step.add_point(Vector2(corner_x, top_y - gap), horizontal, vertical)
	step.add_point(Vector2(finish_x, top_y - _body.safe_margin), horizontal, vertical)
	return true

## Só estende o snap quando há uma rampa de teste contínua sob o próximo
## passo. Um degrau, vão ou plataforma comum conserva o alcance original.
func slope_snap(motion_x: float) -> float:
	var normal := _body.get_floor_normal()
	if is_zero_approx(motion_x):
		return _body.floor_snap_length
	var reach := absf(motion_x) + 1.0
	var feet := _body.global_position + Vector2(motion_x, 0)
	var next := _cast(feet + Vector2.UP, feet + Vector2.DOWN * (reach + 8.0))
	if not next.is_empty():
		if next.collider.is_in_group(&"elyndor_slope"):
			return reach
		# Ao sair do declive o centro da cápsula já passou da junta, mas
		# o contato ainda fica no módulo anterior, até um raio atrás.
		if normal.x * motion_x > 0.001 and next.collider.is_in_group(&"elyndor_surface"):
			return reach
	return _body.floor_snap_length

func _plan_descent(step: Step, feet_offset: float, radius: float, gap: float, speed: float) -> bool:
	var origin := step.points[0]
	var ground := step.source
	var direction := step.direction
	var far := config.look_ahead
	if not _at_level(ground.x + direction * far, ground.y).is_empty():
		return false
	var near := 0.0
	for i in 7:
		var sample := (near + far) * 0.5
		if _at_level(ground.x + direction * sample, ground.y).is_empty():
			far = sample
		else:
			near = sample
	var lip := ground.x + direction * far
	# A slope that continues below the ray is ordinary walking terrain.
	var first := _support_at(lip + direction * gap * 2.0, ground.y, config.high_step_down_limit + gap, true)
	if not first.is_empty() and first.normal.y > -0.999:
		return false
	step.height = INF if first.is_empty() else first.position.y - ground.y
	if is_finite(step.height) and step.height <= config.support_tolerance + HEIGHT_EPSILON:
		return false
	var landing_x := lip + direction * (radius + gap * 3.0)
	var support := {} if first.is_empty() else _at_level(landing_x, first.position.y)
	var cautious := step.height >= config.cautious_drop_height - HEIGHT_EPSILON or support.is_empty()
	var assisted := not support.is_empty() and step.height <= config.high_step_down_limit + HEIGHT_EPSILON
	if step.crouched and step.height > config.crouched_step_limit:
		assisted = false
	step.technique = classify(step.height) if assisted else EDGE
	var approach := Vector2(ground.x + direction * maxf(near - gap, 0.0), origin.y)
	step.add_point(approach, speed, speed)
	if cautious:
		step.hold(config.edge_pause)
	step.commit_time = step.duration
	if not assisted:
		# Hand off to gravity just past the lip, without taking the body all the
		# way over empty space at its previous height.
		step.add_point(Vector2(lip + direction * maxf(2.5, gap * 3.0), origin.y), speed, speed)
		return true
	step.support = support.position
	step.support_rid = support.rid
	var horizontal := speed * config.shallow_speed_ratio
	var vertical := clampf(horizontal * 1.55, 250.0, 430.0)
	step.add_point(Vector2(lip + direction * radius * 0.55, origin.y), horizontal, vertical)
	step.add_point(Vector2(lip + direction * (radius + gap), origin.y + minf(radius * 0.3, step.height * 0.4)), horizontal, vertical)
	var extended := _at_level(landing_x + direction * minf(14.0, step.height * 0.4), support.position.y)
	if not extended.is_empty():
		var extended_point: Vector2 = extended.position - Vector2.DOWN * (feet_offset + _body.safe_margin)
		if _clear(step.points[-1], extended_point):
			step.support = extended.position
			step.support_rid = extended.rid
	step.add_point(step.support - Vector2.DOWN * (feet_offset + _body.safe_margin), horizontal, vertical)
	return true

func begin(step: Step) -> void:
	active = step
	_debug("início")

func report_narrow_end(completed: bool) -> void:
	_debug("concluído" if completed else "interrompido")

func advance(delta: float) -> bool:
	if not active.committed() and _at_level(active.source.x, active.source.y).is_empty():
		return false
	if active.technique != EDGE:
		var support := _at_level(active.support.x, active.support.y)
		if support.is_empty() or support.rid != active.support_rid:
			return false
	if active.technique == NARROW_STEP_OVER and active.elapsed <= active.leave_top_time:
		var top := _at_level(active.top.x, active.top.y)
		if top.is_empty() or top.rid != active.top_rid:
			return false
	var limit := minf(active.elapsed + delta, active.duration)
	for i in range(1, active.times.size()):
		var end := active.times[i]
		if active.elapsed >= end:
			continue
		var next := minf(limit, end)
		var progress := inverse_lerp(active.times[i - 1], end, next)
		var target := active.points[i - 1].lerp(active.points[i], progress)
		if not _clear(_body.global_position, target):
			_debug("percurso interrompido")
			return false
		var motion := target - _body.global_position
		if not motion.is_zero_approx():
			_body.move_and_collide(motion, false, _body.safe_margin)
		if _body.global_position.distance_to(target) > config.support_tolerance:
			return false
		active.elapsed = next
		if next >= limit:
			break
	return true

func _at_level(x: float, y: float) -> Dictionary:
	var hit := _support_at(x, y, config.support_tolerance)
	if hit.is_empty() or absf(hit.position.y - y) > config.support_tolerance:
		return {}
	return hit

func _support_at(x: float, y: float, below: float, check_slope := false) -> Dictionary:
	var hit := _cast(Vector2(x, y - config.clearance), Vector2(x, y + below + HEIGHT_EPSILON))
	if hit.is_empty() or not _is_terrain(hit):
		return {}
	if hit.normal.y > -FLAT_NORMAL and not (check_slope and hit.collider.is_in_group(&"elyndor_slope")):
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
	var capsule := _collision.shape as CapsuleShape2D
	if _occupancy_shape != capsule:
		_occupancy_shape = capsule
		var inner := capsule.duplicate() as CapsuleShape2D
		var inset := maxf(_body.safe_margin * 2.0, 0.2)
		inner.radius -= inset
		inner.height -= 2.0 * inset
		_occupancy.shape = inner
	var shape_transform := _collision.global_transform.translated(from - _body.global_position)
	if _crosses_hazard(shape_transform, motion):
		return false
	var samples := maxi(1, ceili(motion.length() / OCCUPANCY_SAMPLE))
	_occupancy.collision_mask = _body.collision_mask
	var space := _body.get_world_2d().direct_space_state
	var feet := shape_transform * Vector2(0.0, capsule.height * 0.5)
	for index in range(1, samples + 1):
		var offset := motion * (float(index) / samples)
		_occupancy.transform = shape_transform.translated(offset)
		for hit: Dictionary in space.intersect_shape(_occupancy):
			if not _under_one_way(hit, feet, feet + offset):
				return false
	return true

func _under_one_way(hit: Dictionary, start_feet: Vector2, next_feet: Vector2) -> bool:
	var body := hit.collider as StaticBody2D
	if body == null:
		return false
	var owner := body.shape_find_owner(hit.shape)
	if not body.is_shape_owner_one_way_collision_enabled(owner):
		return false
	var placement := body.global_transform * body.shape_owner_get_transform(owner)
	var inner_side := placement.y.normalized()
	for index in body.shape_owner_get_shape_count(owner):
		if body.shape_owner_get_shape_index(owner, index) != hit.shape:
			continue
		var shape := body.shape_owner_get_shape(owner, index)
		var top := placement * Vector2(0.0, shape.get_rect().position.y)
		# Existing locomotion may already be inside the thickness of a one-way
		# from below. A step stays legal there while its feet remain below the top.
		return minf((start_feet - top).dot(inner_side), (next_feet - top).dot(inner_side)) > _body.safe_margin
	return false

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
				if (_collision.shape as CapsuleShape2D).collide_with_motion(from, motion, shape, shape_transform, Vector2.ZERO):
					return true
	return false

func _debug(event: String) -> void:
	if config.debug_events:
		print("Terrain Traversal ", event, " ", active.technique, " ", active.height, " u, ", active.duration, " s, ", active.points)
		if active.technique == NARROW_STEP_OVER:
			print("TR-021 H×L %.2f×%.2f u | topo %.3f s | quina traseira %.3f s | rota decorrida %.3f s | ΔX planejado %.2f u | ΔX executado %.2f u" % [
				-active.height, active.width, active.top_time, active.leave_top_time, active.elapsed,
				absf(active.points[-1].x - active.points[0].x), absf(_body.global_position.x - active.points[0].x)])
