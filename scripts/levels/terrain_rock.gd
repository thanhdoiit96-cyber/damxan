@tool
extends StaticBody2D

const GROWTH := preload("res://scripts/levels/rock_growth.gd")

enum Shape { SLAB, BOULDER, SPLIT_BOULDER }

@export var outline_shape := Shape.SLAB:
	set(value):
		outline_shape = value
		_refresh()
@export var dimensions := Vector2(172, 64):
	set(value):
		dimensions = value.max(Vector2(32, 24))
		_refresh()
@export var solid := true:
	set(value):
		solid = value
		_refresh()
@export var rock_texture: Texture2D = preload("res://assets/levels/shared/basalt-columns.png"):
	set(value):
		rock_texture = value
		queue_redraw()
@export var moss_texture: Texture2D:
	set(value):
		moss_texture = value
		queue_redraw()
@export var stone_tint := Color("a4a294"):
	set(value):
		stone_tint = value
		queue_redraw()
@export var moss_tint := Color("62734d"):
	set(value):
		moss_tint = value
		queue_redraw()
@export var detail_seed := 11:
	set(value):
		detail_seed = value
		queue_redraw()

func _ready() -> void:
	_refresh()

func _refresh() -> void:
	queue_redraw()
	var collision := get_node_or_null("Collision") as CollisionPolygon2D
	if collision != null:
		collision.set_deferred("polygon", _outline())
		collision.set_deferred("disabled", not solid)

func _outline() -> PackedVector2Array:
	var normalized := PackedVector2Array([
		Vector2(-0.50, 0.24), Vector2(-0.44, 0.06), Vector2(-0.31, 0.0),
		Vector2(0.21, 0.0), Vector2(0.39, 0.075), Vector2(0.50, 0.27),
		Vector2(0.43, 0.74), Vector2(0.23, 1.0), Vector2(-0.22, 0.94), Vector2(-0.46, 0.74),
	])
	if outline_shape == Shape.BOULDER:
		normalized = PackedVector2Array([
			Vector2(-0.50, 0.89), Vector2(-0.43, 0.49), Vector2(-0.26, 0.16),
			Vector2(-0.05, 0.0), Vector2(0.22, 0.10), Vector2(0.40, 0.38),
			Vector2(0.50, 0.81), Vector2(0.38, 1.0), Vector2(-0.26, 0.98),
		])
	elif outline_shape == Shape.SPLIT_BOULDER:
		normalized = PackedVector2Array([
			Vector2(-0.50, 0.87), Vector2(-0.42, 0.36), Vector2(-0.18, 0.06),
			Vector2(0.03, 0.0), Vector2(0.15, 0.16), Vector2(0.36, 0.28),
			Vector2(0.50, 0.69), Vector2(0.33, 1.0), Vector2(-0.32, 0.91),
		])
	for i in normalized.size():
		normalized[i] *= dimensions
	return normalized

func _draw() -> void:
	var edge := _outline()
	var uvs := PackedVector2Array()
	for point in edge:
		uvs.append(Vector2(0.48, 0.1) + point / dimensions * Vector2(0.74, 0.78))
	draw_colored_polygon(edge, Color("373733"))
	if rock_texture != null:
		draw_polygon(edge, PackedColorArray([stone_tint]), uvs, rock_texture)
	var wedge := Vector2(0.12, 0.58) * dimensions
	var dark_face := PackedVector2Array([edge[4], edge[5], edge[6], edge[7], wedge])
	draw_colored_polygon(dark_face, Color("20292c70"))
	draw_polyline(PackedVector2Array([edge[3], wedge, edge[7]]), Color("2b2b2a9c"), 2)
	draw_polyline(PackedVector2Array([edge[2], edge[3], edge[4]]), Color("b5a586"), 2.0)
	_draw_moss(edge)

func _draw_moss(edge: PackedVector2Array) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = detail_seed
	for i in range(1, 5):
		var span := edge[i + 1] - edge[i]
		var length := span.length()
		if length < 16.0 or (i == 4 and outline_shape != Shape.SPLIT_BOULDER):
			continue
		var patches := 2 if length >= 67.0 else 1
		for patch in patches:
			var center := edge[i].lerp(edge[i + 1], (float(patch) + rng.randf_range(0.40, 0.62)) / patches)
			var width := length / patches * rng.randf_range(0.48, 0.74)
			var depth := clampf(dimensions.y * 0.105, 6.0, 14.0)
			GROWTH.moss(self, center, span, width, depth, moss_tint, rng, moss_texture)
			if outline_shape != Shape.SLAB and i in [2, 3] and patch == 0:
				GROWTH.grass(self, center, rng.randf_range(8.0, 14.0), rng)
