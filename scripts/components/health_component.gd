class_name HealthComponent
extends Node

signal damaged(event: DamageEvent)
signal died
signal parried(event: DamageEvent)
signal blocked(event: DamageEvent, chip_damage: float)
const GUARD_DAMAGE_MULTIPLIER: float = 0.25
var parry_left: float = 0.0
var guard_facing: float = 1.0
var shield_guard: bool = false
@export var max_health: float = 100.0
@export var invulnerability_s: float = 0.0
var current_health: float
var invulnerability_left: float = 0.0
var minimum_combat_health: float = 0.0
# High-water mark per source: bounded by source count, no growing attack history.
var last_attack_by_source: Dictionary = {}

func _ready() -> void:
	reset()

func reset() -> void:
	parry_left = 0.0
	shield_guard = false
	current_health = max_health
	invulnerability_left = 0.0
	last_attack_by_source.clear()

func _physics_process(delta: float) -> void:
	parry_left = maxf(0.0, parry_left - delta)
	invulnerability_left = maxf(0.0, invulnerability_left - delta)

func receive(event: DamageEvent) -> bool:
	if event.target_id != get_instance_id() or event.damage <= 0.0 or not is_finite(event.damage):
		return false
	if current_health <= 0.0 or invulnerability_left > 0.0:
		return false
	if event.attack_instance_id <= int(last_attack_by_source.get(event.source_id, -1)):
		return false
	last_attack_by_source[event.source_id] = event.attack_instance_id
	var from_front: bool = event.direction.x * guard_facing < 0.0
	if parry_left > 0.0 and from_front:
		parry_left = 0.0
		parried.emit(event)
		return false
	var damage_floor := clampf(minimum_combat_health, 0.0, current_health)
	if shield_guard and from_front and (event.tags.has(&"melee") or event.tags.has(&"projectile")):
		var chip_damage: float = event.damage * GUARD_DAMAGE_MULTIPLIER
		current_health = maxf(damage_floor, current_health - chip_damage)
		invulnerability_left = invulnerability_s
		blocked.emit(event, chip_damage)
		if current_health == 0.0:
			_emit_defeat()
		return false
	current_health = maxf(damage_floor, current_health - event.damage)
	invulnerability_left = invulnerability_s
	damaged.emit(event)
	if current_health == 0.0:
		_emit_defeat()
	return true

func defeat() -> bool:
	if current_health <= 0:
		return false
	current_health = 0
	invulnerability_left = 0
	_emit_defeat()
	return true

func _emit_defeat() -> void:
	parry_left = 0
	shield_guard = false
	died.emit()
