class_name TraversalMotor
extends Node

enum Mode { FREE, WALL, HANG, MANTLE }
var mode: Mode = Mode.FREE
var actor: CharacterBody2D
var config: MovementConfig
var direction: float = 1.0
var surface: StaticBody2D
var edge: Vector2
var hang_position: Vector2
var mantle_start: Vector2
var mantle_end: Vector2
var mantle_elapsed: float = 0.0
var regrab_left: float = 0.0
var jump_lock_left: float = 0.0
var require_release: bool = false
var blocked_left: float = 0.0
var half_width: float = 16.0
var body_collider: CollisionShape2D

func _ready() -> void:
	actor = get_parent()
	config = actor.movement
	body_collider = actor.get_node("CollisionShape2D")
	half_width = (body_collider.shape as RectangleShape2D).size.x / 2.0

func cancel(with_delay: bool = true) -> void:
	mode = Mode.FREE
	surface = null
	mantle_elapsed = 0.0
	jump_lock_left = 0.0
	blocked_left = 0.0
	regrab_left = config.regrab_seconds if with_delay else 0.0
	require_release = Input.is_action_pressed("grab")

func _ray(from: Vector2, to: Vector2) -> Dictionary:
	return actor.get_world_2d().direct_space_state.intersect_ray(PhysicsRayQueryParameters2D.create(from, to, 1))

func _grippable(hit: Dictionary) -> bool:
	return not hit.is_empty() and hit.collider is StaticBody2D and not hit.collider is AnimatableBody2D and hit.collider.is_in_group("climbable")

func body_clear(at: Vector2) -> bool:
	var query := PhysicsShapeQueryParameters2D.new()
	query.shape = body_collider.shape
	var body_transform: Transform2D = actor.global_transform
	body_transform.origin = at
	query.transform = body_transform * body_collider.transform
	query.collision_mask = 1
	return actor.get_world_2d().direct_space_state.intersect_shape(query).is_empty()

func _try_ledge() -> bool:
	var origin: Vector2 = actor.global_position
	var top: Dictionary = _ray(origin + Vector2(direction * (half_width + 10), -config.hang_hand_height - 32), origin + Vector2(direction * (half_width + 10), -config.hang_hand_height + 16))
	if not _grippable(top) or top.normal.y > -0.8:
		return false
	var side: Dictionary = _ray(Vector2(origin.x, top.position.y + 8), Vector2(origin.x + direction * (half_width + 26), top.position.y + 8))
	if not _grippable(side) or side.collider != top.collider or side.normal.x * direction > -0.8:
		return false
	var destination := Vector2(side.position.x - direction * (half_width + 2), top.position.y + config.hang_hand_height)
	if not body_clear(destination) or actor.test_move(actor.global_transform, destination - origin):
		return false
	surface = side.collider
	edge = Vector2(side.position.x, top.position.y)
	hang_position = destination
	actor.global_position = destination
	actor.velocity = Vector2.ZERO
	actor.buffer_left = 0
	actor.coyote_left = 0
	mode = Mode.HANG
	actor.movement_event.emit(&"ledge_hang")
	return true

func _begin_mantle() -> bool:
	mantle_end = Vector2(edge.x + direction * (half_width + 6), edge.y - 1)
	var raised := Vector2(hang_position.x, mantle_end.y)
	if not body_clear(mantle_end) or not body_clear(raised):
		if blocked_left <= 0:
			actor.movement_event.emit(&"mantle_blocked")
			blocked_left = 0.3
		return false
	mantle_start = actor.global_position
	mantle_elapsed = 0
	mode = Mode.MANTLE
	actor.movement_event.emit(&"mantle")
	return true

func step(delta: float, allowed: bool) -> bool:
	regrab_left = maxf(0, regrab_left - delta)
	jump_lock_left = maxf(0, jump_lock_left - delta)
	blocked_left = maxf(0, blocked_left - delta)
	var grabbing: bool = Input.is_action_pressed("grab")
	if not grabbing:
		require_release = false
	if not allowed:
		if mode != Mode.FREE:
			cancel()
		return false
	if mode != Mode.FREE and (not is_instance_valid(surface) or (surface.collision_layer & 1) == 0):
		cancel()
		return false
	if mode == Mode.MANTLE:
		mantle_elapsed += delta
		var progress: float = clampf(mantle_elapsed / config.mantle_seconds, 0, 1)
		var raised := Vector2(mantle_start.x, mantle_end.y)
		var next: Vector2 = mantle_start.lerp(raised, progress / 0.6) if progress < 0.6 else raised.lerp(mantle_end, (progress - 0.6) / 0.4)
		if actor.move_and_collide(next - actor.global_position) != null:
			cancel()
			actor.movement_event.emit(&"drop")
		elif progress >= 1:
			mode = Mode.FREE
			actor.velocity = Vector2.ZERO
			actor.air_jumps_left = config.extra_jumps
			actor.movement_event.emit(&"mantle_completed")
		return true
	if mode == Mode.HANG:
		if not grabbing or Input.is_action_pressed("climb_down"):
			cancel()
			actor.movement_event.emit(&"drop")
			return false
		if Input.is_action_just_pressed("jump") or Input.is_action_pressed("climb_up"):
			_begin_mantle()
		actor.velocity = Vector2.ZERO
		return true
	if mode == Mode.FREE:
		if not config.climbing_enabled or not grabbing or require_release or regrab_left > 0:
			return false
		direction = actor.facing
		if not actor.is_on_floor() and _try_ledge():
			return true
		var wall: Dictionary = _ray(actor.global_position + Vector2(0, -32), actor.global_position + Vector2(direction * config.wall_probe_distance, -32))
		if not _grippable(wall) or absf(wall.normal.x) < 0.8 or (actor.is_on_floor() and not Input.is_action_pressed("climb_up")):
			return false
		surface = wall.collider
		actor.buffer_left = 0
		actor.coyote_left = 0
		mode = Mode.WALL
		actor.movement_event.emit(&"wall_grip")
	if mode == Mode.WALL:
		if not grabbing:
			cancel()
			actor.movement_event.emit(&"drop")
			return false
		if Input.is_action_just_pressed("jump"):
			cancel()
			jump_lock_left = config.wall_jump_lock_seconds
			actor.velocity = Vector2(-direction * config.wall_jump_push, config.wall_jump_velocity)
			actor.facing = -direction
			actor.buffer_left = 0
			actor.coyote_left = 0
			actor.movement_event.emit(&"wall_jump")
			actor.move_and_slide()
			return true
		if _try_ledge():
			return true
		var wall: Dictionary = _ray(actor.global_position + Vector2(0, -32), actor.global_position + Vector2(direction * config.wall_probe_distance, -32))
		if not _grippable(wall) or wall.collider != surface:
			cancel()
			return false
		var vertical: float = Input.get_axis("climb_up", "climb_down")
		actor.velocity = Vector2(direction * 20, vertical * config.climb_speed)
		actor.move_and_slide()
		return true
	return false
