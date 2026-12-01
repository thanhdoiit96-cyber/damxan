class_name AttackData
extends Resource

@export var id: StringName = &"sandbox_light"
@export var damage: float = 25.0
@export var startup_s: float = 0.09
@export var active_s: float = 0.08
@export var recovery_s: float = 0.18
@export var knockback: Vector2 = Vector2.ZERO
@export var cancel_windows: Array[Vector2] = []
@export var multi_hit_interval_s: float = 0.0
@export var stamina_cost: float = 0.0
@export var hitbox_size: Vector2 = Vector2(72, 56)
@export var hitbox_offset: Vector2 = Vector2(48, -32)
