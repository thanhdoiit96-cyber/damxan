class_name EnemyConfig
extends Resource

@export var speed: float = 90.0
@export var detection_radius: float = 360.0
@export var leash_radius: float = 430.0
@export var attack_range: float = 70.0
@export var telegraph_s: float = 0.5
@export var recover_s: float = 0.6
@export var stagger_s: float = 0.65
@export var gravity: float = 1800.0

@export var display_name: String = "GUARD"
@export var body_color: Color = Color(0.8, 0.3, 0.3)
@export var lunge_speed: float = 0.0
@export var role: StringName = &"melee"
@export var projectile_speed: float = 0.0
@export var projectile_damage: float = 0.0
@export var patrol_distance: float = 60.0
@export var max_health_override: float = 0.0
