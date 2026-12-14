extends SceneTree

const Spider := preload("res://enemies/moss_spider.gd")
const Player := preload("res://player/player.gd")
const State = Spider.State
const HERO := preload("res://player/Player.tscn")
var ENEMY: PackedScene
var _stage: Node2D
var _enemy: Spider
var _player: Player
var _checks := 0
var _failures := 0
var _impact_frames: Array[int] = []


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	var before := Time.get_ticks_usec()
	var mem := OS.get_static_memory_usage()
	ENEMY = load("res://enemies/moss_spider.tscn")
	print("load us ", Time.get_ticks_usec()-before, " static delta ", OS.get_static_memory_usage()-mem)
	await _setup(110)
	var frames := _enemy.sprite.sprite_frames
	var counts := [8, 6, 16, 6, 16, 6, 8, 6, 16, 6, 8, 12, 8, 6, 16, 1]
	var rates := [8, 12, 16, 12, 24, 12, 8, 16, 24, 16, 16, 24, 16, 16, 16, 1]
	_check(frames.get_animation_names().size() == 16, "catalog")
	for i in Spider.CLIPS.size():
		var clip := Spider.CLIPS[i]
		_check(frames.get_frame_count(clip) == counts[i] and frames.get_animation_speed(clip) == rates[i], clip)
		_check(frames.get_animation_loop(clip) == (i in [0, 2, 6, 8]), "loop " + clip)
		for f in counts[i]:
			var tex := frames.get_frame_texture(clip, f) as AtlasTexture
			_check(tex != null and tex.atlas != null and tex.get_size() == Vector2(288,224) and tex.filter_clip, "atlas " + clip)
	_check(frames.get_frame_texture("death",15) == frames.get_frame_texture("dead_idle",0), "shared corpse")
	for direction in [1, -1]:
		await _setup(300 * direction, direction > 0)
		for phase in [State.TURN, State.ALERT, State.ALERT_IDLE, State.RUN_START, State.CHASE, State.RUN_STOP, State.ATTACK_PREPARE]:
			_check(await _until(func(): return _enemy.state == phase), "pursuit " + State.keys()[phase])
		_check(_enemy.facing == direction and _enemy.sprite.flip_h == (direction < 0), "turn")
		_player.health.damage_invulnerability = 0
		_enemy.applied_knockback = 0
		var start := _enemy.position.x
		var active := {}
		for i in 65:
			if _enemy.attack_active:
				active[_enemy.sprite.frame] = true
			await physics_frame
		_check(active.keys() == [5,6,7] and _enemy.state == State.ATTACK_RECOVERY, "window")
		_check(_impact_frames.size() == 1 and _impact_frames[0] in [5,6,7] and _player.health.current_hp == 86, "one impact")
		_check((_enemy.position.x-start)*direction > 10 and absf(_enemy.position.x-start) <= 24.1, "lunge")
		await _ticks(30)
		_check(_enemy.state == State.ALERT_IDLE and _enemy.cooldown_remaining > 0, "recovery")
	await _loops()
	await _environment()
	await _combat()
	await _deaths()
	await _lab()
	print("Moss Spider: %d checks, %d failures" % [_checks, _failures])
	quit(1 if _failures else 0)


func _loops() -> void:
	await _setup(900)
	var actor := AnimatedSprite2D.new()
	actor.sprite_frames = _enemy.sprite.sprite_frames
	_stage.add_child(actor)
	var wraps := []
	actor.animation_looped.connect(func(): wraps.append(actor.animation))
	for clip in [&"idle", &"walk", &"run", &"alert_idle"]:
		actor.play(clip)
		await _ticks(65)
		_check(wraps.has(clip), "wrap " + clip)
	_enemy.patrol_range = 300
	_enemy.territory_radius = 90
	_enemy._enter(State.WALK_START)
	await _ticks(55)
	_check(_enemy.state == State.PATROL and is_equal_approx(_enemy.velocity.x, _enemy.patrol_speed)
		and is_equal_approx(_enemy.sprite.speed_scale, 1), "walk speed")
	await _ticks(100)
	_check(_enemy.position.x <= 90.1 and _enemy.position.y <= 0, "territory")


func _environment() -> void:
	await _setup(800, false, 180)
	_enemy.patrol_range = 280
	_enemy.idle_duration = 0.1
	for phase in [State.WALK_START, State.PATROL, State.WALK_STOP, State.TURN, State.IDLE]:
		_check(await _until(func(): return _enemy.state == phase, 240), "patrol " + State.keys()[phase])
	_check(_enemy.position.x <= 121 and _enemy.position.y <= 0 and _enemy.facing < 0, "ledge")
	await _setup(270)
	await _until(func(): return _enemy.state == State.CHASE)
	_box(Rect2(150, -200, 18, 200))
	await _ticks(6)
	_check(not _enemy.sees_target and _enemy.memory > 0, "lost sight")
	var point := _enemy.last_seen
	_player.position.x += 50
	await _ticks(37)
	_check(_enemy.last_seen == point and _enemy.memory == 0 and _enemy.position.x <= 96, "wall + memory")
	_check(await _until(func(): return _enemy.state == State.IDLE, 240), "return to patrol")
	await _setup(270, false, 170)
	_box(Rect2(230, 0, 200, 100))
	await _ticks(300)
	_check(_enemy.position.x <= 111 and _enemy.position.y <= 0 and _player.health.current_hp == 100, "chase gap")


func _combat() -> void:
	for mode in ["wall", "dodge", "immune", "interrupt", "coarse"]:
		await _setup(113)
		_check(await _until(func(): return _enemy.state == State.ATTACK_PREPARE), "prepare")
		match mode:
			"wall": _box(Rect2(82,-160,6,160))
			"dodge": _player.position.x += 150
			"immune": _player.health.reset_health()
			"interrupt":
				await _until(func(): return _enemy.attack_active)
				_enemy.hurtbox.take_damage(DamageHit.new(10, _player.position))
				_check(_enemy.state == State.HURT and not _enemy.attack_active and _enemy.velocity.x < 0, "hurt cancels")
			"coarse": Engine.physics_ticks_per_second = 8
		await _ticks(12 if mode == "coarse" else 72)
		Engine.physics_ticks_per_second = 60
		if mode == "interrupt":
			_check(_enemy.health.current_hp == 40 and _enemy.position.x < 24, "knockback")
		else:
			_check(_player.health.current_hp == (86 if mode == "coarse" else 100), mode)
	await _setup(-100, true)
	await _until(func(): return _player.current_state == "idle")
	_tap(KEY_C)
	_check(await _until(func(): return _enemy.health.current_hp < 50, 55), "real player kick")
	for i in 5:
		if _enemy.health.is_dead():
			break
		await _until(func(): return _player.current_state == "idle" and not _enemy.health.is_invulnerable())
		_tap(KEY_C)
		await _ticks(32)
	_check(await _until(func(): return _enemy.state == State.DEAD), "player defeats spider with kicks")


func _deaths() -> void:
	await _setup(750)
	var spiders: Array[Spider] = []
	var start := Time.get_ticks_usec()
	for i in State.DEATH:
		var spider: Spider = ENEMY.instantiate()
		spider.position.x = -2200 + i * 140
		_stage.add_child(spider)
		spiders.append(spider)
	await _ticks(120)
	print("15 spiders / 120 ticks us ", Time.get_ticks_usec()-start)
	for i in spiders.size():
		var spider := spiders[i]
		spider._enter(i as Spider.State)
		if i == State.ATTACK_BITE:
			spider._set_attack_active(true)
		_check(spider.hurtbox.take_damage(DamageHit.new(999)), "fatal " + State.keys()[i])
		spider.sprite.animation_finished.emit()
		_check(spider.state == State.DEATH and not spider.attack_active, "death priority")
	await _ticks(75)
	for spider in spiders:
		spider.sprite.animation_finished.emit()
		_check(spider.state == State.DEAD and spider.sprite.animation == &"dead_idle" and spider.collision_layer == 0
			and not spider.hurtbox.take_damage(DamageHit.new(5)) and not spider.is_physics_processing(), "corpse")


func _lab() -> void:
	_stage.queue_free()
	await process_frame
	var lab := load("res://tests/moss_spider_lab.tscn").instantiate() as Node2D
	root.add_child(lab)
	await _ticks(4)
	for key in [KEY_TAB, KEY_PAGEDOWN, KEY_PERIOD, KEY_UP, KEY_B]:
		var event := InputEventKey.new()
		event.keycode = key
		event.pressed = true
		lab._unhandled_key_input(event)
	await _ticks(2)
	_check(lab.art and lab.preview.frame == 1 and lab.preview.animation == &"walk_start"
		and lab.preview.speed_scale == 1.25 and not lab.preview.is_playing(), "lab preview")
	var toggle := InputEventKey.new()
	toggle.keycode = KEY_TAB
	toggle.pressed = true
	lab._unhandled_key_input(toggle)
	_check(await _until(func(): return lab.player.health.current_hp == 86, 510), "lab resumes combat")


func _setup(player_x: float, facing_left := false, floor_end := 2400.0) -> void:
	Input.action_release(&"crouch")
	if is_instance_valid(_stage):
		_stage.queue_free()
		await process_frame
	_stage = Node2D.new()
	root.add_child(_stage)
	_box(Rect2(-2400, 0, floor_end + 2400, 64))
	_enemy = ENEMY.instantiate() as Spider
	_enemy.start_facing_left = facing_left
	_enemy.patrol_range = 0.0
	_stage.add_child(_enemy)
	_player = HERO.instantiate() as Player
	_player.position.x = player_x
	_stage.add_child(_player)
	_impact_frames.clear()
	_player.health.damage_received.connect(func(hit: DamageHit, _amount: int) -> void:
		if hit.attacker == _enemy:
			_impact_frames.append(_enemy.sprite.frame)
	)
	await _ticks(3)


func _box(rect: Rect2) -> void:
	var body := StaticBody2D.new()
	var collider := CollisionShape2D.new()
	var rectangle := RectangleShape2D.new()
	rectangle.size = rect.size
	collider.shape = rectangle
	body.position = rect.get_center()
	body.add_child(collider)
	_stage.add_child(body)


func _tap(key: Key) -> void:
	for pressed: bool in [true, false]:
		var event := InputEventKey.new()
		event.physical_keycode = key
		event.pressed = pressed
		Input.parse_input_event(event)


func _ticks(count: int) -> void:
	for i in count:
		await physics_frame


func _until(condition: Callable, timeout := 150) -> bool:
	for i in timeout:
		if condition.call():
			return true
		await physics_frame
	return false


func _check(ok: bool, description: String) -> void:
	_checks += 1
	if not ok:
		_failures += 1
		push_error(description)
