@tool
extends "res://scripts/levels/tutorial_terrain.gd"

## The origin is the left edge of the walkable surface.
@export var size := Vector2(200, 250):
	set(value):
		size = value.max(Vector2(8, 8))
		_request_geometry_refresh()
## Optional points between the two ends of the top edge, in increasing local X order.
@export var surface_points := PackedVector2Array():
	set(value):
		surface_points = value
		_request_geometry_refresh()
@export var surface_rock: Texture2D = preload("res://assets/levels/shared/basalt-columns.png"):
	set(value):
		surface_rock = value
		_request_geometry_refresh()
@export var surface_moss: Texture2D = preload("res://assets/levels/tutorial/moss-edge.png"):
	set(value):
		surface_moss = value
		_request_geometry_refresh()
@export var surface_ferns: Texture2D = preload("res://assets/levels/tutorial/foreground-ferns.png"):
	set(value):
		surface_ferns = value
		_request_geometry_refresh()

func level_rect(level: Node2D) -> Rect2:
	return Rect2(level.to_local(global_position), size)

func valid_surface_points() -> PackedVector2Array:
	var profile := PackedVector2Array()
	var last_x := 0.0
	for point in surface_points:
		if point.x > last_x and point.x < size.x:
			profile.append(Vector2(point.x, minf(point.y, size.y - 8.0)))
			last_x = point.x
	return profile

func _ready() -> void:
	if not Engine.is_editor_hint() and not has_node("Collision"):
		hide()
		return
	super._ready()
	set_notify_transform(true)
	refresh_geometry()

func _notification(what: int) -> void:
	if what == NOTIFICATION_TRANSFORM_CHANGED:
		_request_geometry_refresh()

func _request_geometry_refresh() -> void:
	if not is_node_ready() or not is_inside_tree():
		return
	var authoring := get_parent().get_parent()
	if Engine.is_editor_hint() and authoring.has_method("request_terrain_refresh"):
		authoring.request_terrain_refresh()
	else:
		refresh_geometry.call_deferred()

func refresh_geometry() -> void:
	if not is_inside_tree():
		return
	course_rect = Rect2(global_position, size)
	var authoring := get_parent().get_parent()
	creek_bridge = authoring.get_meta("creek_bridges", false)
	faceted_rock = creek_bridge
	top_profile = valid_surface_points()
	rock_material = surface_rock
	moss_edge = surface_moss
	cliff_foliage = surface_ferns
	left_exposed = true
	right_exposed = true
	support_depth = 0.0
	mantle_edge = false
	for group in [&"Banks", &"Lessons"]:
		var container := authoring.get_node_or_null(NodePath(group))
		if container == null:
			continue
		for other in container.get_children():
			if other == self or not other.has_method("level_rect"):
				continue
			if other.size.y >= 100.0:
				left_exposed = left_exposed and not is_equal_approx(other.global_position.x + other.size.x, global_position.x)
				right_exposed = right_exposed and not is_equal_approx(other.global_position.x, global_position.x + size.x)
			if size.y <= 32.0 and group == &"Lessons" and other.size.y >= 70.0:
				_measure_deck_support(other)
	var vines := authoring.get_node_or_null("Vines")
	if vines != null:
		for vine in vines.get_children():
			if not vine.exit_bank.is_empty() and vine.get_node_or_null(vine.exit_bank) == self:
				mantle_edge = true
				break
	var collision := get_node_or_null("Collision") as CollisionPolygon2D
	if collision != null:
		collision.set_deferred("polygon", _collision_outline())
	queue_redraw()

func _measure_deck_support(bank: Node2D) -> void:
	var depth: float = bank.global_position.y - global_position.y
	if depth <= 0.0 or bank.global_position.x > global_position.x:
		return
	if bank.global_position.x + bank.size.x < global_position.x + size.x:
		return
	if is_zero_approx(support_depth) or depth < support_depth:
		support_depth = depth

func _collision_outline() -> PackedVector2Array:
	if size.y > 32.0 and (not top_profile.is_empty() or (size.x >= 120.0 and size.y >= 155.0)):
		return bank_polygon(size)
	return PackedVector2Array([Vector2.ZERO, Vector2(size.x, 0), size, Vector2(0, size.y)])

func _draw() -> void:
	if not Engine.is_editor_hint() and not has_node("Collision"):
		return
	super._draw()
	if Engine.is_editor_hint():
		var edge := TraversalLayout.bank_top(top_profile, size.x)
		draw_polyline(edge, Color("e8c487"), 2.0)
		draw_circle(Vector2.ZERO, 5.0, Color("e8c487"))
