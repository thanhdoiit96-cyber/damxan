@tool
extends Node2D

@export var foliage: Texture2D = preload("res://assets/levels/tutorial/foreground-ferns.png"):
	set(value):
		foliage = value
		queue_redraw()

func _draw() -> void:
	var fork := Vector2(-2, -26)
	draw_line(Vector2(0, 2), fork + Vector2(3, -22), Color("574c38"), 4)
	draw_line(fork, fork + Vector2(-14, -11), Color("756548"), 3)
	draw_line(fork, fork + Vector2(13, -14), Color("756548"), 3)
	if foliage != null:
		draw_texture_rect(foliage, Rect2(-29, -56, 25, 22), false, Color("a9b697"))
		draw_texture_rect(foliage, Rect2(-2, -60, 28, 23), false, Color("a9b697"))
		draw_texture_rect(foliage, Rect2(-15, -65, 30, 25), false, Color("a9b697"))
	if Engine.is_editor_hint():
		draw_circle(Vector2.ZERO, 3.0, Color("a4c18a"))
