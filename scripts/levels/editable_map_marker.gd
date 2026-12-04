@tool
extends Marker2D

const POSES := preload("res://scripts/enemies/tutorial_pose_frames.gd")
const HERO_ATLAS := preload("res://assets/sprites/player/dam-san-idle-v04.png")
const GATE := preload("res://scripts/levels/lesson_gate.gd")

enum Preview { POINT, HERO, DUMMY, GUARD, ARCHER, BOAR, BOSS, GATE, CHECKPOINT }
@export var preview := Preview.POINT:
	set(value):
		preview = value
		queue_redraw()
@export var marker_color := Color("e5bc83"):
	set(value):
		marker_color = value
		queue_redraw()
@export var area_size := Vector2.ZERO:
	set(value):
		area_size = value
		queue_redraw()

func _ready() -> void:
	if Engine.is_editor_hint():
		texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST

func _draw() -> void:
	if not Engine.is_editor_hint():
		return
	_draw_preview()
	if area_size != Vector2.ZERO:
		draw_rect(Rect2(Vector2.ZERO, area_size), Color(marker_color, 0.22))
		draw_rect(Rect2(Vector2.ZERO, area_size), marker_color, false, 2.0)
	draw_line(Vector2(0, -36), Vector2.ZERO, marker_color, 2.0)
	draw_circle(Vector2.ZERO, 5.0, marker_color)
	var label_position := Vector2(8, -23)
	if preview in [Preview.HERO, Preview.DUMMY, Preview.GUARD, Preview.ARCHER, Preview.BOAR, Preview.BOSS]:
		label_position = Vector2(11, -134 if preview == Preview.BOSS else -99)
	draw_string(ThemeDB.fallback_font, label_position, String(name), HORIZONTAL_ALIGNMENT_LEFT, -1, 16, marker_color)

func _draw_preview() -> void:
	if preview == Preview.HERO:
		draw_texture_rect_region(HERO_ATLAS, Rect2(-32, -80, 64, 80), Rect2(0, 0, 64, 80))
	elif preview in [Preview.DUMMY, Preview.GUARD, Preview.ARCHER, Preview.BOAR, Preview.BOSS]:
		var subjects := [0, 1, 1, 2, 3]
		var heights := [88.0, 64.0, 64.0, 48.0, 112.0]
		var index: int = preview - Preview.DUMMY
		draw_set_transform(Vector2.ZERO, 0, Vector2(-1, 1) if preview != Preview.DUMMY else Vector2.ONE)
		if preview == Preview.ARCHER:
			POSES.draw_attack(self, 1, 2, heights[index])
		else:
			POSES.draw_pose(self, subjects[index], 0, heights[index])
		draw_set_transform(Vector2.ZERO)
	elif preview == Preview.GATE:
		draw_rect(Rect2(0, -500, 16, 500), Color("e5bc8333"))
		GATE.draw_closed(self, Vector2.ZERO)
	elif preview == Preview.CHECKPOINT:
		var icon := PackedVector2Array([Vector2(0, -52), Vector2(9, -43), Vector2(0, -34), Vector2(-9, -43)])
		draw_colored_polygon(icon, Color("9dcabc"))
