extends Node2D
## Decorative goal marker, no trigger or collision.
func _draw() -> void:
	draw_line(Vector2.ZERO, Vector2(0, -88), Color("dccba3"), 4)
	draw_colored_polygon(PackedVector2Array([Vector2(0, -88), Vector2(36, -76), Vector2(0, -64)]), Color("b2e4d5"))
	draw_string(ThemeDB.fallback_font, Vector2(-22, -104), "GOAL", HORIZONTAL_ALIGNMENT_LEFT, -1, 18, Color("b2e4d5"))
