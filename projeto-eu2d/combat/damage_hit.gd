class_name DamageHit
extends RefCounted

var amount: int
## World-space origin. Vector2.INF indicates an unknown origin.
var origin: Vector2
## Direction in which the hit travels. Zero falls back to the origin.
var direction: Vector2
## Horizontal speed magnitude and signed vertical impulse. INF means use receiver defaults.
var knockback: Vector2
var attacker: Node
## Seconds of invulnerability after a nonfatal hit. INF uses the receiver's default.
var invulnerability_duration: float = INF

func _init(
	damage: int, impact_origin: Vector2 = Vector2.INF, impact_direction: Vector2 = Vector2.ZERO,
	impact_knockback: Vector2 = Vector2.INF, source: Node = null
) -> void:
	amount = damage
	origin = impact_origin
	direction = impact_direction
	knockback = impact_knockback
	attacker = source

func horizontal_direction(receiver_position: Vector2) -> float:
	if direction.is_finite() and not is_zero_approx(direction.x):
		return signf(direction.x)
	if origin.is_finite():
		return signf(receiver_position.x - origin.x)
	return 0.0
