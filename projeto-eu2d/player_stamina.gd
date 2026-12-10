class_name PlayerStamina
extends Node

signal stamina_changed(current: float, maximum: float)
signal stamina_depleted
signal stamina_recovered

@export_range(0.01, 1000.0, 0.01, "or_greater") var max_stamina: float = 100.0
@export_range(0.0, 1000.0, 0.01, "or_greater") var initial_stamina: float = 100.0
@export_range(0.0, 1000.0, 0.01, "or_greater") var run_stamina_cost_per_second: float = 10.0
@export_range(0.0, 1000.0, 0.01, "or_greater") var jump_stamina_cost: float = 10.0
@export_range(0.0, 1000.0, 0.01, "or_greater") var attack_1_stamina_cost: float = 10.0
@export_range(0.0, 1000.0, 0.01, "or_greater") var attack_2_stamina_cost: float = 15.0
@export_range(0.0, 1000.0, 0.01, "or_greater") var stamina_regeneration_rate: float = 20.0
@export_range(0.0, 60.0, 0.01, "or_greater", "suffix:s") var stamina_regeneration_delay: float = 1.0
@export_range(0.0, 1000.0, 0.01, "or_greater") var run_recovery_threshold: float = 20.0

var current_stamina: float:
	get:
		return _current_stamina

var _current_stamina := 0.0
var _regeneration_remaining := 0.0
var _exhausted := false

func _ready() -> void:
	max_stamina = maxf(0.01, _nonnegative(max_stamina))
	initial_stamina = minf(_nonnegative(initial_stamina), max_stamina)
	run_stamina_cost_per_second = _nonnegative(run_stamina_cost_per_second)
	jump_stamina_cost = minf(_nonnegative(jump_stamina_cost), max_stamina)
	attack_1_stamina_cost = minf(_nonnegative(attack_1_stamina_cost), max_stamina)
	attack_2_stamina_cost = minf(_nonnegative(attack_2_stamina_cost), max_stamina)
	stamina_regeneration_rate = _nonnegative(stamina_regeneration_rate)
	stamina_regeneration_delay = _nonnegative(stamina_regeneration_delay)
	run_recovery_threshold = minf(_nonnegative(run_recovery_threshold), max_stamina)
	_set_stamina(initial_stamina)

func get_stamina_ratio() -> float:
	return _current_stamina / max_stamina

func is_exhausted() -> bool:
	return _exhausted

func can_consume(amount: float) -> bool:
	return is_finite(amount) and amount >= 0.0 and amount <= _current_stamina

func try_consume(amount: float) -> bool:
	if not can_consume(amount):
		return false
	if amount > 0.0:
		_regeneration_remaining = stamina_regeneration_delay
		_set_stamina(_current_stamina - amount)
	return true

func can_run() -> bool:
	return not _exhausted and (_current_stamina > 0.0 or run_stamina_cost_per_second == 0.0)

func spend_running(delta: float) -> void:
	var cost := minf(run_stamina_cost_per_second * delta, _current_stamina)
	if not can_run() or cost <= 0.0:
		return
	_regeneration_remaining = stamina_regeneration_delay
	_set_stamina(_current_stamina - cost, cost == _current_stamina)

func advance_recovery(delta: float, attacking: bool = false) -> void:
	var recovery_delta := maxf(0.0, delta - _regeneration_remaining)
	_regeneration_remaining = maxf(0.0, _regeneration_remaining - delta)
	if not attacking and recovery_delta > 0.0 and _current_stamina < max_stamina:
		restore(recovery_delta * stamina_regeneration_rate)

func restore(amount: float) -> void:
	if is_finite(amount) and amount > 0.0:
		_set_stamina(_current_stamina + amount)

func restore_full() -> void:
	_regeneration_remaining = 0.0
	_set_stamina(max_stamina)

func _set_stamina(value: float, depleted_by_running: bool = false) -> void:
	var previous := _current_stamina
	var was_exhausted := _exhausted
	_current_stamina = clampf(value, 0.0, max_stamina)
	if depleted_by_running:
		_exhausted = true
	elif _current_stamina > 0.0 and _current_stamina >= run_recovery_threshold:
		_exhausted = false
	if previous != _current_stamina:
		stamina_changed.emit(_current_stamina, max_stamina)
	if _exhausted and not was_exhausted:
		stamina_depleted.emit()
	elif was_exhausted and not _exhausted:
		stamina_recovered.emit()

func _nonnegative(value: float) -> float:
	return maxf(0.0, value) if is_finite(value) else 0.0
