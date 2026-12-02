extends Control

const UI := preload("res://scripts/ui/dam_san_theme.gd")

func _ready() -> void:
	custom_minimum_size.y = 13
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	resized.connect(queue_redraw)

func _draw() -> void:
	draw_rect(Rect2(0, 1, size.x, 1), UI.TERRACOTTA)
	draw_rect(Rect2(0, 11, size.x, 1), UI.TERRACOTTA)
	for x in range(3, maxi(3, int(size.x) - 12), 16):
		draw_colored_polygon(PackedVector2Array([
			Vector2(x, 6), Vector2(x + 5, 3), Vector2(x + 10, 6), Vector2(x + 5, 9),
		]), UI.COPPER)
		draw_rect(Rect2(x + 12, 5, 2, 2), UI.JADE)
