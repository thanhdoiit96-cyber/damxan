extends "res://scripts/player/equipment_preview_visuals.gd"
## Registered painted cutout rig. Gameplay and equipment state remain external.
const SOURCE: TrailBodySource = preload("res://data/player/trail_01/body-source-v02.tres")
const REGISTRATION = preload("res://scripts/player/trail_joint_registration.gd")
const LEG_LENGTH: float = 16.5
const ARM_LENGTH: float = 12.0
const HIP_HEIGHT: float = 38.0
const SOLE_HEIGHT: float = 6.0
var show_guides: bool = false
var parts: Dictionary = {}
var cycle: float = 0.25
var travel_phase: float = 0.25
var gait: StringName = &"idle"
var stride_length: float = 48
var lift: float = 5
var duty: float = 0.62
var motion_weight: float = 0
var body_offset := Vector2.ZERO
var feet: Array[Vector2] = [Vector2(-3, -6), Vector2(4, -6)]
var planted: Array[bool] = [false, false]
var plant_world: Array[Vector2] = [Vector2.ZERO, Vector2.ZERO]
var world_feet: Array[Vector2] = [Vector2.ZERO, Vector2.ZERO]
var swinging: Array[bool] = [false, false]
var swing_from: Array[Vector2] = [Vector2.ZERO, Vector2.ZERO]
var swing_start: Array[float] = [0.0, 0.0]
var swing_span: Array[float] = [1.0, 1.0]
var settle_from: Array[Vector2] = [Vector2.ZERO, Vector2.ZERO]
var settle_time: Array[float] = [-1.0, -1.0]
var last_position := Vector2.ZERO
var last_facing: float = 1
var was_grounded: bool = false
var was_moving: bool = false
var knees: Array[Vector2] = [Vector2.ZERO, Vector2.ZERO]
var elbows: Array[Vector2] = [Vector2.ZERO, Vector2.ZERO]
var joints_initialized: bool = false

func _ready() -> void:
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	for id in SOURCE.regions:
		var texture := AtlasTexture.new()
		texture.atlas = SOURCE.atlas
		texture.region = SOURCE.regions[id]
		texture.filter_clip = true
		parts[id] = texture
	actor.respawned.connect(reset_pose)
	reset_pose()

func reset_pose() -> void:
	travel_phase = 0.25
	cycle = 0.25
	feet = [Vector2(-3, -6), Vector2(4, -6)]
	for i in range(2):
		world_feet[i] = actor.global_position + Vector2(feet[i].x * actor.facing, feet[i].y)
		plant_world[i] = world_feet[i]
		planted[i] = false
		swinging[i] = false
		settle_time[i] = -1
	last_position = actor.global_position
	last_facing = actor.facing
	was_grounded = false
	was_moving = false
	joints_initialized = false
	gait = &"idle"
	clock = 0
	motion_weight = 0
	body_offset = Vector2.ZERO

func _smooth_max(a: float, b: float, width: float = 0.3) -> float:
	return (a + b + sqrt((a - b) * (a - b) + width * width)) * 0.5

func _ease(t: float) -> float:
	t = clampf(t, 0, 1)
	return t * t * (3 - 2 * t)

func _advance_feet(distance: float, delta: float, moving: bool, grounded: bool) -> void:
	if moving:
		travel_phase += distance / stride_length
		cycle = fposmod(travel_phase, 1)
		for i in range(2):
			settle_time[i] = -1
			var phase: float = fposmod(travel_phase + i * 0.5, 1)
			if phase < duty:
				if swinging[i]:
					# Landing uses the continuous swing endpoint, never a fresh forward snap.
					var forward: float = stride_length * duty * 0.5 - phase * stride_length
					world_feet[i] = actor.global_position + Vector2(actor.facing * forward, -SOLE_HEIGHT)
					swinging[i] = false
					planted[i] = false
				if not planted[i]:
					plant_world[i] = world_feet[i]
					planted[i] = true
				world_feet[i] = plant_world[i]
			else:
				if not swinging[i]:
					swing_from[i] = world_feet[i]
					swing_start[i] = travel_phase
					swing_span[i] = maxf(0.03, 1 - phase)
					swinging[i] = true
					planted[i] = false
				var t: float = clampf((travel_phase - swing_start[i]) / swing_span[i], 0, 1)
				var forward: float = stride_length * (1 - phase + duty * 0.5)
				var destination: Vector2 = actor.global_position + Vector2(actor.facing * forward, -SOLE_HEIGHT)
				world_feet[i] = swing_from[i].lerp(destination, _ease(t)) + Vector2(0, -lift * pow(sin(PI * t), 2))
	elif grounded:
		for i in range(2):
			var rest: Vector2 = actor.global_position + Vector2(actor.facing * (-3 if i == 0 else 4), -SOLE_HEIGHT)
			if world_feet[i].distance_to(rest) < 0.05:
				world_feet[i] = rest
				planted[i] = true
				settle_time[i] = -1
			elif not planted[i] or absf(world_feet[i].x - actor.global_position.x) > 10:
				# Finish a small recovery step instead of snapping both feet to idle.
				if settle_time[i] < 0:
					settle_time[i] = 0
					settle_from[i] = world_feet[i]
				settle_time[i] = minf(0.18, settle_time[i] + delta)
				var t: float = settle_time[i] / 0.18
				world_feet[i] = settle_from[i].lerp(rest, _ease(t)) + Vector2(0, -2 * pow(sin(PI * t), 2))
				planted[i] = t >= 1
				swinging[i] = false
	else:
		for i in range(2):
			planted[i] = false
			swinging[i] = false
			var target := Vector2(-7 if i == 0 else 8, -12 if i == 0 else -6)
			if actor.traversal.mode == TraversalMotor.Mode.WALL:
				target = Vector2(12, -10 if i == 0 else -23)
			var desired: Vector2 = actor.global_position + Vector2(target.x * actor.facing, target.y)
			world_feet[i] = world_feet[i].lerp(desired, 1 - exp(-18 * delta))
	for i in range(2):
		feet[i] = Vector2((world_feet[i].x - actor.global_position.x) * actor.facing, world_feet[i].y - actor.global_position.y)

func _physics_process(delta: float) -> void:
	var distance: float = absf(actor.global_position.x - last_position.x)
	var grounded: bool = actor.is_on_floor()
	var moving: bool = absf(actor.velocity.x) > 4 and grounded and actor.health.current_health > 0 and actor.hurt_left <= 0
	if actor.global_position.distance_to(last_position) > 80 or (grounded and not was_grounded):
		for i in range(2):
			world_feet[i] = actor.global_position + Vector2(actor.facing * (-3 if i == 0 else 4), -SOLE_HEIGHT)
			planted[i] = false
			swinging[i] = false
		joints_initialized = false
	if actor.facing != last_facing:
		for i in range(2):
			knees[i].x *= -1
			elbows[i].x *= -1
	gait = (&"slow_walk" if actor.movement.run_speed < 100 else (&"walk" if actor.movement.run_speed < 200 else &"run")) if moving else (&"idle" if grounded else &"air")
	var factor: float = 1 - exp(-10 * delta)
	stride_length = lerpf(stride_length, 36 if gait == &"slow_walk" else (48 if gait == &"walk" else 60), factor)
	lift = lerpf(lift, 3 if gait == &"slow_walk" else (5 if gait == &"walk" else 8), factor)
	duty = lerpf(duty, 0.42 if gait == &"run" else 0.62, factor)
	motion_weight = move_toward(motion_weight, minf(1, absf(actor.velocity.x) / maxf(1, actor.movement.run_speed)) if moving else 0, delta * 8)
	_advance_feet(distance, delta, moving, grounded)
	var bias: float = 2.3 if gait == &"run" else (1.0 if gait == &"walk" else 0.4)
	var wave: float = (1 - cos(cycle * TAU * 2)) * 0.5
	var bob: float = (bias + wave * (0.8 if gait == &"run" else 0.35)) * motion_weight + sin(clock * TAU / 2.4) * 0.15 * (1 - motion_weight)
	var target_offset := Vector2((2.3 if gait == &"run" else 0.6) * motion_weight, bob)
	if actor.traversal.mode == TraversalMotor.Mode.MANTLE:
		var contact: Vector2 = actor.traversal.edge - actor.global_position
		target_offset = Vector2(minf(0, contact.x * actor.facing + 8), clampf(contact.y + 36, 0, 40))
	body_offset = body_offset.lerp(target_offset, 1 - exp(-14 * delta))
	if grounded:
		for i in range(2):
			var dx: float = feet[i].x - ((-1.5 if i == 0 else 1.5) + body_offset.x * 0.2)
			var reach: float = sqrt(maxf(1, pow(LEG_LENGTH * 2 - 0.35, 2) - dx * dx))
			body_offset.y = _smooth_max(body_offset.y, feet[i].y + HIP_HEIGHT - reach)
	if actor.traversal.mode in [TraversalMotor.Mode.HANG, TraversalMotor.Mode.MANTLE]:
		for i in range(2):
			var contact: Vector2 = hand_targets()[i]
			var reach: Vector2 = contact - shoulder_socket(i == 1)
			if reach.length() > ARM_LENGTH * 2 - 3:
				body_offset += reach - reach.normalized() * (ARM_LENGTH * 2 - 3)
	var hands: Array[Vector2] = hand_targets()
	for i in range(2):
		knees[i] = _stable_joint(hip_socket(i == 0), feet[i], LEG_LENGTH, -1, knees[i])
		var wrist: Vector2 = hand_pose(i, hands[i]).wrist
		elbows[i] = _stable_joint(shoulder_socket(i == 1), wrist, ARM_LENGTH, 1, elbows[i])
	joints_initialized = true
	last_position = actor.global_position
	last_facing = actor.facing
	was_grounded = grounded
	was_moving = moving

func foot_world(index: int) -> Vector2:
	return world_feet[index]

func attachment_weight() -> float:
	return _ease(equipment.storage_weight() / 0.65)

func item_position(item: StringName) -> Vector2:
	return hand_socket(item).lerp(carry_socket(item), attachment_weight())

func hand_socket(item: StringName) -> Vector2:
	return (Vector2(12, -36) if item == &"shield" else Vector2(15, -37)) + body_offset

func carry_socket(item: StringName) -> Vector2:
	return (Vector2(-7, -45) if item != &"dao" else Vector2(-8, -37)) + body_offset

func hip_socket(far: bool) -> Vector2:
	return Vector2(-1.5 if far else 1.5, -HIP_HEIGHT) + Vector2(body_offset.x * 0.2, body_offset.y)

func shoulder_socket(far: bool) -> Vector2:
	return Vector2(-3 if far else 4, -52) + body_offset

func _free_hands() -> Array[Vector2]:
	var swing: float = sin(cycle * TAU) * (4 if gait == &"run" else 2.5) * motion_weight
	var result: Array[Vector2] = [Vector2(7 - swing, -27) + body_offset, Vector2(-5 + swing, -27) + body_offset]
	var prepare: bool = Input.is_action_pressed("grab") and not actor.input_locked and not equipment.release_before_regrab
	if actor.traversal.mode == TraversalMotor.Mode.WALL or (prepare and actor.traversal.mode == TraversalMotor.Mode.FREE):
		result = [Vector2(18, -52), Vector2(18, -43)]
	elif actor.traversal.mode in [TraversalMotor.Mode.HANG, TraversalMotor.Mode.MANTLE]:
		var contact: Vector2 = actor.traversal.edge - actor.global_position
		result = [Vector2(contact.x * actor.facing, contact.y), Vector2(contact.x * actor.facing - 3, contact.y)]
	return result

func hand_targets() -> Array[Vector2]:
	var free: Array[Vector2] = _free_hands()
	var result: Array[Vector2] = free.duplicate()
	var weight: float = attachment_weight()
	if equipment.displayed_loadout != &"shield":
		result[0] = item_position(equipment.item_ids()[0])
	if equipment.displayed_loadout in [&"spear", &"crossbow"]:
		result[1] = result[0] + Vector2(-12, 0).rotated(-0.8 * weight)
	elif equipment.displayed_loadout in [&"shield", &"dao_shield"]:
		result[1] = item_position(&"shield")
	var release: float = _ease((equipment.storage_weight() - 0.65) / 0.35)
	for i in range(2):
		result[i] = result[i].lerp(free[i], release)
	return result

func hand_pose(index: int, contact: Vector2) -> Dictionary:
	var used: bool = (index == 0 and equipment.displayed_loadout != &"shield") or (index == 1 and equipment.displayed_loadout != &"dao")
	var release: float = _ease((equipment.storage_weight() - 0.65) / 0.35) if used else 1.0
	var free_angle: float = PI if actor.traversal.mode != TraversalMotor.Mode.FREE or (Input.is_action_pressed("grab") and not equipment.release_before_regrab) else 0
	var angle: float = lerp_angle(-PI / 2 - 0.8 * attachment_weight(), free_angle, release)
	var grip_offset := Vector2(0, 2.8).rotated(angle)
	return {"wrist": contact - grip_offset, "angle": angle, "contact": contact}

func _joint(a: Vector2, b: Vector2, first: float, second: float, bend: float) -> Vector2:
	var direction: Vector2 = (b - a).normalized()
	var distance: float = clampf(a.distance_to(b), 0.01, first + second - 0.01)
	var along: float = (first * first - second * second + distance * distance) / (2 * distance)
	return a + direction * along + Vector2(-direction.y, direction.x) * sqrt(maxf(0, first * first - along * along)) * bend

func _stable_joint(a: Vector2, b: Vector2, length: float, bend: float, _previous: Vector2) -> Vector2:
	# Keep the anatomical branch in character space, including after facing flips.
	# Nearest-solution selection can otherwise leave knees bent backwards after a turn.
	return _joint(a, b, length, length, bend)

func segment_transform(id: StringName, a: Vector2, b: Vector2) -> Transform2D:
	var data: Dictionary = REGISTRATION.SEGMENTS[id]
	var source_axis: Vector2 = (data.b - data.a).normalized()
	var source_side := Vector2(-source_axis.y, source_axis.x)
	var target_axis: Vector2 = (b - a).normalized()
	var target_side := Vector2(-target_axis.y, target_axis.x)
	var along: float = a.distance_to(b) / data.a.distance_to(data.b)
	var across: float = data.width / data.cross_width
	var x_axis: Vector2 = target_axis * source_axis.x * along + target_side * source_side.x * across
	var y_axis: Vector2 = target_axis * source_axis.y * along + target_side * source_side.y * across
	return Transform2D(x_axis, y_axis, a - x_axis * data.a.x - y_axis * data.a.y)

func _registered_segment(id: StringName, a: Vector2, b: Vector2) -> void:
	draw_set_transform_matrix(segment_transform(id, a, b))
	draw_texture(parts[id], Vector2.ZERO)
	draw_set_transform(Vector2.ZERO)

func hand_transform(id: StringName, pose: Dictionary) -> Transform2D:
	var data: Dictionary = REGISTRATION.HANDS[id]
	var source_angle: float = (data.grip - data.wrist).angle()
	var target_angle: float = (pose.contact - pose.wrist).angle()
	var factor: float = pose.contact.distance_to(pose.wrist) / data.grip.distance_to(data.wrist)
	var transform := Transform2D(target_angle - source_angle, Vector2.ONE * factor, 0, Vector2.ZERO)
	transform.origin = pose.wrist - transform.basis_xform(data.wrist)
	return transform

func _hand(far: bool, pose: Dictionary) -> void:
	var id: StringName = &"hand_far" if far else &"hand_near"
	draw_set_transform_matrix(hand_transform(id, pose))
	draw_texture(parts[id], Vector2.ZERO)
	draw_set_transform(Vector2.ZERO)

func _foot(far: bool, ankle: Vector2) -> void:
	var id: StringName = &"foot_far" if far else &"foot_near"
	var factor: float = 9.0 / parts[id].get_width()
	draw_set_transform(ankle - REGISTRATION.FEET[id] * factor, 0, Vector2.ONE * factor)
	draw_texture(parts[id], Vector2.ZERO)
	draw_set_transform(Vector2.ZERO)

func _piece(id: StringName, rect: Rect2) -> void:
	draw_texture_rect(parts[id], rect, false)

func _draw() -> void:
	if parts.is_empty() or not joints_initialized:
		return
	var contacts: Array[Vector2] = hand_targets()
	if attachment_weight() >= 0.5:
		for item in equipment.item_ids():
			_draw_item(item, item_position(item), attachment_weight())
	for i in range(2):
		_registered_segment(&"thigh_far" if i == 0 else &"thigh_near", hip_socket(i == 0), knees[i])
		_registered_segment(&"shin_far" if i == 0 else &"shin_near", knees[i], feet[i])
		_foot(i == 0, feet[i])
	var far_hand: Dictionary = hand_pose(1, contacts[1])
	_registered_segment(&"upper_far", shoulder_socket(true), elbows[1])
	_registered_segment(&"fore_far", elbows[1], far_hand.wrist)
	_hand(true, far_hand)
	_piece(&"torso", Rect2(Vector2(-7.25, -55) + body_offset, Vector2(14.5, 18)))
	_piece(&"cloth", Rect2(Vector2(-5.5, -37) + body_offset, Vector2(11, 9)))
	_piece(&"waist", Rect2(Vector2(-7.25, -41.5) + body_offset, Vector2(14.5, 4.5)))
	_piece(&"sash_tail", Rect2(Vector2(3.5, -39) + body_offset, Vector2(3, 13)))
	_piece(&"head", Rect2(Vector2(-6.2, -65) + body_offset, Vector2(11, 12.4)))
	var near_hand: Dictionary = hand_pose(0, contacts[0])
	_registered_segment(&"upper_near", shoulder_socket(false), elbows[0])
	_registered_segment(&"fore_near", elbows[0], near_hand.wrist)
	_hand(false, near_hand)
	if attachment_weight() < 0.5:
		for item in equipment.item_ids():
			_draw_item(item, item_position(item), attachment_weight())
	if show_guides:
		draw_rect(Rect2(-16, -64, 32, 64), Color(0.3, 0.9, 0.9, 0.7), false, 0.6)
		for i in range(2):
			draw_polyline(PackedVector2Array([hip_socket(i == 0), knees[i], feet[i]]), Color("74dfd0"), 0.6)
			for p in [hip_socket(i == 0), knees[i], feet[i], shoulder_socket(i == 1), elbows[i], hand_pose(i, contacts[i]).wrist]:
				draw_circle(p, 0.8, Color("f0c070"))
