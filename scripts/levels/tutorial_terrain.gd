extends Node2D

var course_rect: Rect2

func _draw() -> void:
	var size := course_rect.size
	var x := course_rect.position.x
	if size.y <= 32.0:
		_draw_deck(size)
	elif x >= 5740.0:
		_draw_bank(size, Color("3b4245"), Color("292e34"), Color("a89e82"), false)
	elif x >= 3200.0:
		_draw_bank(size, Color("434640"), Color("2d3633"), Color("799362"), true)
	elif x >= 2300.0:
		_draw_bank(size, Color("514139"), Color("302f31"), Color("c09664"), false)
	else:
		_draw_bank(size, Color("59443c"), Color("342e32"), Color("a09865"), true)

func _draw_deck(size: Vector2) -> void:
	draw_rect(Rect2(Vector2.ZERO, size), Color("51362c"))
	draw_rect(Rect2(0, 0, size.x, 5), Color("cb9b62"))
	draw_rect(Rect2(0, size.y - 6, size.x, 6), Color("32262a"))
	for x in range(6, int(size.x) - 4, 16):
		draw_rect(Rect2(x, 6, 3, size.y - 12), Color("785139"))
	for x in [12.0, size.x - 18.0]:
		draw_rect(Rect2(x, 2, 6, size.y - 3), Color("b58d5c"))
		draw_rect(Rect2(x + 2, 10, 2, 2), Color("362e2d"))

func _draw_bank(size: Vector2, body: Color, shadow: Color, cap: Color, grass: bool) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = int(course_rect.position.x * 53 + course_rect.position.y)
	draw_rect(Rect2(Vector2.ZERO, size), shadow)
	draw_rect(Rect2(0, 0, size.x, minf(50, size.y)), body)
	for band in range(18, int(size.y) - 8, 36):
		var rise := rng.randi_range(0, 3) * 4
		draw_colored_polygon(PackedVector2Array([
			Vector2(0, band), Vector2(size.x * 0.32, band + rise), Vector2(size.x * 0.72, band - 8),
			Vector2(size.x, band - 4), Vector2(size.x, band + 8), Vector2(size.x * 0.72, band + 4),
			Vector2(size.x * 0.32, band + rise + 12), Vector2(0, band + 12),
		]), body.darkened(minf(0.58, band / 600.0)))
		for i in range(8, int(size.x) - 20, 28):
			var dot_x := i + rng.randi_range(0, 4) * 4
			var dot_y := band + rng.randi_range(1, 5) * 4
			if dot_y <= size.y - 4:
				draw_rect(Rect2(dot_x, dot_y, rng.randi_range(1, 4) * 4, 4), body.lightened(0.12))
	draw_rect(Rect2(0, 0, size.x, 4), cap)
	draw_rect(Rect2(0, 4, size.x, 5), cap.darkened(0.33))
	for x in range(7, int(size.x) - 12, 16):
		var width := rng.randi_range(1, 3) * 4
		draw_rect(Rect2(x, 9, width, rng.randi_range(1, 3) * 4), cap.darkened(0.49))
		if grass and rng.randf() < 0.55:
			draw_rect(Rect2(x, -4, width, 4), cap.darkened(0.2))
			draw_rect(Rect2(x + 4, -8, 4, 4), cap.darkened(0.09))
