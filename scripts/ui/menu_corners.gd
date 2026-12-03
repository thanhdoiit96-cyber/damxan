extends Control

const UI := preload("res://scripts/ui/dam_san_theme.gd")

@export var inset := 10.0
@export var length := 24.0
@export var tint := UI.COPPER

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	resized.connect(queue_redraw)

func _draw() -> void:
	for corner in [Vector2.ZERO, Vector2.RIGHT, Vector2.DOWN, Vector2.ONE]:
		var direction: Vector2 = Vector2.ONE - 2.0 * corner
		var point: Vector2 = corner * size + direction * inset
		draw_line(point, point + Vector2(direction.x * length, 0), tint, 2)
		draw_line(point, point + Vector2(0, direction.y * length), tint, 2)
		var gem: Vector2 = point + direction * 6
		draw_colored_polygon(PackedVector2Array([gem + Vector2.UP * 3, gem + Vector2.RIGHT * 3, gem + Vector2.DOWN * 3, gem + Vector2.LEFT * 3]), tint)
