@tool
extends Node2D

const BANK := preload("res://scripts/levels/editable_terrain_piece.gd")
const VINE := preload("res://scripts/levels/editable_swing_point.gd")

@export var layout_settings: TraversalLayout
@export var scenery_path: NodePath
@export var flora_path: NodePath
@export var show_camera_guides := true:
	set(value):
		show_camera_guides = value
		queue_redraw()
@export_tool_button("Cập nhật xem trước") var refresh_preview := _refresh_preview
var terrain_refresh_pending := false

func _ready() -> void:
	if name == &"LabLayout" and get_parent().has_node("EditTerrain"):
		hide()
		process_mode = Node.PROCESS_MODE_DISABLED
		return
	if not Engine.is_editor_hint():
		return
	if layout_settings != null:
		_refresh_preview.call_deferred()

func _refresh_preview() -> void:
	if not Engine.is_editor_hint() or not is_inside_tree() or layout_settings == null:
		return
	var level := get_parent() as Node2D
	if level == null:
		level = self
	var layout := compose(level, layout_settings)
	var bounds := get_node_or_null("SceneBounds") as ReferenceRect
	if bounds != null:
		bounds.position = Vector2(layout.left_limit, 0)
		bounds.size = Vector2(layout.right_limit - layout.left_limit, layout.bottom_limit)
	queue_redraw()
	var banks := collect_banks(&"Lessons", level, layout)
	banks.append_array(layout.platforms)
	_refresh_terrain_geometry()
	var trim := level.get_node_or_null("LandscapeTrim")
	if trim != null:
		trim.set_banks(banks, layout)
	var scenery := get_node_or_null(scenery_path) if not scenery_path.is_empty() else null
	if scenery != null:
		scenery.banks = banks
		scenery.rings = layout.swing_points
		if scenery.has_method("build_trees"):
			scenery.build_trees(layout)
		scenery.queue_redraw()
	var flora := get_node_or_null(flora_path) if not flora_path.is_empty() else null
	if flora != null:
		flora.banks = banks
		flora.layout = layout
		if scenery != null:
			flora.tree_feet = scenery.tree_footprints()
		flora.queue_redraw()

func request_terrain_refresh() -> void:
	if not terrain_refresh_pending:
		terrain_refresh_pending = true
		_refresh_terrain_geometry.call_deferred()

func _refresh_terrain_geometry() -> void:
	terrain_refresh_pending = false
	for group in [&"Banks", &"Lessons"]:
		for bank in bank_nodes(group):
			bank.refresh_geometry()

func _draw() -> void:
	if not Engine.is_editor_hint() or not show_camera_guides or layout_settings == null:
		return
	var bounds := get_node_or_null("SceneBounds") as ReferenceRect
	if bounds == null:
		return
	var guide := Color("90c9d9a8")
	var fall_y := layout_settings.fall_stop_y
	draw_dashed_line(Vector2(bounds.position.x, fall_y), Vector2(bounds.position.x + bounds.size.x, fall_y), guide, 1.5, 30.0)
	draw_string(ThemeDB.fallback_font, Vector2(bounds.position.x + 20, fall_y + 28), "Giới hạn camera khi rơi", HORIZONTAL_ALIGNMENT_LEFT, -1, 20, guide)

func bank_nodes(group: StringName) -> Array[Node2D]:
	var result: Array[Node2D] = []
	var container := get_node_or_null(NodePath(group))
	if container != null:
		for child in container.get_children():
			if child is BANK:
				result.append(child)
	return result

func collect_banks(group: StringName, level: Node2D, layout: TraversalLayout) -> Array[Rect2]:
	var rectangles: Array[Rect2] = []
	for bank in bank_nodes(group):
		var rect: Rect2 = bank.level_rect(level)
		rectangles.append(rect)
		var profile: PackedVector2Array = bank.valid_surface_points()
		if not profile.is_empty():
			layout.bank_profiles[int(rect.position.x)] = profile
	return rectangles

func compose(level: Node2D, source: TraversalLayout) -> TraversalLayout:
	var layout := source.duplicate(true) as TraversalLayout
	layout.bank_profiles.clear()
	layout.platforms = collect_banks(&"Banks", level, layout)
	layout.swing_points.clear()
	layout.swing_exit_platforms.clear()
	var banks := bank_nodes(&"Banks")
	for grip in $Vines.get_children():
		if grip is VINE:
			var index := layout.swing_points.size()
			layout.swing_points.append(level.to_local(grip.global_position))
			if not grip.exit_bank.is_empty():
				var bank_index := banks.find(grip.get_node_or_null(grip.exit_bank))
				if bank_index >= 0:
					layout.swing_exit_platforms[index] = bank_index
	var checkpoints := get_node_or_null("Checkpoints")
	if checkpoints != null:
		for marker in checkpoints.get_children():
			if marker is Marker2D:
				layout.checkpoints[StringName(marker.name)] = level.to_local(marker.global_position)
	if layout.checkpoints.has(&"entry"):
		layout.entry_position = layout.checkpoints[&"entry"]
	return layout

func point(path: NodePath, level: Node2D) -> Vector2:
	return level.to_local(get_node(path).global_position)
