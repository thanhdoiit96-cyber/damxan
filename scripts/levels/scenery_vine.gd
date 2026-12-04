@tool
extends Node2D

@export_node_path("Sprite2D") var tree_path: NodePath
@export_node_path("Marker2D") var grip_path: NodePath
@export var branch_uv := Vector2(0.70, 0.544)
@export var visual_tip_offset := Vector2.ZERO
var branch := Vector2.ZERO
var grip := Vector2.ZERO
var direction := 1.0
var can_draw := false

func _ready() -> void:
	_update_positions()

func _process(_delta: float) -> void:
	_update_positions()

func _update_positions() -> void:
	var tree := get_node_or_null(tree_path) as Sprite2D
	var marker := get_node_or_null(grip_path) as Marker2D
	var valid := tree != null and tree.texture != null and marker != null
	if not valid:
		if can_draw:
			can_draw = false
			queue_redraw()
		return
	var next_direction := -1.0 if tree.flip_h else 1.0
	var uv := Vector2(1.0 - branch_uv.x if tree.flip_h else branch_uv.x, branch_uv.y)
	var rect := tree.get_rect()
	var next_branch := to_local(tree.to_global(rect.position + rect.size * uv)).round()
	var next_grip := to_local(marker.global_position) + visual_tip_offset
	if not can_draw or next_branch != branch or next_grip != grip or next_direction != direction:
		branch = next_branch
		grip = next_grip
		direction = next_direction
		can_draw = true
		queue_redraw()

func _draw() -> void:
	if can_draw:
		draw_vine(self, branch, grip, direction)

static func draw_vine(canvas: CanvasItem, branch: Vector2, grip: Vector2, direction: float) -> void:
	var bark := Color("353a29")
	var rind := Color("65704b")
	var light := Color("939b68")
	var along := Vector2(direction, -0.12)
	# The visible turns cross the bark diagonally and tighten toward the hanging stem.
	canvas.draw_polyline(PackedVector2Array([branch - along * 43 + Vector2(0, 1), branch - along * 27 + Vector2(0, -5), branch - along * 7 + Vector2(0, -4)]), bark, 6, true)
	for i in range(3):
		var wrap := branch - along * (25.0 - i * 10.0)
		var turn := PackedVector2Array([wrap + Vector2(-4 * direction, -7), wrap + Vector2(-5 * direction, -1), wrap + Vector2(0, 5), wrap + Vector2(6 * direction, 7)])
		canvas.draw_polyline(turn, bark, 7, true)
		canvas.draw_polyline(turn, rind, 4, true)
		canvas.draw_line(turn[0], turn[1], light, 1.5, true)
	var start := branch + Vector2(-2.0 * direction, 5)
	var stem := PackedVector2Array()
	for i in range(13):
		stem.append(start.bezier_interpolate(start + Vector2(11 * direction, 9), grip + Vector2(-8 * direction, -19), grip, i / 12.0))
	for i in range(1, 7):
		stem.append(grip.bezier_interpolate(grip + Vector2(5 * direction, 8), grip + Vector2(3 * direction, 17), grip + Vector2(-4 * direction, 23), i / 6.0))
	canvas.draw_polyline(stem, bark, 7, true)
	canvas.draw_polyline(stem, rind, 4, true)
	canvas.draw_polyline(stem.slice(1, 12), light, 1.25, true)
	for index in [6, 13, 16]:
		var at := stem[index]
		var side := direction if index != 13 else -direction
		var tip := at + Vector2(side * 12, -7)
		canvas.draw_colored_polygon(PackedVector2Array([at, at + Vector2(side * 4, -8), tip, at + Vector2(side * 9, -2)]), Color("526c46"))
		canvas.draw_line(at, tip, light, 1)
