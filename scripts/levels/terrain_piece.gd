extends Node2D

var size: Vector2 = Vector2(128, 128)
var climbable: bool = true
var seed_value: float = 0.0

func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), Color("314650"))
	draw_polygon(PackedVector2Array([Vector2(0, 12), Vector2(size.x, 12), Vector2(size.x, size.y), Vector2(size.x * 0.7, size.y), Vector2(size.x * 0.36, 34)]), PackedColorArray([Color("273945")]))
	for layer in range(1, int(size.y / 38) + 1):
		var y: float = layer * 38.0
		var x: float = 8 + fposmod(seed_value + layer * 37.0, maxf(size.x - 24, 1))
		draw_polyline(PackedVector2Array([Vector2(4, y), Vector2(x, y - 8), Vector2(minf(size.x - 4, x + 40), y + 5), Vector2(size.x - 4, y - 2)]), Color(0.4, 0.48, 0.5, 0.35), 2)
	draw_rect(Rect2(0, 0, size.x, minf(size.y, 10)), Color("9a8962"))
	draw_line(Vector2.ZERO, Vector2(size.x, 0), Color("80b98c"), 4)
	for i in range(int(size.x / 24)):
		var x: float = 10 + i * 24
		var height: float = 5 + fposmod(seed_value + i * 13, 8)
		draw_line(Vector2(x, 0), Vector2(x - 3, -height), Color("5e9b76"), 2)
		draw_line(Vector2(x + 2, 0), Vector2(x + 6, -height * 0.7), Color("89bb8b"), 2)
	if climbable and size.y >= 64:
		for x in [3.0, size.x - 3.0]:
			draw_line(Vector2(x, 14), Vector2(x, size.y - 6), Color("75ad84"), 3)
			for y in range(28, int(size.y - 8), 32):
				draw_line(Vector2(x, y), Vector2(x + (8 if x < size.x / 2 else -8), y - 5), Color("d6c391"), 2)
