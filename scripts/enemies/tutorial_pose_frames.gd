extends RefCounted

const SHEET := preload("res://assets/sprites/tutorial-opponents.png")
const ATTACK_SHEET := preload("res://assets/sprites/tutorial-opponent-attacks.png")
const REACTION_SHEET := preload("res://assets/sprites/tutorial-opponent-reactions.png")
const CELL := Vector2(420, 288)
const IDLE_PERIODS := [2.4, 1.8, 1.5, 2.6]
const WALK_PERIODS := [0.0, 0.9, 0.72, 1.14]
const IDLE_HEIGHTS := [232.0, 250.0, 151.0, 247.0]
const WALK_HEIGHTS := [0.0, 278.0, 244.0, 254.0]

static func frame_index(subject: int, walking: bool, elapsed: float) -> int:
	var period: float = WALK_PERIODS[subject] if walking else IDLE_PERIODS[subject]
	var phase := fposmod(elapsed / period, 1.0)
	if walking:
		return 3 + int(phase * 4.0)
	return 0 if phase < 0.45 else (1 if phase < 0.72 else 2)

static func region(subject: int, frame: int) -> Rect2:
	return Rect2(Vector2(frame, subject) * CELL, CELL)

static func draw_size(subject: int, frame: int, body_height: float) -> Vector2:
	var art_height: float = WALK_HEIGHTS[subject] if frame >= 3 else IDLE_HEIGHTS[subject]
	return CELL * (body_height / art_height)

static func draw_pose(canvas: CanvasItem, subject: int, frame: int, body_height: float, tint: Color = Color.WHITE) -> void:
	var size := draw_size(subject, frame, body_height)
	canvas.draw_texture_rect_region(SHEET, Rect2(Vector2(-size.x * 0.5, -size.y), size), region(subject, frame), tint, false, true)

static func draw_attack(canvas: CanvasItem, row: int, frame: int, body_height: float) -> void:
	# Calibrate against the head and trunk, excluding the raised stick or bow.
	var base_height: float = [211.0, 226.0, 127.0, 217.0][row]
	var size := CELL * (body_height / base_height)
	var anchor_x := -size.x * 0.5
	if row == 0 and frame == 1:
		anchor_x += 12.0
	canvas.draw_texture_rect_region(ATTACK_SHEET, Rect2(Vector2(anchor_x, -size.y), size), region(row, frame), Color.WHITE, false, true)

static func draw_reaction(canvas: CanvasItem, row: int, frame: int, body_height: float) -> void:
	# Keep art at the scale of the standing body as the knees buckle.
	var source_height: float = [208.0, 223.0, 138.0, 221.0][row]
	var size := CELL * (body_height / source_height)
	canvas.draw_texture_rect_region(REACTION_SHEET, Rect2(Vector2(-size.x * 0.5, -size.y), size), region(row, frame), Color.WHITE, false, true)
