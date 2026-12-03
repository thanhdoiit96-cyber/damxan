extends Node2D

const BAMBOO_ART := preload("res://scripts/levels/bamboo_art.gd")

var course_rect: Rect2
var rock_material: Texture2D
var moss_edge: Texture2D
var cliff_foliage: Texture2D
var support_depth := 0.0
var left_exposed := false
var right_exposed := false
var mantle_edge := false

func _draw() -> void:
	var size := course_rect.size
	var x := course_rect.position.x
	if size.y <= 32.0:
		BAMBOO_ART.deck(self, size, support_depth)
	else:
		var rocky := smoothstep(1100.0, 5500.0, x)
		var body := Color("724838").lerp(Color("404545"), rocky)
		var shadow := Color("342830").lerp(Color("292f35"), rocky)
		var cap := Color("b39964").lerp(Color("849364"), rocky)
		if rock_material != null and size.y >= 160.0:
			size.y = maxf(size.y, 1540.0 - course_rect.position.y)
		_draw_bank(size, body, shadow, cap)
		if mantle_edge:
			_draw_mantle_edge()

func _draw_mantle_edge() -> void:
	var shelf := PackedVector2Array([Vector2(0, 1), Vector2(18, -4), Vector2(42, 0), Vector2(37, 11), Vector2(15, 15), Vector2(0, 11)])
	draw_colored_polygon(shelf, Color("5e5a49"))
	draw_polyline(PackedVector2Array([Vector2(0, 2), Vector2(18, -3), Vector2(42, 1)]), Color("bbb38a"), 3)
	draw_polyline(PackedVector2Array([Vector2(0, 7), Vector2(16, 9), Vector2(33, 7)]), Color("3d4339"), 2)
	for x in [5, 25, 34]:
		draw_rect(Rect2(x, 2, 6, 3), Color("839265"))

func _draw_bank(size: Vector2, body: Color, shadow: Color, cap: Color) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = int(course_rect.position.x * 53 + course_rect.position.y)
	draw_rect(Rect2(Vector2.ZERO, size), shadow)
	draw_rect(Rect2(0, 0, size.x, minf(50, size.y)), body)
	if rock_material != null:
		_draw_rock(size, body)
		_draw_vertical_fractures(size, rng)
		if left_exposed:
			_draw_cliff_edge(0.0, -1.0, size.y, rng)
		if right_exposed:
			_draw_cliff_edge(size.x, 1.0, size.y, rng)
		_draw_cliff_plants(size, rng)
	for band in range(18, int(size.y) - 8, 36):
		var rise := rng.randi_range(0, 3) * 4
		draw_colored_polygon(PackedVector2Array([
			Vector2(0, band), Vector2(size.x * 0.32, band + rise), Vector2(size.x * 0.72, band - 8),
			Vector2(size.x, band - 4), Vector2(size.x, band + 8), Vector2(size.x * 0.72, band + 4),
			Vector2(size.x * 0.32, band + rise + 12), Vector2(0, band + 12),
		]), Color(body.darkened(minf(0.58, band / 600.0)), 0.16 if rock_material != null else 1.0))
		if rock_material == null:
			for i in range(8, int(size.x) - 20, 28):
				var dot_x := i + rng.randi_range(0, 4) * 4
				var dot_y := band + rng.randi_range(1, 5) * 4
				if dot_y <= size.y - 4:
					draw_rect(Rect2(dot_x, dot_y, rng.randi_range(1, 4) * 4, 4), body.lightened(0.12))
	if moss_edge != null:
		var grass_tint := Color("d5cfac") if course_rect.position.x >= 5740.0 else Color.WHITE
		_draw_moss(size.x, grass_tint)
		return
	draw_rect(Rect2(0, 0, size.x, 4), cap)
	draw_rect(Rect2(0, 4, size.x, 5), cap.darkened(0.33))
	for x in range(7, int(size.x) - 12, 16):
		var width := rng.randi_range(1, 3) * 4
		draw_rect(Rect2(x, 9, width, rng.randi_range(1, 3) * 4), cap.darkened(0.49))
		if rng.randf() < 0.55:
			draw_rect(Rect2(x, -4, width, 4), cap.darkened(0.2))
			draw_rect(Rect2(x + 4, -8, 4, 4), cap.darkened(0.09))

func _draw_rock(size: Vector2, body: Color) -> void:
	var tile := Vector2(330, 275)
	var ratio := rock_material.get_size() / tile
	var offset := Vector2(fposmod(course_rect.position.x, tile.x), fposmod(course_rect.position.y, tile.y))
	var tint := Color("fff1e3").lerp(body, 0.26)
	var row := -offset.y
	while row < size.y:
		var column := -offset.x
		while column < size.x:
			var sample := Rect2(Vector2(column, row), tile).intersection(Rect2(Vector2.ZERO, size))
			var source := Rect2((sample.position - Vector2(column, row)) * ratio, sample.size * ratio)
			draw_texture_rect_region(rock_material, sample, source, tint)
			column += tile.x
		row += tile.y

func _draw_vertical_fractures(size: Vector2, rng: RandomNumberGenerator) -> void:
	if size.y < 160.0:
		return
	var x := 42.0
	while x < size.x - 25.0:
		var points := PackedVector2Array()
		var start_y := rng.randf_range(16.0, 66.0)
		var end_y := minf(size.y - 6.0, start_y + rng.randf_range(230.0, 545.0))
		for y in range(int(start_y), int(end_y), 41):
			var drift := sin(float(y) * 0.021 + x) * 12.0
			points.append(Vector2(clampf(x + drift + rng.randf_range(-9.0, 9.0), 6, size.x - 8), y))
		if points.size() >= 2:
			draw_polyline(points, Color("231f267a"), rng.randf_range(6.0, 11.0))
			for i in range(points.size() - 1):
				if rng.randf() < 0.47:
					var a := points[i] + Vector2(4, 0)
					var b := a.lerp(points[i + 1] + Vector2(4, 0), rng.randf_range(0.36, 0.83))
					draw_line(a, b, Color("aa82684a"), 2)
		x += rng.randf_range(69.0, 138.0)
	for face_y in range(115, int(size.y) - 90, 192):
		var center := Vector2(size.x * rng.randf_range(0.30, 0.68), face_y)
		var width := rng.randf_range(19.0, minf(64.0, size.x * 0.33))
		draw_colored_polygon(PackedVector2Array([
			center + Vector2(-width, -18), center + Vector2(-width * 0.26, -9), center + Vector2(width * 0.7, -22),
			center + Vector2(width, 9), center + Vector2(width * 0.6, 82), center + Vector2(-width * 0.45, 67),
		]), Color("191f264d"))

func _draw_cliff_edge(edge: float, side: float, depth: float, rng: RandomNumberGenerator) -> void:
	var y := 76 if depth >= 160.0 else 24
	while y < int(depth) - 68:
		var reach: float = rng.randf_range(9.0, 29.0 if y < 160 else 53.0)
		var drop: float = rng.randf_range(33.0, 72.0)
		var inset := rng.randf_range(12.0, 45.0)
		var at := Vector2(edge, y)
		var points := PackedVector2Array([
			at + Vector2(-inset * side, -8), at + Vector2(3.0 * side, -4),
			at + Vector2(reach * side, 10), at + Vector2((reach - 3.0) * side, drop * 0.57),
			at + Vector2(5.0 * side, drop), at + Vector2(-inset * side, drop - 7.0),
		])
		var sample_x := rng.randf_range(0.12, 0.72)
		var uvs := PackedVector2Array([Vector2(sample_x, 0.29), Vector2(sample_x + 0.09, 0.31), Vector2(sample_x + 0.16, 0.35), Vector2(sample_x + 0.15, 0.45), Vector2(sample_x + 0.10, 0.50), Vector2(sample_x, 0.48)])
		draw_polygon(points, PackedColorArray([Color("c0ada0").darkened(rng.randf_range(0.0, 0.2))]), uvs, rock_material)
		draw_polyline(PackedVector2Array([points[0], points[1], points[2]]), Color("ab8f735a"), 2)
		draw_polyline(PackedVector2Array([points[3], points[4], points[5]]), Color("28272bc9"), 3)
		var crack := at + Vector2(-inset * side, 23)
		draw_polyline(PackedVector2Array([crack + Vector2(-33.0 * side, -13), crack + Vector2(-15.0 * side, 2), crack, points[4]]), Color("2d282b94"), 3)
		var planted := rng.randf() < 0.65
		if planted:
			_draw_ledge_moss(points[1], points[2])
			if cliff_foliage != null:
				var anchor := points[1].lerp(points[2], 0.45)
				_draw_rock_shrub(anchor, rng.randf_range(26.0, 52.0), rng.randf_range(18.0, 39.0))
		y += rng.randi_range(56, 98)
	for root_y in [9, 18, 32, 49]:
		if root_y >= depth - 4:
			break
		var root := Vector2(edge - 6.0 * side, root_y)
		var tip := root + Vector2((3.0 if root_y < 21 else -4.0) * side, 12)
		draw_polyline(PackedVector2Array([root, root + Vector2(2 * side, 6), tip]), Color("746445"), 2)
		draw_rect(Rect2(minf(root.x, root.x - 10.0 * side), root_y + 2, 10, 3), Color("687348"))

func _draw_ledge_moss(from: Vector2, to: Vector2) -> void:
	var start := from.lerp(to, 0.17)
	var end := from.lerp(to, 0.87)
	var middle := start.lerp(end, 0.45)
	draw_colored_polygon(PackedVector2Array([
		start, middle - Vector2(0, 2), end, end + Vector2(0, 4),
		middle + Vector2(0, 7), start + Vector2(0, 4),
	]), Color("405039"))
	draw_line(start.lerp(middle, 0.55), middle, Color("687952"), 2.0)

func _draw_cliff_plants(size: Vector2, rng: RandomNumberGenerator) -> void:
	if cliff_foliage == null or size.y < 160.0:
		return
	for x in range(48, int(size.x) - 28, 107):
		for y in range(104, int(size.y) - 45, 121):
			if rng.randf() < 0.53:
				continue
			var point := Vector2(x + rng.randf_range(-26, 21), y + rng.randf_range(-25, 33))
			var width := rng.randf_range(24.0, 53.0)
			_draw_rock_shrub(point, width, width * 0.72)

func _draw_rock_shrub(anchor: Vector2, width: float, height: float) -> void:
	draw_line(anchor + Vector2(-width * 0.22, 1), anchor + Vector2(width * 0.20, 0), Color("242e23a8"), 4)
	draw_texture_rect(cliff_foliage, Rect2(anchor.x - width * 0.5, anchor.y - height * 0.88, width, height), false, Color("9ba385"))

func _draw_moss(width: float, tint: Color) -> void:
	var atlas := moss_edge.get_size()
	var span := 490.0
	var offset := fposmod(course_rect.position.x, span)
	var x := -offset
	while x < width:
		var start := maxf(x, 0.0)
		var visible_width := minf(x + span, width) - start
		var dest := Rect2(start, -14, visible_width, 30)
		var source := Rect2((start - x) * atlas.x / span, atlas.y * 0.428, visible_width * atlas.x / span, atlas.y * 0.137)
		draw_texture_rect_region(moss_edge, dest, source, tint)
		x += span
