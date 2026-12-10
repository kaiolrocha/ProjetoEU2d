class_name CombatHurtbox
extends Area2D

@export var health: CombatHealth

var _receiving_damage := true

func set_receiving_damage(enabled: bool) -> void:
	_receiving_damage = enabled
	set_deferred("monitorable", enabled)

func take_damage(hit: DamageHit) -> bool:
	if not _receiving_damage or health == null or hit == null or hit.attacker == get_parent():
		return false
	return health.take_damage(hit)
