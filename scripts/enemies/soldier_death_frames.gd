extends RefCounted

const SHEET := preload("res://assets/sprites/campaign-soldier-deaths.png")
const REGIONS := [
	[Rect2(65, 104, 338, 332), Rect2(524, 168, 376, 269), Rect2(1013, 330, 470, 108)],
	[Rect2(87, 555, 333, 372), Rect2(504, 635, 383, 295), Rect2(1008, 819, 468, 114)],
]
const PIVOT_X := [[179.0, 205.0, 268.0], [176.0, 205.0, 265.0]]
const TORSO := [[Vector2(126, 102), Vector2(120, 121), Vector2(151, 51)],
	[Vector2(133, 113), Vector2(117, 132), Vector2(144, 54)]]

static func frame_index(elapsed: float) -> int:
	if elapsed < 0.11:
		return 0
	return 1 if elapsed < 0.29 else 2

static func draw_pose(canvas: CanvasItem, row: int, frame: int, standing_height: float) -> void:
	var region: Rect2 = REGIONS[row][frame]
	var ratio := _scale_for(row, standing_height)
	var top_left := Vector2(-PIVOT_X[row][frame], -region.size.y) * ratio
	canvas.draw_texture_rect_region(SHEET, Rect2(top_left, region.size * ratio), region)

static func torso_position(row: int, frame: int, standing_height: float) -> Vector2:
	var region: Rect2 = REGIONS[row][frame]
	var offset: Vector2 = TORSO[row][frame]
	return (Vector2(-PIVOT_X[row][frame], -region.size.y) + offset) * _scale_for(row, standing_height)

static func _scale_for(row: int, standing_height: float) -> float:
	return standing_height / (325.0 if row == 0 else 338.0)
