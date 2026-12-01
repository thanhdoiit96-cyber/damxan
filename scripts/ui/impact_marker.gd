extends Control

var remaining: float = 0.0
var duration: float = 0.2
var radius: float = 22.0
var reduced: bool = false

func _process(delta: float) -> void:
	if get_tree().paused:
		return
	remaining = maxf(0.0, remaining - delta)
	if remaining <= 0.0:
		queue_free()
	else:
		queue_redraw()

func _draw() -> void:
	var alpha: float = remaining / maxf(duration, 0.01)
	var tint := Color(0.65, 0.75, 0.8, alpha * 0.4) if reduced else Color(1.0, 0.75, 0.3, alpha * 0.8)
	var size: float = radius * (1.0 if reduced else 1.0 + (1.0 - alpha) * 0.4)
	draw_line(Vector2(-size, 0), Vector2(size, 0), tint, 2.0)
	draw_line(Vector2(0, -size), Vector2(0, size), tint, 2.0)
