class_name BossConfig
extends Resource

@export var display_name: String = "SANDBOX BOSS"
@export var encounter_role: StringName = &"sandbox"
@export var phase_threshold: float = 0.5
@export var transition_s: float = 1.0
@export var chase_speed: float = 100.0
@export var gravity: float = 1800.0
@export var attack_range: float = 115.0
@export var parry_stagger_s: float = 1.0
@export var arena_left: float = 100.0
@export var arena_right: float = 1800.0
@export var guard_first_phase: bool = false
@export var phase_one: Array[BossPattern] = []
@export var phase_two: Array[BossPattern] = []
