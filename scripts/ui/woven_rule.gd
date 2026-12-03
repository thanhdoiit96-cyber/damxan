extends Control

const UI := preload("res://scripts/ui/dam_san_theme.gd")

func _ready() -> void:
	custom_minimum_size.y = 15
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	resized.connect(queue_redraw)

func _draw() -> void:
	draw_rect(Rect2(0, 1, size.x, 1), UI.TERRACOTTA)
	draw_rect(Rect2(0, 13, size.x, 1), UI.TERRACOTTA)
	var repeats := int(size.x / 26.0)
	var start := (size.x - repeats * 26.0) * 0.5
	for i in repeats:
		var x := start + i * 26.0
		draw_colored_polygon(PackedVector2Array([
			Vector2(x + 2, 7), Vector2(x + 9, 3), Vector2(x + 16, 7), Vector2(x + 9, 11),
		]), UI.COPPER)
		draw_rect(Rect2(x + 7, 6, 4, 2), UI.PANEL)
		draw_rect(Rect2(x + 20, 6, 3, 2), UI.JADE)
