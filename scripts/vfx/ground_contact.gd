extends Node

const BURST := preload("res://scripts/vfx/traversal_burst.gd")
@onready var settings: Node = get_node("/root/GameSettings")
var actor: CharacterBody2D
var weight := 1.0
var use_animation_steps := false
var previous_position := Vector2.ZERO
var previous_grounded := false
var airborne_for := 0.0
var falling_speed := 0.0
var step_distance := 0.0
var next_foot := -1.0
var step_pending := false
var step_offset := 0.0
var step_kind: StringName = &"ground_step"
var effects: Array[Node2D] = []

func _ready() -> void:
	reset_contact()

func reset_contact() -> void:
	previous_position = actor.global_position
	previous_grounded = false
	airborne_for = 0.0
	falling_speed = 0.0
	step_distance = 0.0
	next_foot = -1.0
	step_pending = false
	for effect in effects:
		if is_instance_valid(effect):
			effect.queue_free()
	effects.clear()

func queue_step(offset: float, kind: StringName = &"ground_step") -> void:
	step_pending = true
	step_offset = offset
	step_kind = kind

func _physics_process(delta: float) -> void:
	var at := actor.global_position
	var travel := at - previous_position
	var grounded := actor.is_on_floor()
	if absf(travel.x) > 100.0 or absf(travel.y) > 100.0 or not actor.is_visible_in_tree():
		reset_contact()
		return
	var speed := absf(travel.x) / maxf(delta, 0.001)
	var direction := signf(travel.x) if absf(travel.x) > 0.15 else 0.0
	if not grounded:
		if previous_grounded and actor.velocity.y < -100.0:
			_emit_contact(previous_position, &"ground_launch", direction, 0.92)
		airborne_for += delta
		falling_speed = maxf(falling_speed, actor.velocity.y)
	elif not previous_grounded:
		if airborne_for > 0.09 and falling_speed > 125.0:
			var force := clampf(falling_speed / 430.0, 0.66, 1.55)
			_emit_contact(at, &"ground_land", direction, force)
		airborne_for = 0.0
		falling_speed = 0.0
		step_distance = 0.0
	elif speed > 20.0:
		var strength := clampf(speed / 165.0, 0.36, 1.35)
		if use_animation_steps:
			if step_pending:
				_emit_contact(at + Vector2(step_offset, 0), step_kind, direction, strength)
		else:
			step_distance += absf(travel.x)
			var stride := clampf(20.0 + speed * 0.075 + (weight - 1.0) * 6.0, 20.0, 49.0)
			if step_distance >= stride:
				step_distance = fmod(step_distance, stride)
				_emit_contact(at + Vector2(next_foot * (4.0 + weight * 3.0), 0), &"ground_step", direction, strength)
				next_foot = -next_foot
	else:
		step_distance = 0.0
	previous_position = at
	previous_grounded = grounded
	step_pending = false

func _emit_contact(at: Vector2, kind: StringName, direction: float, strength: float) -> void:
	# Resolve the surface at the foot. Open air, ledges and background rocks do not emit dust.
	var query := PhysicsRayQueryParameters2D.create(at - Vector2(0, 13), at + Vector2(0, 22), actor.collision_mask)
	var hit := actor.get_world_2d().direct_space_state.intersect_ray(query)
	if hit.is_empty() or hit.normal.dot(Vector2.UP) < 0.66:
		return
	for index in range(effects.size() - 1, -1, -1):
		if not is_instance_valid(effects[index]):
			effects.remove_at(index)
	var burst: Node2D = BURST.new()
	burst.kind = kind
	burst.reduced = settings.values.reduced_flash
	burst.contact_power = strength * weight
	burst.contact_direction = direction
	burst.contact_seed = absi(roundi(hit.position.x * 19.0 + hit.position.y * 7.0))
	burst.lifetime = 0.22 + minf(burst.contact_power, 2.8) * 0.069
	actor.get_parent().add_child(burst)
	burst.global_position = hit.position + hit.normal
	var normal: Vector2 = hit.normal
	burst.global_rotation = Vector2(-normal.y, normal.x).angle()
	effects.append(burst)
