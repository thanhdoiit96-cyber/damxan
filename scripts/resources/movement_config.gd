class_name MovementConfig
extends Resource

@export var run_speed: float = 260.0
@export var acceleration: float = 2200.0
@export var deceleration: float = 2600.0
@export var gravity: float = 1800.0
@export var jump_velocity: float = -620.0
@export var coyote_seconds: float = 0.1
@export var buffer_seconds: float = 0.12
@export var jump_cut: float = 0.45
@export var dash_speed: float = 620.0
@export var dash_seconds: float = 0.14
@export var dash_cooldown: float = 0.65

@export var parry_seconds: float = 0.12
@export var parry_cooldown: float = 0.5
@export var hurt_seconds: float = 0.2

@export_range(0, 1) var extra_jumps: int = 1
@export var air_jump_velocity: float = -570.0
@export var climbing_enabled: bool = true
@export var climb_speed: float = 120.0
@export var wall_probe_distance: float = 30.0
@export var hang_hand_height: float = 52.0
@export var mantle_seconds: float = 0.4
@export var regrab_seconds: float = 0.2
@export var wall_jump_push: float = 300.0
@export var wall_jump_velocity: float = -590.0
@export var wall_jump_lock_seconds: float = 0.12
