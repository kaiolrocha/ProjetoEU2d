extends CanvasLayer

@export var health: CombatHealth
@export var stamina: PlayerStamina

@export_group("Health")
@export_range(0.01, 1.0, 0.01, "suffix:s") var damage_flash_duration := 0.14
@export_range(0.0, 1.0, 0.01) var damage_flash_opacity := 0.8
@export_range(0.0, 2.0, 0.01, "suffix:s") var damage_trail_hold := 0.18
@export_range(0.01, 2.0, 0.01, "suffix:s") var damage_trail_duration := 0.38
@export var damage_trail_color := Color(0.62, 0.62, 0.62, 0.85)
@export_range(0.01, 2.0, 0.01, "suffix:s") var healing_duration := 0.28
@export_range(0.0, 1.0, 0.01) var healing_glow_opacity := 0.18
@export_range(0.0, 1.0, 0.01) var critical_threshold := 0.2
@export_range(0.1, 4.0, 0.01, "suffix:s") var critical_period := 1.3
@export var critical_tint := Color(1.0, 0.65, 0.65)

@export_group("Stamina")
@export_range(0.01, 0.25, 0.01, "suffix:s") var stamina_spend_response := 0.04
@export_range(0.01, 0.25, 0.01, "suffix:s") var stamina_recovery_response := 0.07
@export_range(0.05, 1.0, 0.01, "suffix:s") var stamina_pulse_duration := 0.32
@export var stamina_pulse_color := Color(0.55, 0.79, 0.5, 0.32)

@onready var _health_fill: TextureProgressBar = %HealthFill
@onready var _damage_trail: TextureProgressBar = %DamageTrail
@onready var _damage_flash: TextureProgressBar = %DamageFlash
@onready var _healing_glow: TextureProgressBar = %HealingGlow
@onready var _stamina_fill: TextureProgressBar = %StaminaFill
@onready var _stamina_pulse: TextureRect = %StaminaPulse

var _health_ratio := 0.0
var _stamina_target := 0.0
var _stamina_displayed := 0.0
var _healing_tween: Tween
var _trail_tween: Tween
var _flash_tween: Tween
var _critical_tween: Tween
var _stamina_pulse_tween: Tween

func _ready() -> void:
	set_process(false)
	_health_fill.share(_healing_glow)
	if health == null or stamina == null:
		return
	# Wait for the level's children to initialize, regardless of scene order.
	_bind_vitals.call_deferred()

func _bind_vitals() -> void:
	health.health_changed.connect(_on_health_changed)
	health.respawned.connect(_sync_vitals)
	stamina.stamina_changed.connect(_on_stamina_changed)
	_sync_vitals()

func _sync_vitals() -> void:
	for tween in [_healing_tween, _trail_tween, _flash_tween, _stamina_pulse_tween]:
		_stop_tween(tween)
	_stop_tween(_critical_tween)
	_critical_tween = null
	_health_fill.tint_progress = Color.WHITE
	_damage_trail.value = 0.0
	_damage_trail.self_modulate.a = 0.0
	_damage_flash.self_modulate.a = 0.0
	_healing_glow.self_modulate.a = 0.0
	_stamina_pulse.self_modulate.a = 0.0
	_health_ratio = _ratio(health.current_hp, health.max_hp)
	_health_fill.value = _health_ratio * _health_fill.max_value
	_stamina_target = stamina.get_stamina_ratio() * _stamina_fill.max_value
	_stamina_displayed = _stamina_target
	_stamina_fill.value = _stamina_displayed
	set_process(false)
	_update_critical_pulse()

func _on_health_changed(current: int, maximum: int) -> void:
	var previous_ratio := _health_ratio
	_health_ratio = _ratio(current, maximum)
	if _health_ratio == previous_ratio:
		return

	_stop_tween(_healing_tween)
	_healing_glow.self_modulate.a = 0.0
	var target_width := _health_ratio * _health_fill.max_value
	if _health_ratio < previous_ratio:
		var previous_width := maxf(_health_fill.value, previous_ratio * _health_fill.max_value)
		_health_fill.value = target_width
		_show_damage(previous_width, target_width)
	else:
		_stop_tween(_flash_tween)
		_damage_flash.self_modulate.a = 0.0
		_healing_glow.self_modulate.a = healing_glow_opacity
		_healing_tween = create_tween().set_parallel()
		_healing_tween.tween_property(_health_fill, "value", target_width, healing_duration) \
			.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
		_healing_tween.tween_property(_healing_glow, "self_modulate:a", 0.0, healing_duration)
	_update_critical_pulse()

func _show_damage(previous_width: float, target_width: float) -> void:
	_stop_tween(_flash_tween)
	_damage_flash.value = previous_width
	_damage_flash.self_modulate.a = damage_flash_opacity
	_flash_tween = create_tween()
	_flash_tween.tween_property(_damage_flash, "self_modulate:a", 0.0, damage_flash_duration)

	_stop_tween(_trail_tween)
	if _damage_trail.self_modulate.a > 0.0:
		previous_width = maxf(previous_width, _damage_trail.value)
	_damage_trail.value = previous_width
	_damage_trail.self_modulate = damage_trail_color
	_trail_tween = create_tween()
	_trail_tween.tween_interval(damage_trail_hold)
	_trail_tween.tween_property(_damage_trail, "value", target_width, damage_trail_duration)
	_trail_tween.parallel().tween_property(_damage_trail, "self_modulate:a", 0.0, damage_trail_duration)

func _update_critical_pulse() -> void:
	if _health_ratio <= 0.0 or _health_ratio > critical_threshold:
		_stop_tween(_critical_tween)
		_critical_tween = null
		_health_fill.tint_progress = Color.WHITE
	elif _critical_tween == null:
		_critical_tween = create_tween().set_loops().set_trans(Tween.TRANS_SINE)
		_critical_tween.tween_property(_health_fill, "tint_progress", critical_tint, critical_period * 0.5)
		_critical_tween.tween_property(_health_fill, "tint_progress", Color.WHITE, critical_period * 0.5)

func _on_stamina_changed(current: float, maximum: float) -> void:
	var was_positive := _stamina_target > 0.0
	_stamina_target = _ratio(current, maximum) * _stamina_fill.max_value
	set_process(true)
	# The balance reaches zero on both a final running step and an exact-cost attack.
	if was_positive and _stamina_target == 0.0:
		_stop_tween(_stamina_pulse_tween)
		_stamina_pulse.self_modulate = Color(stamina_pulse_color, 0.0)
		_stamina_pulse_tween = create_tween().set_trans(Tween.TRANS_SINE)
		_stamina_pulse_tween.tween_property(
			_stamina_pulse, "self_modulate:a", stamina_pulse_color.a, stamina_pulse_duration * 0.25
		)
		_stamina_pulse_tween.tween_property(_stamina_pulse, "self_modulate:a", 0.0, stamina_pulse_duration * 0.75)

func _process(delta: float) -> void:
	# The component emits on physics steps. Follow its latest balance without
	# starting a new tween on every step of a run or of regeneration.
	var response := stamina_spend_response if _stamina_target < _stamina_displayed else stamina_recovery_response
	_stamina_displayed = lerpf(_stamina_displayed, _stamina_target, 1.0 - exp(-delta / response))
	if absf(_stamina_displayed - _stamina_target) < 0.2:
		_stamina_displayed = _stamina_target
		set_process(false)
	_stamina_fill.value = _stamina_displayed

func _ratio(current: float, maximum: float) -> float:
	return clampf(current / maximum, 0.0, 1.0) if maximum > 0.0 else 0.0

func _stop_tween(tween: Tween) -> void:
	if tween != null and tween.is_valid():
		tween.kill()
