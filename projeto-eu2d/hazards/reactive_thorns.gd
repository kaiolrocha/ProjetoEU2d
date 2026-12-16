extends "res://hazards/spike_trap.gd"

enum Phase { IDLE, WARNING, EXTENDING, STRIKE, RETRACTING, REST }

@export_group("Ciclo")
## Tempo do aviso antes da projeção. O V3 reserva 0,65 s para cruzar correndo.
@export_range(0.05, 3.0, 0.01, "suffix:s") var warning_time := 0.32
## Os espinhos começam a subir, ainda sem dano.
@export_range(0.05, 1.0, 0.01, "suffix:s") var extension_time := 0.12
## Única fase com dano por contato.
@export_range(0.05, 2.0, 0.01, "suffix:s") var strike_time := 0.26
@export_range(0.05, 1.0, 0.01, "suffix:s") var retraction_time := 0.16
@export_range(0.1, 10.0, 0.05, "suffix:s") var rest_time := 1.2
@export var warning_color := Color(1.65, 0.85, 0.45)

@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var sensor: Area2D = $DetectionArea
var phase := Phase.IDLE
var remaining := 0.0


func _ready() -> void:
	super()
	_enter(Phase.IDLE, 0.0)


func _physics_process(delta: float) -> void:
	if phase == Phase.IDLE:
		for area in sensor.get_overlapping_areas():
			if area is CombatHurtbox and area.get_parent() is PlayerController and area.health.is_alive():
				_enter(Phase.WARNING, warning_time)
				break
		return

	remaining -= delta
	if phase == Phase.STRIKE:
		super(delta)
	if remaining > 0:
		return
	match phase:
		Phase.WARNING: _enter(Phase.EXTENDING, extension_time)
		Phase.EXTENDING: _enter(Phase.STRIKE, strike_time)
		Phase.STRIKE: _enter(Phase.RETRACTING, retraction_time)
		Phase.RETRACTING: _enter(Phase.REST, rest_time)
		Phase.REST: _enter(Phase.IDLE, 0.0)


func _enter(next: Phase, duration: float) -> void:
	phase = next
	remaining = duration
	sprite.frame = phase
	sprite.self_modulate = warning_color if phase == Phase.WARNING else Color.WHITE
	# O traversal também consulta monitoring ao planejar os apoios.
	damage_area.monitoring = phase == Phase.STRIKE
	if phase != Phase.STRIKE:
		contacts_without_invulnerability.clear()
