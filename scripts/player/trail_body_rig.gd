extends "res://scripts/player/equipment_preview_visuals.gd"
## Painted modular source + distance-driven pose rig, opt-in attachment lab only.
const SOURCE: TrailBodySource = preload("res://data/player/trail_01/body-source-v02.tres")
const LEG_LENGTH: float = 16.0
const ARM_LENGTH: float = 12.0
var show_guides: bool = false
var parts: Dictionary = {}
var cycle: float = 0.25
var gait: StringName = &"idle"
var stride_length: float = 48
var lift: float = 5
var body_offset := Vector2.ZERO
var feet: Array[Vector2] = [Vector2(-4, -5), Vector2(5, -5)]
var planted: Array[bool] = [false, false]
var plant_world: Array[Vector2] = [Vector2.ZERO, Vector2.ZERO]
var last_position := Vector2.ZERO
var last_facing: float = 1
var was_grounded: bool = false
var was_moving: bool = false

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
	cycle = 0.25
	feet = [Vector2(-4, -5), Vector2(5, -5)]
	planted = [false, false]
	last_position = actor.global_position
	last_facing = actor.facing
	was_grounded = false
	was_moving = false
	gait = &"idle"
	clock = 0
	body_offset = Vector2.ZERO

func _physics_process(delta: float) -> void:
	var distance: float = absf(actor.global_position.x - last_position.x)
	var moving: bool = absf(actor.velocity.x) > 4 and actor.is_on_floor() and actor.health.current_health > 0 and actor.hurt_left <= 0
	var grounded: bool = actor.is_on_floor()
	if actor.global_position.distance_to(last_position) > 80 or actor.facing != last_facing or (grounded and not was_grounded):
		planted = [false, false]
		cycle = 0.25
	if moving:
		gait = &"slow_walk" if actor.movement.run_speed < 100 else (&"walk" if actor.movement.run_speed < 200 else &"run")
		stride_length = 36 if gait == &"slow_walk" else (48 if gait == &"walk" else 60)
		lift = 3 if gait == &"slow_walk" else (5 if gait == &"walk" else 9)
		cycle = fposmod(cycle + distance / stride_length, 1)
		for i in range(2):
			var phase: float = fposmod(cycle + i * 0.5, 1)
			if phase < 0.5:
				if not planted[i]:
					var forward: float = feet[i].x if not was_moving else stride_length / 4
					plant_world[i] = actor.global_position + Vector2(actor.facing * forward, -5)
					planted[i] = true
				feet[i] = Vector2((plant_world[i].x - actor.global_position.x) * actor.facing, plant_world[i].y - actor.global_position.y)
			else:
				planted[i] = false
				var t: float = (phase - 0.5) * 2
				feet[i] = Vector2(lerpf(-stride_length / 4, stride_length / 4, t), -5 - sin(PI * t) * lift)
	else:
		gait = &"idle" if grounded else &"air"
		planted = [false, false]
		feet[0] = Vector2(-4, -5) if grounded else Vector2(-8, -10)
		feet[1] = Vector2(5, -5) if grounded else Vector2(9, -5)
		if actor.traversal.mode == TraversalMotor.Mode.WALL:
			feet[0] = Vector2(12, -10)
			feet[1] = Vector2(12, -23)
	var bias: float = 5 if gait == &"run" else (2 if gait == &"walk" else (0.5 if moving else 0))
	var bob: float = bias + absf(sin(cycle * TAU * 2)) * (1.5 if gait == &"run" else 0.7) if moving else sin(clock * TAU / 2.4) * 0.25
	var target_offset := Vector2(3 if gait == &"run" else (1 if moving else 0), bob)
	if actor.traversal.mode == TraversalMotor.Mode.MANTLE:
		var contact_y: float = actor.traversal.edge.y - actor.global_position.y
		var contact_x: float = (actor.traversal.edge.x - actor.global_position.x) * actor.facing
		target_offset = Vector2(minf(0, contact_x + 8), clampf(contact_y + 35, 0, 38))
	body_offset = body_offset.lerp(target_offset, 1.0 - exp(-12.0 * delta))
	if grounded and moving:
		for i in range(2):
			var dx: float = feet[i].x - ((-2.0 if i == 0 else 2.0) + body_offset.x * 0.25)
			var vertical_reach: float = sqrt(maxf(1, pow(LEG_LENGTH * 2 - 0.1, 2) - dx * dx))
			body_offset.y = maxf(body_offset.y, feet[i].y + 35 - vertical_reach)
	if actor.traversal.mode in [TraversalMotor.Mode.HANG, TraversalMotor.Mode.MANTLE]:
		# Move the torso toward the fixed contact instead of stretching forearms.
		for i in range(2):
			var contact: Vector2 = hand_targets()[i]
			var shoulder: Vector2 = shoulder_socket(i == 1)
			var reach: Vector2 = contact - shoulder
			if reach.length() > ARM_LENGTH * 2 - 0.2:
				body_offset += reach - reach.normalized() * (ARM_LENGTH * 2 - 0.2)
	last_position = actor.global_position
	last_facing = actor.facing
	was_grounded = grounded
	was_moving = moving

func foot_world(index: int) -> Vector2:
	return actor.global_position + Vector2(feet[index].x * actor.facing, feet[index].y)

func hand_socket(item: StringName) -> Vector2:
	return (Vector2(12, -36) if item == &"shield" else Vector2(20, -39)) + body_offset

func carry_socket(item: StringName) -> Vector2:
	return (Vector2(-7, -45) if item != &"dao" else Vector2(-9, -31)) + body_offset

func hip_socket(far: bool) -> Vector2:
	return Vector2(-2 if far else 2, -35) + Vector2(body_offset.x * 0.25, body_offset.y)

func shoulder_socket(far: bool) -> Vector2:
	return Vector2(-3 if far else 4, -51) + body_offset

func hand_targets() -> Array[Vector2]:
	var amplitude: float = 5 if gait == &"run" else (3 if gait == &"walk" else (1.5 if gait == &"slow_walk" else 0))
	var free_swing: float = sin(cycle * TAU) * amplitude
	var primary: Vector2 = item_position(equipment.item_ids()[0])
	var secondary: Vector2 = Vector2(-5 + free_swing, -30) + body_offset
	if equipment.displayed_loadout in [&"spear", &"crossbow"]:
		secondary = primary + Vector2(-12, 0)
	elif equipment.displayed_loadout == &"shield":
		secondary = item_position(&"shield")
		primary = Vector2(7 - free_swing, -30) + body_offset
	elif equipment.displayed_loadout == &"dao_shield":
		primary = item_position(&"dao")
		secondary = item_position(&"shield")
	if equipment.hands_free():
		primary = Vector2(8 - free_swing, -31) + body_offset
		secondary = Vector2(-7 + free_swing, -31) + body_offset
		if actor.traversal.mode == TraversalMotor.Mode.WALL:
			primary = Vector2(20, -52)
			secondary = Vector2(20, -43)
		elif actor.traversal.mode in [TraversalMotor.Mode.HANG, TraversalMotor.Mode.MANTLE]:
			var contact: Vector2 = actor.traversal.edge - actor.global_position
			primary = Vector2(contact.x * actor.facing, contact.y)
			secondary = primary + Vector2(-3, 0)
	return [primary, secondary]

func _joint(a: Vector2, b: Vector2, first: float, second: float, bend: float) -> Vector2:
	var direction: Vector2 = (b - a).normalized()
	var distance: float = clampf(a.distance_to(b), 0.01, first + second - 0.01)
	var along: float = (first * first - second * second + distance * distance) / (2 * distance)
	var height: float = sqrt(maxf(0, first * first - along * along))
	return a + direction * along + Vector2(-direction.y, direction.x) * height * bend

func _piece(id: StringName, rect: Rect2, tint: Color = Color.WHITE) -> void:
	draw_texture_rect(parts[id], rect, false, tint)

func _segment(id: StringName, a: Vector2, b: Vector2, width: float) -> void:
	draw_set_transform(a, (b - a).angle() - PI / 2)
	_piece(id, Rect2(-width / 2, -2, width, a.distance_to(b) + 4))
	draw_set_transform(Vector2.ZERO)

func _leg(far: bool, hip: Vector2, ankle: Vector2) -> void:
	var knee: Vector2 = _joint(hip, ankle, LEG_LENGTH, LEG_LENGTH, -1)
	_segment(&"thigh_far" if far else &"thigh_near", hip, knee, 8)
	_segment(&"shin_far" if far else &"shin_near", knee, ankle, 6)
	_piece(&"foot_far" if far else &"foot_near", Rect2(ankle + Vector2(-3, -2), Vector2(11, 7)))

func _paint_arm(far: bool, shoulder: Vector2, hand: Vector2) -> void:
	var elbow: Vector2 = _joint(shoulder, hand, ARM_LENGTH, ARM_LENGTH, 1)
	_segment(&"upper_far" if far else &"upper_near", shoulder, elbow, 6)
	_segment(&"fore_far" if far else &"fore_near", elbow, hand, 5)
	_piece(&"hand_far" if far else &"hand_near", Rect2(hand + Vector2(-2.5, -2), Vector2(5, 6)))

func _draw() -> void:
	if parts.is_empty():
		return
	var hands: Array[Vector2] = hand_targets()
	if equipment.storage_weight() >= 0.5:
		for item in equipment.item_ids():
			_draw_item(item, item_position(item), equipment.storage_weight())
	_leg(true, hip_socket(true), feet[0])
	_paint_arm(true, shoulder_socket(true), hands[1])
	_leg(false, hip_socket(false), feet[1])
	_piece(&"torso", Rect2(Vector2(-8, -53) + body_offset, Vector2(16, 21)))
	_piece(&"cloth", Rect2(Vector2(-6.5, -34) + body_offset, Vector2(13, 10)))
	_piece(&"waist", Rect2(Vector2(-8, -38) + body_offset, Vector2(16, 6)))
	_piece(&"sash_tail", Rect2(Vector2(4, -33) + body_offset, Vector2(3.5, 13)))
	_piece(&"head", Rect2(Vector2(-5, -65) + body_offset, Vector2(11, 13)))
	_paint_arm(false, shoulder_socket(false), hands[0])
	if equipment.storage_weight() < 0.5:
		for item in equipment.item_ids():
			_draw_item(item, item_position(item), equipment.storage_weight())
	if show_guides:
		draw_rect(Rect2(-16, -64, 32, 64), Color(0.3, 0.9, 0.9, 0.7), false, 0.6)
		for point in [Vector2.ZERO, hip_socket(true), hip_socket(false), shoulder_socket(false), feet[0], feet[1], hands[0], hands[1]]:
			draw_circle(point, 1.2, Color("f0c070"))
