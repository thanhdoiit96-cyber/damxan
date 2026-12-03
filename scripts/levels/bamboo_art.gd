extends RefCounted
## Shared bamboo pieces for scenery. The caller owns size and collision.

const INK := Color("252c22")
const BAMBOO := Color("555d3c")
const LIGHT := Color("839064")
const JOINT := Color("3c452d")
const FIBER := Color("a28b60")
const EARTH := Color("5b5242")

static func pole(canvas: CanvasItem, from: Vector2, to: Vector2, width: float = 9.0) -> void:
	var axis := (to - from).normalized()
	var side := axis.orthogonal()
	canvas.draw_line(from, to, INK, width + 2.0)
	canvas.draw_line(from, to, BAMBOO, width)
	canvas.draw_line(from - side * width * 0.32, to - side * width * 0.32, JOINT, width * 0.34)
	canvas.draw_line(from + side * width * 0.22, to + side * width * 0.22, LIGHT, maxf(1.0, width * 0.12))
	for distance in range(15, int(from.distance_to(to)), 31):
		var at := from + axis * distance
		canvas.draw_line(at - side * width * 0.5, at + side * width * 0.5, JOINT, 2)
		canvas.draw_line(at - axis - side * width * 0.35, at - axis + side * width * 0.45, LIGHT, 1)

static func tie(canvas: CanvasItem, at: Vector2, width: float, angle: float = 0.0) -> void:
	var across := Vector2.RIGHT.rotated(angle)
	var across_half := across * width * 0.5
	var along := across.orthogonal()
	for i: float in [-2.0, 1.0, 4.0]:
		var point := at + along * i
		canvas.draw_line(point - across_half + along, point + across_half + along, INK, 2)
		canvas.draw_line(point - across_half, point + across_half, FIBER, 2)

static func stake(canvas: CanvasItem, foot: Vector2, height: float, marked: bool = false, direction: float = 1.0) -> void:
	var top := foot + Vector2(1, -height)
	canvas.draw_rect(Rect2(foot - Vector2(8, 2), Vector2(16, 4)), EARTH)
	pole(canvas, foot + Vector2(0, 2), top, 11 if marked else 7)
	var cut_width := 5.0 if marked else 3.0
	canvas.draw_line(top - Vector2(cut_width, 0), top + Vector2(cut_width, 0), LIGHT, 3)
	canvas.draw_line(top - Vector2(cut_width * 0.55, 0), top + Vector2(cut_width * 0.55, 0), INK, 1)
	if marked:
		var at := top + Vector2(2, 18)
		var tip := at + Vector2(direction * 24, 1)
		pole(canvas, at - Vector2(direction * 8, 0), tip, 7)
		canvas.draw_polyline(PackedVector2Array([tip + Vector2(-direction * 7, -5), tip, tip + Vector2(-direction * 7, 5)]), FIBER, 2)
		tie(canvas, at, 15)

static func deck(canvas: CanvasItem, size: Vector2, support_depth: float) -> void:
	if support_depth > size.y:
		var a := Vector2(14, size.y - 4)
		var b := Vector2(size.x - 14, size.y - 4)
		var foot_a := Vector2(a.x - 3, support_depth + 2)
		var foot_b := Vector2(b.x + 3, support_depth + 2)
		pole(canvas, a, foot_b - Vector2(0, 6), 5)
		pole(canvas, b, foot_a - Vector2(0, 6), 5)
		pole(canvas, a, foot_a, 9)
		pole(canvas, b, foot_b, 9)
		tie(canvas, a + Vector2(0, 6), 14)
		tie(canvas, b + Vector2(0, 6), 14)
		for foot in [foot_a, foot_b]:
			canvas.draw_rect(Rect2(foot - Vector2(7, 4), Vector2(14, 4)), EARTH)
	var slat_count := maxi(2, ceili(size.x / 11.0))
	var slat_width := size.x / slat_count
	canvas.draw_rect(Rect2(Vector2.ZERO, size), INK)
	for i in slat_count:
		var x := i * slat_width
		var slat := BAMBOO.lerp(Color("766647"), float((i * 7) % 11) / 18.0)
		var joint_y := size.y * 0.4 + float(i * 7 % 6)
		canvas.draw_rect(Rect2(x + 1, 1, slat_width - 1, size.y - 6), slat)
		canvas.draw_rect(Rect2(x + 2, 1, slat_width - 3, 2), LIGHT.lerp(slat, 0.45))
		canvas.draw_rect(Rect2(x + slat_width - 2, 3, 2, size.y - 9), JOINT)
		canvas.draw_rect(Rect2(x + 1, joint_y, slat_width - 1, 2), JOINT)
	pole(canvas, Vector2(3, size.y - 3), Vector2(size.x - 3, size.y - 3), 5)
	tie(canvas, Vector2(14, size.y * 0.48), size.y - 3, PI * 0.5)
	tie(canvas, Vector2(size.x - 14, size.y * 0.48), size.y - 3, PI * 0.5)
