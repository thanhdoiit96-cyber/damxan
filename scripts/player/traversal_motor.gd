class_name TraversalMotor
extends Node

enum Mode { FREE, WALL, HANG, MANTLE, SWING }
const SWING_APPROACH_RADIUS: float = 190.0
const SWING_CATCH_RADIUS: float = 126.0
const SWING_HAND_HEIGHT: float = 58.0
const SWING_MAX_LENGTH: float = 88.0
const ASSISTED_GRAB_BUFFER: float = 0.48
const ASSISTED_SWING_RADIUS: float = 148.0
var mode: Mode = Mode.FREE
var actor: CharacterBody2D
var config: MovementConfig
var direction: float = 1.0
var surface: StaticBody2D
var wall_contact_x: float = 0.0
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
var swing_points: PackedVector2Array = []
var swing_exits: Dictionary[int, StaticBody2D] = {}
var swing_anchor: Vector2
var active_swing_point: int = -1
var released_swing_point: int = -1
var swing_length: float = 0.0
var swing_angle: float = 0.0
var swing_speed: float = 0.0
var assisted_swing := false
var grab_buffer_left := 0.0

func _ready() -> void:
	actor = get_parent()
	config = actor.movement
	body_collider = actor.get_node("CollisionShape2D")
	half_width = (body_collider.shape as RectangleShape2D).size.x / 2.0

func cancel(with_delay: bool = true) -> void:
	if not with_delay:
		released_swing_point = -1
	elif mode == Mode.SWING:
		released_swing_point = active_swing_point
	mode = Mode.FREE
	surface = null
	mantle_elapsed = 0.0
	jump_lock_left = 0.0
	blocked_left = 0.0
	grab_buffer_left = 0.0
	regrab_left = config.regrab_seconds if with_delay else 0.0
	require_release = Input.is_action_pressed("grab")

func _ray(from: Vector2, to: Vector2) -> Dictionary:
	return actor.get_world_2d().direct_space_state.intersect_ray(PhysicsRayQueryParameters2D.create(from, to, 1))

func _grippable(hit: Dictionary) -> bool:
	return not hit.is_empty() and hit.collider is StaticBody2D and not hit.collider is AnimatableBody2D and hit.collider.is_in_group("climbable")

func has_approach_surface(axis: float, stow_seconds: float) -> bool:
	var toward: float = actor.facing if is_zero_approx(axis) else signf(axis)
	var distance: float = config.wall_probe_distance + absf(actor.velocity.x) * stow_seconds
	for height in [-32.0, 8.0, 48.0]:
		var origin: Vector2 = actor.global_position + Vector2(0, height)
		var hit := _ray(origin, origin + Vector2(toward * distance, 0))
		if _grippable(hit) and hit.normal.x * toward < -0.8:
			return true
	return false

func swing_hand_position() -> Vector2:
	return actor.global_position - Vector2(0, SWING_HAND_HEIGHT)

func nearby_swing_point(radius: float) -> int:
	var hand: Vector2 = swing_hand_position()
	var nearest: int = -1
	var best: float = radius * radius
	for index in swing_points.size():
		var anchor: Vector2 = swing_points[index]
		var distance: float = hand.distance_squared_to(anchor)
		if hand.y > anchor.y + 12.0 and distance < best:
			nearest = index
			best = distance
	return nearest

func swing_has_exit() -> bool:
	return is_instance_valid(swing_exits.get(active_swing_point))

func _try_swing_exit(axis: float) -> bool:
	if is_zero_approx(axis) or not swing_has_exit():
		return false
	var target: StaticBody2D = swing_exits[active_swing_point]
	if (target.global_position.x - actor.global_position.x) * axis <= 0.0:
		return false
	direction = signf(axis)
	if not _try_ledge(target):
		return false
	actor.facing = direction
	released_swing_point = active_swing_point
	return true

func _step_swing(delta: float, allowed: bool, grabbing: bool) -> bool:
	if not allowed:
		if mode == Mode.SWING:
			cancel()
		return false
	if mode == Mode.FREE:
		if actor.is_on_floor():
			released_swing_point = -1
			return false
		if not grabbing or require_release or regrab_left > 0.0:
			return false
		if assisted_swing and _try_mapped_ledge():
			return true
		var index := nearby_swing_point(ASSISTED_SWING_RADIUS if assisted_swing else SWING_CATCH_RADIUS)
		if index < 0 or index == released_swing_point:
			return false
		var hand: Vector2 = swing_hand_position()
		swing_anchor = swing_points[index]
		if not _ray(hand, swing_anchor).is_empty():
			return false
		var arm: Vector2 = hand - swing_anchor
		swing_length = minf(arm.length(), SWING_MAX_LENGTH)
		swing_angle = atan2(arm.x, arm.y)
		swing_speed = actor.velocity.dot(Vector2(cos(swing_angle), -sin(swing_angle))) / swing_length
		active_swing_point = index
		mode = Mode.SWING
		_secure_assisted_grip()
		actor.buffer_left = 0.0
		actor.coyote_left = 0.0
		actor.movement_event.emit(&"swing_grip")
	var launch: bool = Input.is_action_just_pressed("jump")
	var axis: float = Input.get_axis("move_left", "move_right")
	if grabbing and _try_swing_exit(axis):
		return true
	if not grabbing or launch or (assisted_swing and Input.is_action_pressed("climb_down")):
		var travel: float = signf(swing_speed) if absf(swing_speed) > 0.1 else actor.facing
		cancel()
		jump_lock_left = config.wall_jump_lock_seconds
		if launch:
			actor.velocity = Vector2(travel * maxf(absf(actor.velocity.x), config.run_speed), minf(actor.velocity.y, -430.0))
			actor.movement_event.emit(&"swing_release")
			return true
		return false
	if not is_zero_approx(axis):
		actor.facing = signf(axis)
	swing_speed = clampf(swing_speed + (axis * 13.0 - sin(swing_angle) * 9.0) * delta, -8.0, 8.0)
	swing_angle = clampf(swing_angle + swing_speed * delta, -1.36, 1.36)
	if absf(swing_angle) >= 1.36:
		swing_speed = 0.0
	var target := swing_anchor + Vector2(sin(swing_angle), cos(swing_angle)) * swing_length + Vector2(0, SWING_HAND_HEIGHT)
	var displacement: Vector2 = target - actor.global_position
	actor.velocity = Vector2(cos(swing_angle), -sin(swing_angle)) * swing_speed * swing_length
	if actor.move_and_collide(displacement) != null:
		if not _try_swing_exit(axis):
			cancel()
			actor.velocity = Vector2.ZERO
	return true

func _try_mapped_ledge() -> bool:
	var axis := Input.get_axis("move_left", "move_right")
	direction = actor.facing if is_zero_approx(axis) else signf(axis)
	for target in swing_exits.values():
		if is_instance_valid(target) and _try_ledge(target):
			_secure_assisted_grip()
			return true
	return false

func _secure_assisted_grip() -> void:
	if not assisted_swing:
		return
	grab_buffer_left = 0.0
	if actor.equipment != null:
		actor.equipment.secure_for_grip()

func body_clear(at: Vector2) -> bool:
	var query := PhysicsShapeQueryParameters2D.new()
	query.shape = body_collider.shape
	var body_transform: Transform2D = actor.global_transform
	body_transform.origin = at
	query.transform = body_transform * body_collider.transform
	query.collision_mask = 1
	return actor.get_world_2d().direct_space_state.intersect_shape(query).is_empty()

func _try_ledge(target: StaticBody2D = null) -> bool:
	var origin: Vector2 = actor.global_position
	var top: Dictionary = _ray(origin + Vector2(direction * (half_width + 10), -config.hang_hand_height - 32), origin + Vector2(direction * (half_width + 10), -config.hang_hand_height + 16))
	if not _grippable(top) or top.normal.y > -0.8:
		return false
	if target != null and top.collider != target:
		return false
	var side: Dictionary = _ray(Vector2(origin.x, top.position.y + 8), Vector2(origin.x + direction * (half_width + 26), top.position.y + 8))
	if not _grippable(side) or side.collider != top.collider or side.normal.x * direction > -0.8:
		return false
	var grip_margin := 5.0 if assisted_swing else 2.0
	var destination := Vector2(side.position.x - direction * (half_width + grip_margin), top.position.y + config.hang_hand_height)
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
	if assisted_swing:
		grab_buffer_left = maxf(0.0, grab_buffer_left - delta)
		if allowed and Input.is_action_just_pressed("grab") and not require_release:
			grab_buffer_left = ASSISTED_GRAB_BUFFER
		grabbing = grabbing or grab_buffer_left > 0.0 or mode == Mode.SWING
	if not swing_points.is_empty() and mode in [Mode.FREE, Mode.SWING]:
		return _step_swing(delta, allowed, grabbing)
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
			if not swing_points.is_empty():
				actor.movement_event.emit(&"swing_mantle_completed")
		return true
	if mode == Mode.HANG:
		var from_swing: bool = not swing_points.is_empty()
		if Input.is_action_pressed("climb_down") or (not from_swing and not grabbing):
			cancel()
			actor.movement_event.emit(&"drop")
			return false
		if Input.is_action_just_pressed("jump") or (not from_swing and Input.is_action_pressed("climb_up")):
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
		wall_contact_x = wall.position.x
		var vertical: float = Input.get_axis("climb_up", "climb_down")
		actor.velocity = Vector2(direction * 20, vertical * config.climb_speed)
		actor.move_and_slide()
		return true
	return false
