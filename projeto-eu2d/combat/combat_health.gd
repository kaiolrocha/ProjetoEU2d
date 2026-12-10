class_name CombatHealth
extends Node

signal health_changed(current_hp: int, max_hp: int)
signal damage_received(hit: DamageHit, applied_damage: int)
signal died(hit: DamageHit)
signal respawned

@export_range(1, 1000, 1, "or_greater") var max_hp: int = 100
@export_range(0, 1000, 1, "or_greater") var initial_hp: int = 100
@export_range(0.0, 10.0, 0.05, "or_greater", "suffix:s") var damage_invulnerability: float = 1.0
@export_range(0.0, 10.0, 0.05, "or_greater", "suffix:s") var respawn_invulnerability: float = 1.0

var current_hp: int:
	get:
		return _current_hp

var _current_hp: int
var _invulnerability_remaining := 0.0
var _notifying := false

func _ready() -> void:
	_current_hp = clampi(initial_hp, 0, max_hp)

func _physics_process(delta: float) -> void:
	_invulnerability_remaining = maxf(0.0, _invulnerability_remaining - delta)

func is_alive() -> bool:
	return _current_hp > 0

func is_dead() -> bool:
	return not is_alive()

func is_invulnerable() -> bool:
	return _invulnerability_remaining > 0.0

func take_damage(hit: DamageHit) -> bool:
	if _notifying or is_dead() or is_invulnerable() or hit == null or hit.amount <= 0:
		return false

	var applied_damage := mini(_current_hp, hit.amount)
	_current_hp -= applied_damage
	var duration := hit.invulnerability_duration
	if not is_finite(duration) or duration < 0.0:
		duration = damage_invulnerability
	_invulnerability_remaining = duration if is_alive() else 0.0
	_notifying = true
	damage_received.emit(hit, applied_damage)
	health_changed.emit(_current_hp, max_hp)
	if is_dead():
		died.emit(hit)
	_notifying = false
	return true

func heal(amount: int) -> bool:
	if _notifying or is_dead() or amount <= 0 or _current_hp >= max_hp:
		return false
	_current_hp += mini(amount, max_hp - _current_hp)
	_notifying = true
	health_changed.emit(_current_hp, max_hp)
	_notifying = false
	return true

func reset_health(restored_ratio: float = 1.0) -> bool:
	if _notifying or not is_finite(restored_ratio) or restored_ratio <= 0.0 or restored_ratio > 1.0:
		return false
	var was_dead := is_dead()
	_current_hp = clampi(roundi(max_hp * restored_ratio), 1, max_hp)
	_invulnerability_remaining = respawn_invulnerability
	_notifying = true
	health_changed.emit(_current_hp, max_hp)
	if was_dead:
		respawned.emit()
	_notifying = false
	return true
