extends Node2D

const Spider = preload("res://enemies/moss_spider.gd")
const BACKS := [Color("264340"), Color("e9e6db"), Color("10151f")]
const FLOOR := Rect2(-520, 0, 900, 220)
const WALL := Rect2(-110, -180, 34, 180)
const COMMON := "Tab  combate / arte     R  reiniciar     B  fundo     G  guias"
@onready var enemy: Spider = $Arena/Spider
@onready var player = $Arena/Player
@onready var preview: AnimatedSprite2D = $Preview
var art := false
var guides := true
var background := 0
var clip := 0
var wall: StaticBody2D


func _ready() -> void:
	_solid(FLOOR)
	_solid(Rect2(450, 0, 160, 220))
	preview.sprite_frames = enemy.sprite.sprite_frames
	$Guides.draw.connect(_guides)
	_select(0)


func _solid(rect: Rect2) -> StaticBody2D:
	var body := StaticBody2D.new()
	var shape := CollisionShape2D.new()
	var box := RectangleShape2D.new()
	box.size = rect.size
	shape.shape = box
	body.add_child(shape)
	body.position = rect.get_center()
	$Arena.add_child(body)
	return body


func _select(change: int) -> void:
	clip = wrapi(clip + change, 0, Spider.CLIPS.size())
	preview.stop()
	if art:
		preview.play(Spider.CLIPS[clip])


func _unhandled_key_input(event: InputEvent) -> void:
	if not event.is_pressed() or event.is_echo():
		return
	if not art and event.keycode not in [KEY_R, KEY_TAB, KEY_B, KEY_G, KEY_M, KEY_H, KEY_K]:
		return
	match event.keycode:
		KEY_R:
			get_tree().reload_current_scene()
			return
		KEY_TAB:
			art = not art
			$Arena.process_mode = PROCESS_MODE_DISABLED if art else PROCESS_MODE_INHERIT
			$Arena.visible = not art
			$Master.visible = art
			preview.visible = art
			_select(0)
		KEY_B:
			background = (background + 1) % BACKS.size()
		KEY_G:
			guides = not guides
		KEY_M:
			if not art:
				if is_instance_valid(wall):
					wall.queue_free()
					wall = null
				elif not WALL.grow(55).has_point(enemy.position) and not WALL.grow(20).has_point(player.position):
					wall = _solid(WALL)
		KEY_H, KEY_K:
			if not art:
				enemy.hurtbox.take_damage(DamageHit.new(10 if event.keycode == KEY_H else 999, player.global_position))
		KEY_PAGEUP, KEY_PAGEDOWN:
			_select(1 if event.keycode == KEY_PAGEDOWN else -1)
		KEY_P:
			if not preview.is_playing() and preview.frame_progress >= 1.0:
				preview.stop()
			if preview.is_playing():
				preview.pause()
			else:
				preview.play()
		KEY_COMMA, KEY_PERIOD:
			preview.pause()
			preview.frame = wrapi(preview.frame + (1 if event.keycode == KEY_PERIOD else -1),
				0, preview.sprite_frames.get_frame_count(preview.animation))
		KEY_UP, KEY_DOWN:
			preview.speed_scale = clampf(preview.speed_scale + (0.25 if event.keycode == KEY_UP else -0.25), 0.25, 3)
		KEY_F:
			preview.flip_h = not preview.flip_h
	queue_redraw()


func _process(_delta: float) -> void:
	if not art and player.position.y > 280:
		get_tree().reload_current_scene()
		return
	var actor := preview if art else enemy.sprite
	var counter := "%s  %02d/%02d" % [actor.animation, actor.frame + 1, actor.sprite_frames.get_frame_count(actor.animation)]
	var perf := "%d FPS   %.1f MiB (motor)" % [Engine.get_frames_per_second(), OS.get_static_memory_usage() / 1048576.0]
	if art:
		$HUD/Top.text = "MESTRE                       %s    ×%.2f     %s" % [counter, actor.speed_scale, perf]
		$HUD/Bottom.text = COMMON + "\nPgUp/PgDn  clipe    P  pausa    , / .  quadro    ↑ ↓  velocidade    F  espelhar"
	else:
		$HUD/Top.text = "%s   %s   dir %+.0f   vx %.0f   HP %d / herói %d   %s" % [
			Spider.State.keys()[enemy.state], counter, enemy.facing, enemy.velocity.x,
			enemy.health.current_hp, player.health.current_hp, perf]
		$HUD/Top.text += "\nDist %.0f   visão %s   memória %.2f   espera %.2f   recarga %.2f   impacto %s" % [
			enemy.position.distance_to(player.position), enemy.sees_target, enemy.memory,
			enemy.remaining, enemy.cooldown_remaining, enemy.attack_active]
		$HUD/Bottom.text = COMMON + "     M  muro\nA/D  mover    Espaço  pular    S  agachar    X/C  atacar    H/K  ferir / matar aranha"
	$Guides.queue_redraw()


func _draw() -> void:
	draw_rect(Rect2(-1600, -800, 3200, 1600), BACKS[background])
	if not art:
		for rect in [FLOOR, Rect2(450, 0, 160, 220)]:
			draw_rect(rect, Color("182424"))
			draw_line(rect.position, Vector2(rect.end.x, 0), Color("abc692"), 5)
		if is_instance_valid(wall):
			draw_rect(WALL, Color("786650"))


func _guides() -> void:
	if not guides:
		return
	var g: Node2D = $Guides
	var pivot := preview.position if art else enemy.position
	g.draw_line(Vector2(-650, 0), Vector2(650, 0), Color.GOLD, 2)
	g.draw_line(pivot - Vector2(0, 185), pivot + Vector2(0, 15), Color.GOLD, 2)
	g.draw_circle(pivot, 5, Color.GOLD)
	if art or enemy.health.is_dead():
		return
	g.draw_circle(pivot, enemy.detection_range, Color.SKY_BLUE, false, 2)
	var ray := pivot + enemy.ground.position
	g.draw_line(ray, ray + enemy.ground.target_position, Color.YELLOW, 4)
	if enemy.sees_target:
		g.draw_line(pivot - Vector2(0, 60), enemy.last_seen - Vector2(0, 60), Color.SKY_BLUE, 2)
	for node in [enemy.get_node("CollisionShape2D"), enemy.get_node("Hurtbox/Torso"),
			enemy.get_node("Hurtbox/Head"), enemy.attack_shape]:
		if node == enemy.attack_shape and not enemy.attack_active:
			continue
		var color := Color.CYAN if node.get_parent() == enemy else Color.GREEN
		if node == enemy.attack_shape:
			color = Color.ORANGE_RED
		if node.shape is CircleShape2D:
			g.draw_circle(node.global_position, node.shape.radius * node.global_scale.x, color, false, 2)
		else:
			var size: Vector2 = node.shape.size * node.global_scale
			g.draw_rect(Rect2(node.global_position - size / 2, size), color, false, 2)
