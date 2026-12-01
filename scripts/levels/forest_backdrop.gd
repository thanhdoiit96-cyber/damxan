extends Node2D

var camera: Camera2D
var viewport_size: Vector2
var travel: float = 0.0

func _ready() -> void:
	z_index = -100

func _process(_delta: float) -> void:
	camera = get_viewport().get_camera_2d()
	if camera == null:
		return
	viewport_size = get_viewport().get_visible_rect().size
	global_position = camera.get_screen_center_position() - viewport_size / 2
	travel = camera.get_screen_center_position().x
	queue_redraw()

func _draw() -> void:
	if viewport_size == Vector2.ZERO:
		return
	for band in range(96):
		var tint: Color = Color("172c3c").lerp(Color("668077"), band / 95.0)
		draw_rect(Rect2(0, band * viewport_size.y / 96, viewport_size.x, viewport_size.y / 96 + 1), tint)
	draw_circle(Vector2(viewport_size.x * 0.72 - fposmod(travel * 0.025, 180), viewport_size.y * 0.22), 44, Color(0.8, 0.86, 0.68, 0.3))
	for layer in range(3):
		var points := PackedVector2Array([Vector2(-80, viewport_size.y)])
		for index in range(-1, 26):
			var x: float = index * viewport_size.x / 24.0
			var y: float = viewport_size.y * (0.43 + layer * 0.14) + sin((x + travel * (0.06 + layer * 0.05)) / (190.0 - layer * 30)) * (80 - layer * 10)
			points.append(Vector2(x, y))
		points.append(Vector2(viewport_size.x + 80, viewport_size.y))
		draw_colored_polygon(points, [Color("486565"), Color("34575a"), Color("24464d")][layer])
	for i in range(-1, 15):
		var x: float = i * 180 - fposmod(travel * 0.22, 180)
		var height: float = 270 + sin(i * 2.6) * 70
		var base: float = viewport_size.y * 0.86
		draw_line(Vector2(x, base), Vector2(x + 16, base - height), Color("1b3b44"), 14)
		for branch in range(4):
			var y: float = base - height + branch * 44
			draw_colored_polygon(PackedVector2Array([Vector2(x + 16, y - 55), Vector2(x - 65 + branch * 8, y + 55), Vector2(x + 84 - branch * 8, y + 55)]), Color("22434a"))
