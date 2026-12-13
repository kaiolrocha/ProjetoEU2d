extends Node2D

const PlayerScene := preload("res://player/Player.tscn")
const Player := preload("res://player/player.gd")
const FollowCamera := preload("res://display/follow_camera.gd")
const HUD := preload("res://ui/hud.tscn")
const Trap := preload("res://hazards/spike_trap.tscn")
const Dummy := preload("res://tests/training_dummy.tscn")
const Stalker := preload("res://enemies/bark_stalker.tscn")
const HEIGHTS := [4, 8, 12, 16, 24, 32, 42, 56, 65, 80, 96, 112]
const EXTRA := ["Escada regular", "Escada irregular", "Apoio estreito", "Teto baixo",
	"Obstáculo lateral", "Emenda plana", "One-way", "Vão sem apoio", "Espinhos", "Dummy e Corteceiro", "Pulo agachado"]
const NARROW_OBSTACLES := [Vector2i(16, 10), Vector2i(24, 10), Vector2i(32, 10), Vector2i(32, 16), Vector2i(42, 10)]
const STATION_WIDTH := 1380.0
const GROUND := Color("486575")
const PLATFORM := Color("4d9b8a")

@onready var selection: OptionButton = $CanvasLayer/Navigation/Station
@onready var camera: FollowCamera = $Camera2D
var player: Player
var hud: CanvasLayer

func _ready() -> void:
	for height in HEIGHTS:
		selection.add_item("Plataforma sólida · %d u" % height)
	for title in EXTRA:
		selection.add_item(title)
	for dimensions in NARROW_OBSTACLES:
		selection.add_item("TR-021 · %d × %d u" % [dimensions.x, dimensions.y])
	selection.item_selected.connect(func(index: int) -> void: _place_player(index, false))
	$CanvasLayer/Navigation/Left.pressed.connect(func() -> void: _place_player(selection.selected, false))
	$CanvasLayer/Navigation/Right.pressed.connect(func() -> void: _place_player(selection.selected, true))
	for index in selection.item_count:
		_build(index)
	var initial := HEIGHTS.find(8)
	selection.select(initial)
	_place_player(initial, false)

func _place_player(index: int, from_right: bool) -> void:
	if is_instance_valid(player):
		remove_child(player)
		player.queue_free()
		remove_child(hud)
		hud.queue_free()
	player = PlayerScene.instantiate()
	if index >= HEIGHTS.size() + EXTRA.size():
		player.traversal_config = player.traversal_config.duplicate()
		player.traversal_config.debug_events = true
	player.position = Vector2(index * STATION_WIDTH + (205.0 if from_right else -205.0), 0.0)
	if index == HEIGHTS.size() + 7 and not from_right:
		player.position.y = -64.0
	add_child(player)
	camera.target = player
	camera.target_health = player.health
	player.health.respawned.connect(camera.snap_to_target)
	hud = HUD.instantiate()
	hud.health = player.health
	hud.stamina = player.stamina
	add_child(hud)
	camera.snap_to_target()

func _build(index: int) -> void:
	var x := index * STATION_WIDTH
	var label := Label.new()
	label.text = selection.get_item_text(index)
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.position = Vector2(x - 200, 62)
	label.custom_minimum_size.x = 400
	label.z_index = 1
	label.add_theme_font_size_override("font_size", 25)
	add_child(label)
	if index == HEIGHTS.size() + 7:
		_solid(Rect2(x - 440, -64, 410, 118), GROUND)
		_solid(Rect2(x + 100, 0, 340, 54), GROUND)
		return
	if index == HEIGHTS.size() + 5:
		_solid(Rect2(x - 440, 0, 440, 54), GROUND)
		_solid(Rect2(x, 0, 440, 54), PLATFORM)
		return
	if index == HEIGHTS.size() + 10:
		_solid(Rect2(x - 440, 0, 426, 108), GROUND)
		_solid(Rect2(x + 14, 0, 426, 108), GROUND)
		_solid(Rect2(x - 100, 108, 200, 16), GROUND)
		_solid(Rect2(x - 130, -162, 260, 20), Color("986c64"))
		return
	_solid(Rect2(x - 440, 0, 880, 54), GROUND)
	if index < HEIGHTS.size():
		_platform(x - 70, 140, HEIGHTS[index])
		return
	var narrow_index := index - HEIGHTS.size() - EXTRA.size()
	if narrow_index >= 0:
		var dimensions: Vector2i = NARROW_OBSTACLES[narrow_index]
		_platform(x - dimensions.y * 0.5, dimensions.y, dimensions.x)
		return
	match index - HEIGHTS.size():
		0: _stairs(x, [16, 32, 48, 32, 16])
		1: _stairs(x, [8, 40, 96, 63, 31])
		2: _platform(x - 5, 10, 32)
		3:
			_platform(x - 70, 140, 24)
			_solid(Rect2(x - 130, -164, 260, 20), Color("986c64"))
		4:
			_platform(x - 70, 140, 32)
			_solid(Rect2(x - 68, -220, 10, 65), Color("986c64"))
		6:
			_solid(Rect2(x - 75, -42, 150, 10), Color("517bb4"), true)
		8:
			_platform(x - 70, 140, 32)
			_actor(Trap, Vector2(x, -32))
		9:
			_platform(x - 70, 140, 32)
			_actor(Dummy, Vector2(x - 100, 0))
			_actor(Stalker, Vector2(x + 140, 0))

func _stairs(center: float, heights: Array) -> void:
	for index in heights.size():
		_platform(center - 125 + index * 50, 50, heights[index])

func _platform(x: float, width: float, height: float) -> void:
	_solid(Rect2(x, -height, width, height), PLATFORM)

func _solid(rect: Rect2, color: Color, one_way := false) -> void:
	var body := StaticBody2D.new()
	body.position = rect.get_center()
	body.collision_mask = 0
	var collision := CollisionShape2D.new()
	var rectangle := RectangleShape2D.new()
	rectangle.size = rect.size
	collision.shape = rectangle
	collision.one_way_collision = one_way
	body.add_child(collision)
	var visual := Polygon2D.new()
	var half := rect.size * 0.5
	visual.polygon = PackedVector2Array([-half, Vector2(half.x, -half.y), half, Vector2(-half.x, half.y)])
	visual.color = color
	body.add_child(visual)
	add_child(body)

func _actor(scene: PackedScene, origin: Vector2) -> void:
	var actor := scene.instantiate() as Node2D
	actor.position = origin
	add_child(actor)
