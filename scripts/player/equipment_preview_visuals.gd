extends Node2D
## Code-native socket/hand diagnostic, not the approved hand-painted animation.
@onready var actor: SandboxPlayer = get_parent()
@onready var equipment: EquipmentTransition = actor.get_node("Equipment")
var clock: float = 0

func _process(delta: float) -> void:
	clock += delta
	scale.x = actor.facing
	queue_redraw()

func hand_socket(item: StringName) -> Vector2:
	var bob: float = sin(clock * 10) * minf(1.8, absf(actor.velocity.x) / 100)
	return Vector2(10, -35 + bob) if item == &"shield" else Vector2(20, -38 + bob)

func carry_socket(item: StringName) -> Vector2:
	return Vector2(-10, -37) if item != &"dao" else Vector2(-12, -20)

func item_position(item: StringName) -> Vector2:
	return hand_socket(item).lerp(carry_socket(item), equipment.storage_weight())

func _draw() -> void:
	var cloth := Color("30343f")
	var skin := Color("cfa06e")
	var walk: float = sin(clock * 11) * minf(9, absf(actor.velocity.x) / 25)
	if actor.health.current_health <= 0:
		walk = 0
	for side in [-1.0, 1.0]:
		var foot := Vector2(side * 7 + walk * side, -2)
		draw_line(Vector2(side * 5, -22), foot, cloth, 8)
		draw_line(foot + Vector2(-4, 0), foot + Vector2(5, 0), Color("9b7450"), 4)
	draw_rect(Rect2(-12, -48, 24, 29), cloth)
	draw_line(Vector2(-10, -47), Vector2(10, -23), Color("806348"), 3)
	draw_line(Vector2(-12, -23), Vector2(12, -23), Color("9c3c38"), 5)
	draw_circle(Vector2(0, -56), 8, skin)
	draw_line(Vector2(-7, -62), Vector2(7, -62), cloth, 5)
	var primary := Vector2(17, -38)
	var secondary := Vector2(8, -34)
	var weight: float = equipment.storage_weight()
	if equipment.state in [EquipmentTransition.State.STOWING, EquipmentTransition.State.DRAWING]:
		primary = item_position(equipment.item_ids()[0])
		secondary = primary + Vector2(-8, -3) if equipment.displayed_loadout in [&"spear", &"crossbow"] else Vector2(-7, -29)
		if equipment.displayed_loadout == &"dao_shield":
			secondary = item_position(&"shield")
	elif weight >= 1:
		primary = Vector2(18, -52) if actor.traversal.mode != TraversalMotor.Mode.FREE else Vector2(9, -29)
		secondary = Vector2(18, -43) if actor.traversal.mode != TraversalMotor.Mode.FREE else Vector2(-9, -29)
	elif equipment.displayed_loadout in [&"spear", &"crossbow"]:
		primary = item_position(equipment.item_ids()[0])
		secondary = primary + Vector2(-12, -3)
	elif equipment.displayed_loadout == &"shield":
		primary = Vector2(-5, -29)
		secondary = item_position(&"shield")
	elif equipment.displayed_loadout == &"dao_shield":
		primary = item_position(&"dao")
		secondary = item_position(&"shield")
	else:
		primary = item_position(&"dao")
	_arm(Vector2(7, -46), primary, skin)
	_arm(Vector2(-7, -45), secondary, skin)
	for item in equipment.item_ids():
		_draw_item(item, item_position(item), weight)

func _arm(shoulder: Vector2, hand: Vector2, skin: Color) -> void:
	var elbow: Vector2 = shoulder.lerp(hand, 0.55) + Vector2(-5, 4)
	draw_polyline(PackedVector2Array([shoulder, elbow, hand]), Color("30343f"), 6)
	draw_circle(hand, 3, skin)

func _draw_item(item: StringName, at: Vector2, stored: float) -> void:
	var wood := Color("a17a4c")
	var steel := Color("c0cbd0")
	# Single representation follows a continuous path; no duplicate held/back sprite.
	var angle: float = lerpf(0, -0.8, stored)
	draw_set_transform(at, angle)
	match item:
		&"dao":
			draw_line(Vector2(-5, 0), Vector2(1, 0), wood, 5)
			draw_colored_polygon(PackedVector2Array([Vector2(1, -2), Vector2(29, -5), Vector2(25, 2), Vector2(1, 3)]), steel)
		&"spear":
			draw_line(Vector2(-26, 0), Vector2(45, 0), wood, 3)
			draw_colored_polygon(PackedVector2Array([Vector2(45, -5), Vector2(59, 0), Vector2(45, 5)]), steel)
		&"crossbow":
			draw_line(Vector2(-17, 0), Vector2(24, 0), wood, 6)
			draw_polyline(PackedVector2Array([Vector2(14, -17), Vector2(22, 0), Vector2(14, 17)]), steel, 3)
			draw_line(Vector2(14, -17), Vector2(14, 17), Color("b5a98e"), 1)
		&"shield":
			draw_rect(Rect2(-10, -17, 20, 34), Color("67543f"))
			draw_rect(Rect2(-10, -17, 20, 34), wood, false, 2)
			draw_line(Vector2(-5, -13), Vector2(-5, 13), wood, 2)
	draw_circle(Vector2.ZERO, 2, Color("dba96a"))
	draw_set_transform(Vector2.ZERO)
