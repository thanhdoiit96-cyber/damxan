@tool
extends Node2D

const BAMBOO_ART := preload("res://scripts/levels/bamboo_art.gd")
const GROWTH := preload("res://scripts/levels/rock_growth.gd")

var course_rect: Rect2
var rock_material: Texture2D
var moss_edge: Texture2D
var cliff_foliage: Texture2D
var support_depth := 0.0
var left_exposed := false
var right_exposed := false
var mantle_edge := false
var creek_bridge := false
var top_profile := PackedVector2Array()
var faceted_rock := false

func _ready() -> void:
	texture_repeat = CanvasItem.TEXTURE_REPEAT_ENABLED

func _draw() -> void:
	var size := course_rect.size
	var x := course_rect.position.x
	if size.y <= 32.0:
		if creek_bridge:
			BAMBOO_ART.footbridge(self, size.x)
		else:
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
	if rock_material != null:
		_draw_rock(size, body, shadow)
		_draw_vertical_fractures(size, rng)
		if faceted_rock:
			_draw_rock_ledges(size, rng)
		_draw_cliff_plants(size, rng)
		_draw_earthen_lip(size, body, rng)
	else:
		draw_rect(Rect2(Vector2.ZERO, size), shadow)
		draw_rect(Rect2(0, 0, size.x, minf(50, size.y)), body)
		for band in range(18, int(size.y) - 8, 36):
			for i in range(8, int(size.x) - 20, 28):
				var dot_x := i + rng.randi_range(0, 4) * 4
				var dot_y := band + rng.randi_range(1, 5) * 4
				if dot_y <= size.y - 4:
					draw_rect(Rect2(dot_x, dot_y, rng.randi_range(1, 4) * 4, 4), body.lightened(0.12))
	if moss_edge != null:
		var grass_tint := Color("d5cfac") if course_rect.position.x >= 5740.0 else Color.WHITE
		var top := TraversalLayout.bank_top(top_profile, size.x)
		for i in range(1, top.size()):
			var segment := top[i] - top[i - 1]
			draw_set_transform(top[i - 1], segment.angle())
			_draw_moss(segment.length(), grass_tint, top[i - 1].x)
		draw_set_transform(Vector2.ZERO)
		return
	draw_rect(Rect2(0, 0, size.x, 4), cap)
	draw_rect(Rect2(0, 4, size.x, 5), cap.darkened(0.33))
	for x in range(7, int(size.x) - 12, 16):
		var width := rng.randi_range(1, 3) * 4
		draw_rect(Rect2(x, 9, width, rng.randi_range(1, 3) * 4), cap.darkened(0.49))
		if rng.randf() < 0.55:
			draw_rect(Rect2(x, -4, width, 4), cap.darkened(0.2))
			draw_rect(Rect2(x + 4, -8, 4, 4), cap.darkened(0.09))

func _draw_rock(size: Vector2, body: Color, shadow: Color) -> void:
	var silhouette := bank_polygon(size)
	var uvs := PackedVector2Array()
	for point in silhouette:
		uvs.append((course_rect.position + point) / Vector2(490, 670))
	draw_colored_polygon(silhouette, shadow)
	draw_polygon(silhouette, PackedColorArray([Color("ede2d5").lerp(body, 0.13)]), uvs, rock_material)

func bank_polygon(size: Vector2) -> PackedVector2Array:
	var silhouette := _bank_profile(0.0, 1.0, size.y, left_exposed)
	var right := _bank_profile(size.x, -1.0, size.y, right_exposed)
	right.reverse()
	silhouette.append_array(right)
	for i in range(top_profile.size() - 1, -1, -1):
		silhouette.append(top_profile[i])
	return silhouette

func _bank_profile(edge: float, inside: float, depth: float, exposed: bool) -> PackedVector2Array:
	var points := PackedVector2Array([Vector2(edge, 0)])
	if exposed and depth >= 155.0:
		var side_variation := sin(course_rect.position.x * 0.017 + inside) * 6.0
		for node: Vector2 in [
			Vector2(2, 9), Vector2(16, 20), Vector2(9, 37), Vector2(30, 63),
			Vector2(22, 97), Vector2(45, 128), Vector2(37, 179), Vector2(15, 217),
			Vector2(28, 260), Vector2(47, 315), Vector2(32, 369), Vector2(47, 426),
			Vector2(24, 482), Vector2(12, 553), Vector2(39, 612),
		]:
			if node.y >= depth:
				break
			var offset := node.x + side_variation * smoothstep(30.0, 175.0, node.y)
			points.append(Vector2(edge + inside * offset, node.y))
		points.append(Vector2(points[-1].x, depth))
	else:
		points.append(Vector2(edge, depth))
	return points

func _draw_earthen_lip(size: Vector2, tint: Color, rng: RandomNumberGenerator) -> void:
	if not top_profile.is_empty():
		var top := TraversalLayout.bank_top(top_profile, size.x)
		var strip := top.duplicate()
		for i in range(top.size() - 1, -1, -1):
			strip.append(top[i] + Vector2(0, rng.randf_range(10, 18)))
		draw_colored_polygon(strip, Color("786044"))
		return
	var profile := PackedVector2Array([Vector2(0, 0), Vector2(size.x, 0)])
	for x in range(int(size.x) - 6, 3, -13):
		profile.append(Vector2(x, rng.randf_range(6.0, 18.0)))
	profile.append(Vector2(0, 7))
	draw_colored_polygon(profile, Color(tint.lerp(Color("815a3d"), 0.78), 0.78))
	for x in range(13, int(size.x) - 8, 41):
		var at := Vector2(x + rng.randf_range(-5.0, 5.0), rng.randf_range(2.0, 6.0))
		draw_line(at, at + Vector2(rng.randf_range(4.0, 13.0), 1.0), Color("b18b5b90"), 2.0)

func _draw_vertical_fractures(size: Vector2, rng: RandomNumberGenerator) -> void:
	if size.y < 160.0:
		return
	var x := 65.0
	while x < size.x - 58.0:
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

func _draw_cliff_plants(size: Vector2, rng: RandomNumberGenerator) -> void:
	if cliff_foliage == null or size.y < 160.0:
		return
	for x in range(48, int(size.x) - 28, 107):
		for y in range(104, int(size.y) - 45, 121):
			if rng.randf() < 0.69:
				continue
			var point := Vector2(x + rng.randf_range(-26, 21), y + rng.randf_range(-25, 33))
			var width := rng.randf_range(24.0, 53.0)
			_draw_rock_shrub(point, width, width * 0.72)

func _draw_rock_shrub(anchor: Vector2, width: float, height: float) -> void:
	var growth := RandomNumberGenerator.new()
	growth.seed = int((course_rect.position.x + anchor.x) * 173.0 + anchor.y * 37.0)
	GROWTH.moss(self, anchor, Vector2(1.0, -0.10), width * 0.63, height * 0.23, Color("515e40"), growth)
	if growth.randf() < 0.57:
		GROWTH.grass(self, anchor, height * 0.46, growth)

func _draw_rock_ledges(size: Vector2, rng: RandomNumberGenerator) -> void:
	if size.x < 180.0 or size.y < 230.0:
		return
	for y in range(85, int(size.y) - 78, 142):
		var x := rng.randf_range(66.0, size.x - 98.0)
		var width := minf(rng.randf_range(70, 182), size.x - x - 48.0)
		var edge := Vector2(x, y + rng.randf_range(-19, 25))
		var face := PackedVector2Array([
			edge, edge + Vector2(width * 0.30, -12), edge + Vector2(width * 0.72, -10),
			edge + Vector2(width, 2), edge + Vector2(width * 0.82, 31),
			edge + Vector2(width * 0.32, 57), edge + Vector2(8, 37),
		])
		var uvs := PackedVector2Array()
		for point in face:
			uvs.append((point + Vector2(y, x * 0.7)) / Vector2(330, 450))
		draw_colored_polygon(face, Color("33372f"))
		draw_polygon(face, PackedColorArray([Color("aaa08d")]), uvs, rock_material)
		draw_polyline(face.slice(0, 4), Color("848071"), 1.5)
		if cliff_foliage != null and y < 500 and rng.randf() > 0.42:
			_draw_rock_shrub(face[1].lerp(face[2], 0.54), 38, 26)

func _draw_moss(width: float, tint: Color, local_x: float) -> void:
	var atlas := moss_edge.get_size()
	var span := 490.0
	var offset := fposmod(course_rect.position.x + local_x, span)
	var x := -offset
	while x < width:
		var start := maxf(x, 0.0)
		var visible_width := minf(x + span, width) - start
		var dest := Rect2(start, -14, visible_width, 30)
		var source := Rect2((start - x) * atlas.x / span, atlas.y * 0.428, visible_width * atlas.x / span, atlas.y * 0.137)
		draw_texture_rect_region(moss_edge, dest, source, tint)
		x += span
