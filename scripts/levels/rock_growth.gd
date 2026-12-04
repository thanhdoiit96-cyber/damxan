extends RefCounted

const ROOT := Color("273326")
const MOSS_SHADOW := Color("354636")
const MOSS_LIGHT := Color("879468")

static func moss(canvas: CanvasItem, center: Vector2, axis: Vector2, width: float, depth: float, tint: Color, rng: RandomNumberGenerator, texture: Texture2D = null) -> void:
	var tangent := axis.normalized()
	if tangent.x < 0.0:
		tangent = -tangent
	var down := tangent.orthogonal() * -1.0
	var outline := PackedVector2Array()
	var uv := PackedVector2Array()
	for i in range(9):
		var local_x := float(i) / 8.0
		var compression := sin(local_x * PI)
		var step := -depth * compression * rng.randf_range(0.1, 0.42)
		outline.append(_at(center, tangent, down, width * (local_x - 0.5), step))
		uv.append(Vector2(local_x, 0.43 + step * 0.01))
	for i in range(8, -1, -1):
		var local_x := float(i) / 8.0
		var step := depth * sin(local_x * PI) * rng.randf_range(0.38, 1.05)
		if i == 0 or i == 8:
			continue
		outline.append(_at(center, tangent, down, width * (local_x - 0.5), step))
		uv.append(Vector2(local_x, 0.46 + step * 0.018))
	canvas.draw_colored_polygon(outline, ROOT.lerp(tint, 0.45))
	if texture != null:
		canvas.draw_polygon(outline, PackedColorArray([tint]), uv, texture)
	for i in range(ceili(width * depth / 21.0)):
		var x := rng.randf_range(-width * 0.43, width * 0.43)
		var y := rng.randf_range(-depth * 0.16, depth * 0.60)
		var at := _at(center, tangent, down, x, y).round()
		if not Geometry2D.is_point_in_polygon(at, outline):
			continue
		var color := MOSS_SHADOW.lerp(tint, rng.randf())
		if y < depth * 0.20 and rng.randf() < 0.36:
			color = tint.lerp(MOSS_LIGHT, rng.randf_range(0.15, 0.59))
		canvas.draw_rect(Rect2(at, Vector2(rng.randf_range(1.2, 3.1), rng.randf_range(1.0, 2.1)).round()), color)

static func grass(canvas: CanvasItem, foot: Vector2, height: float, rng: RandomNumberGenerator) -> void:
	var root := foot.round()
	canvas.draw_line(root - Vector2(4, -1), root + Vector2(5, 1), ROOT, 2)
	for i in range(rng.randi_range(4, 6)):
		var side := float(i) - 2.3
		var length := height * rng.randf_range(0.50, 1.0)
		var tip := (root + Vector2(side * length * 0.57, -length)).round()
		var elbow := root.lerp(tip, 0.55) + Vector2(-side, 0)
		var stem := root + Vector2(side, 1)
		var width := rng.randf_range(1.2, 2.7)
		var blade := Color("485e35").lerp(Color("899467"), rng.randf() * 0.72)
		canvas.draw_colored_polygon(PackedVector2Array([
			stem - Vector2(width * 0.5, 0), elbow - Vector2(width * 0.25, 0), tip,
			elbow + Vector2(width * 0.48, 0), stem + Vector2(width * 0.65, 0),
		]), blade)

static func _at(center: Vector2, tangent: Vector2, down: Vector2, x: float, y: float) -> Vector2:
	return center + tangent * x + down * y
