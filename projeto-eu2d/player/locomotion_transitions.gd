extends AnimatedSprite2D

## Camada visual opcional. A animação de base continua marcando os contatos de
## corrida e controlando a física. Golpes, subida, salto e dano têm prioridade.
const STATES := ["idle", "walk", "run_start", "run", "crouch_idle", "crouch_walk"]
@onready var player := get_parent() as CharacterBody2D
@onready var base: AnimatedSprite2D = $"../AnimatedSprite2D"
var previous := ""
var previous_direction := 0
var elapsed := 0.0


func _physics_process(delta: float) -> void:
	var state: String = player.current_state
	var direction := int(signf(Input.get_axis("move_left", "move_right")))
	if not player.is_on_floor() or player.traversal.active != null or state not in STATES:
		_finish()
		previous = ""
		previous_direction = 0
		return

	var clip := _transition(state, direction)
	if clip != &"":
		animation = clip
		# As folhas de giro começam olhando para a direita e terminam à esquerda.
		flip_h = direction > 0 if clip.ends_with("_turn") else direction < 0
		elapsed = 0.0
		show()
	elif state != previous and not (previous == "run_start" and state == "run"):
		_finish()

	if visible:
		var phase := elapsed * sprite_frames.get_animation_speed(animation)
		if animation in [&"run_turn", &"walk_to_run"] and state == "run_start":
			phase = (1.0 - clampf(player.run_transition_remaining / player.RUN_START_DURATION, 0, 1)) * sprite_frames.get_frame_count(animation)
		if phase >= sprite_frames.get_frame_count(animation):
			_finish()
		else:
			frame = floori(phase)
			base.hide()
			elapsed += delta

	previous = state
	previous_direction = direction if direction != 0 else (-1 if base.flip_h else 1)


func _transition(state: String, direction: int) -> StringName:
	if previous.is_empty():
		return &""
	if direction * previous_direction < 0:
		if state == "crouch_walk":
			return &"crouch_turn"
		if state in ["run_start", "run"]:
			return &"run_turn"
		if state == "walk":
			return &"idle_turn" if previous == "idle" else &"walk_turn"
	if previous == "idle" and state == "walk":
		return &"walk_start"
	if previous == "walk" and state == "idle" and direction == 0:
		return &"walk_stop"
	if previous == "walk" and state == "run_start":
		return &"walk_to_run"
	if previous in ["run", "run_start"] and state == "walk":
		return &"run_to_walk"
	if previous == "crouch_idle" and state == "crouch_walk":
		return &"crouch_walk_start"
	if previous == "crouch_walk" and state == "crouch_idle":
		return &"crouch_walk_stop"
	return &""


func _finish() -> void:
	if visible:
		hide()
		base.show()
