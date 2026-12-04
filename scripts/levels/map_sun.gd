@tool
extends Marker2D

@export_range(8.0, 160.0, 1.0) var radius := 45.0:
	set(value):
		radius = value
		queue_redraw()
@export var tint := Color("edcba4"):
	set(value):
		tint = value
		queue_redraw()

func _draw() -> void:
	draw_circle(Vector2.ZERO, radius, tint.darkened(0.08))
	draw_circle(Vector2.ZERO, radius * 0.867, tint)
