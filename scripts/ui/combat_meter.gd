extends Control

const UI := preload("res://scripts/ui/dam_san_theme.gd")

var tint := UI.TERRACOTTA
var gemstone := false
var level := 1.0
var trail := 1.0
var trail_delay := 0.0

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	resized.connect(queue_redraw)

func show_level(ratio: float, delta: float, animated: bool) -> void:
	ratio = clampf(ratio, 0.0, 1.0)
	var previous_trail := trail
	if not gemstone or not animated or ratio > level:
		trail = ratio
		trail_delay = 0.0
	elif ratio < level:
		trail = maxf(trail, level)
		trail_delay = 0.16
	elif trail_delay > 0.0:
		trail_delay -= delta
	else:
		trail = move_toward(trail, ratio, delta * 1.55)
	if ratio != level or trail != previous_trail:
		queue_redraw()
	level = ratio

func _draw() -> void:
	var inset := 19.0 if gemstone else 5.0
	var track := Rect2(Vector2(inset, 3), Vector2(size.x - inset - 3, size.y - 6))
	if track.size.x < 2.0 or track.size.y < 2.0:
		return
	_bevel(track.grow(3), Color("130f19"))
	_bevel(track.grow(2), Color("a77b5b") if gemstone else Color("71575a"))
	_bevel(track, Color("26222e"))
	_fill(track, trail, Color("d4a079"))
	_fill(track, level, tint)
	for i in range(1, 4):
		var x := roundf(track.position.x + track.size.x * i * 0.25)
		draw_rect(Rect2(x, track.position.y + 1, 1, track.size.y - 2), Color("21192375"))
	if gemstone:
		var center := Vector2(13, size.y * 0.5)
		_diamond(center, 9.0, Color("161320"))
		_diamond(center, 8.0, Color("c4936e"))
		_diamond(center, 6.0, tint.lightened(0.24) if level > 0 else Color("523c47"))
		draw_line(center + Vector2(-4, 0), center + Vector2(0, -4), Color("ffe2a5"), 2.0)
	elif level >= 1.0:
		_diamond(Vector2(track.end.x - 7, size.y * 0.5), 3, tint.lightened(0.55))

func _fill(track: Rect2, ratio: float, color: Color) -> void:
	var width := roundf(track.size.x * ratio)
	if width <= 0.0:
		return
	var fill := Rect2(track.position, Vector2(width, track.size.y))
	_bevel(fill, color)
	draw_rect(Rect2(fill.position, Vector2(width, 2)), color.lightened(0.36))
	draw_rect(Rect2(fill.position.x, fill.end.y - 2, width, 2), color.darkened(0.34))

func _bevel(rect: Rect2, color: Color) -> void:
	var corner := minf(3.0, minf(rect.size.x, rect.size.y) * 0.25)
	var points := PackedVector2Array([
		Vector2(rect.position.x + corner, rect.position.y),
		Vector2(rect.end.x - corner, rect.position.y),
		Vector2(rect.end.x, rect.position.y + corner),
		Vector2(rect.end.x, rect.end.y - corner),
		Vector2(rect.end.x - corner, rect.end.y),
		Vector2(rect.position.x + corner, rect.end.y),
		Vector2(rect.position.x, rect.end.y - corner),
		Vector2(rect.position.x, rect.position.y + corner),
	])
	draw_colored_polygon(points, color)

func _diamond(center: Vector2, radius: float, color: Color) -> void:
	draw_colored_polygon(PackedVector2Array([
		center + Vector2.UP * radius, center + Vector2.RIGHT * radius,
		center + Vector2.DOWN * radius, center + Vector2.LEFT * radius,
	]), color)
