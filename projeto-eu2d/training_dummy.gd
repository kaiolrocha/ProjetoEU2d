extends StaticBody2D

@export_range(1, 1000, 1, "or_greater") var max_hp: int = 100
@export var log_damage: bool = true

@onready var health: CombatHealth = $Health
@onready var hurtbox: CombatHurtbox = $Hurtbox
@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var body_shape: CollisionShape2D = $CollisionShape2D
@onready var hurtbox_shape: CollisionShape2D = $Hurtbox/CollisionShape2D

func _enter_tree() -> void:
	# Configure the component before its _ready() initializes current HP.
	var health_component: CombatHealth = $Health
	health_component.max_hp = max_hp
	health_component.initial_hp = max_hp

func _ready() -> void:
	health.damage_received.connect(_on_damage_received)
	health.died.connect(_on_died)
	sprite.animation_finished.connect(_on_animation_finished)

func _on_damage_received(_hit: DamageHit, applied_damage: int) -> void:
	if log_damage:
		print("[%s] Dano: %d | HP: %d/%d" % [name, applied_damage, health.current_hp, health.max_hp])
	if health.is_alive():
		sprite.stop()
		sprite.play(&"dummy_hurt")

func _on_animation_finished() -> void:
	if sprite.animation == &"dummy_hurt" and health.is_alive():
		sprite.animation = &"dummy_idle"

func _on_died(_hit: DamageHit) -> void:
	hurtbox.set_receiving_damage(false)
	hurtbox_shape.set_deferred("disabled", true)
	body_shape.set_deferred("disabled", true)
	sprite.stop()
	hide()
	if log_damage:
		print("[%s] Destruído" % name)
	queue_free()
