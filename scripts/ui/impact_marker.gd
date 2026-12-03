extends Control

var remaining: float = 0.0
var duration: float = 0.2
var radius: float = 22.0
var reduced: bool = false
var world_position := Vector2.ZERO
var direction := 1.0
var kind := "HIT"

func _process(delta: float) -> void:
	position = get_viewport().get_canvas_transform() * world_position
	if get_tree().paused:
		return
	remaining = maxf(0.0, remaining - delta)
	if remaining <= 0.0:
		queue_free()
	else:
		queue_redraw()

func _draw() -> void:
	var alpha := clampf(remaining / maxf(duration, 0.01), 0.0, 1.0)
	var t := 1.0 - alpha
	var tint := Color("ffd18a")
	match kind:
		"HURT": tint = Color("f38b72")
		"PARRY": tint = Color("b1e7dc")
		"BLOCK": tint = Color("bdc7d6")
	if reduced:
		tint = Color(tint.darkened(0.15), alpha * 0.65)
		_draw_diamond(radius * 0.40, tint)
		return
	if kind == "BLOCK" or kind == "PARRY":
		_draw_diamond(radius * (0.42 + t * 0.24), Color(tint, alpha))
		if kind == "PARRY":
			draw_arc(Vector2.ZERO, radius * (0.65 + t * 0.5), -0.95, 0.95, 11, Color(tint, alpha * 0.8), 2.0)
		return
	var core := radius * (0.58 + t * 0.33)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2(direction, 1.0))
	draw_colored_polygon(PackedVector2Array([
		Vector2(-core * 0.52, 0), Vector2(0, -core * 0.42), Vector2(core, -1),
		Vector2(0, core * 0.42),
	]), Color(tint, alpha * 0.82))
	for angle: float in [-0.72, -0.31, 0.34, 0.82]:
		var ray := Vector2.RIGHT.rotated(angle)
		draw_line(ray * core * (0.46 + t * 0.6), ray * core * (0.83 + t), Color(tint, alpha), 2.0)
	draw_set_transform(Vector2.ZERO)

func _draw_diamond(size: float, tint: Color) -> void:
	var points := PackedVector2Array([Vector2(0, -size), Vector2(size, 0), Vector2(0, size), Vector2(-size, 0), Vector2(0, -size)])
	draw_polyline(points, tint, 2.0)
