class_name PlayerMeleeAttack
extends Resource

@export_range(1, 1000, 1, "or_greater") var damage := 10
@export_range(0.0, 1000.0, 0.01, "or_greater") var stamina_cost := 10.0
@export var hitbox_offset := Vector2.ZERO
@export var hitbox_size := Vector2(1, 1)
## Inclusive zero-based indexes into SpriteFrames.
@export var impact_frames := Vector2i.ZERO
## Right-facing rectangles relative to the feet, keyed by active frame index.
@export var hitbox_overrides: Dictionary[int, Rect2] = {}
## INF on either axis uses the receiver's default for that axis.
@export var knockback := Vector2.INF
