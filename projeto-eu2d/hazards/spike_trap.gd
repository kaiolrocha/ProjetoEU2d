extends Node2D

const PlayerController = preload("res://player/player.gd")

@export_range(1, 1000, 1, "or_greater", "suffix:HP") var damage: int = 25
@export_range(0.05, 10.0, 0.05, "or_greater", "suffix:s") var damage_invulnerability: float = 0.5
@export_range(0.0, 1000.0, 1.0, "or_greater", "suffix:px/s") var knockback_horizontal: float = 180.0
@export_range(0.0, 1000.0, 1.0, "or_greater", "suffix:px/s") var knockback_vertical: float = 220.0

@onready var damage_area: Area2D = $DamageArea

var contacts_without_invulnerability: Dictionary[int, bool] = {}

func _ready() -> void:
	damage_area.area_exited.connect(_on_area_exited)

func _physics_process(_delta: float) -> void:
	for area in damage_area.get_overlapping_areas():
		var hurtbox := area as CombatHurtbox
		if hurtbox == null:
			continue
		var player := hurtbox.get_parent() as PlayerController
		var health := hurtbox.health
		if player == null or health == null or health.is_dead() or health.is_invulnerable():
			continue
		var contact_id := hurtbox.get_instance_id()
		if contacts_without_invulnerability.has(contact_id):
			continue

		var direction := Vector2.LEFT if player.global_position.x < global_position.x else Vector2.RIGHT
		# The player adds the impulse to its velocity, so cancel any descent first.
		var vertical_impulse := -knockback_vertical - maxf(player.velocity.y, 0.0)
		var knockback := Vector2(knockback_horizontal, vertical_impulse)
		var hit := DamageHit.new(damage, global_position, direction, knockback, self)
		hit.invulnerability_duration = damage_invulnerability
		if hurtbox.take_damage(hit) and health.is_alive() and not health.is_invulnerable():
			# With invulnerability disabled, allow just one hit per contact.
			contacts_without_invulnerability[contact_id] = true

func _on_area_exited(area: Area2D) -> void:
	contacts_without_invulnerability.erase(area.get_instance_id())
