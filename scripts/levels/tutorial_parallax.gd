extends Node2D

## Scene-wide strips share a palette and take their offset from the same camera.
@export var depth := 0
var origin: Node2D

func _ready() -> void:
	origin = get_parent()
	z_index = [-100, -80, 5][depth]

func _process(_delta: float) -> void:
	var camera := get_viewport().get_camera_2d()
	if camera == null:
		return
	var center := origin.to_local(camera.get_screen_center_position())
	var factor: float = [0.15, 0.50, 1.15][depth]
	position = Vector2((center.x - 960.0) * (1.0 - factor), (center.y - 540.0) * (1.0 - factor))

func _draw() -> void:
	match depth:
		0:
			_draw_sky()
		1:
			_draw_forest()
		2:
			_draw_fronds()

func _draw_sky() -> void:
	for i in range(100):
		var tint := Color("ad8c7d").lerp(Color("4d6970"), float(i) / 99)
		draw_rect(Rect2(-3000, -1400 + 30 * i, 13500, 31), tint)
	draw_circle(Vector2(1420, 200), 54, Color("f4cc97"))
	_ridge(452, 99, 272, Color("697c82"))
	_ridge(577, 95, 191, Color("62777b"))
	_ridge(679, 72, 133, Color("536d72"))

func _ridge(height: float, relief: float, wavelength: float, tint: Color) -> void:
	var points := PackedVector2Array([Vector2(-3000, 2100)])
	for x in range(-3000, 10601, 40):
		var y := height + sin(x / wavelength) * relief + sin(x / (wavelength * 0.51)) * relief * 0.27
		points.append(Vector2(x, roundf(y / 4) * 4))
	points.append(Vector2(10600, 2100))
	draw_colored_polygon(points, tint)

func _draw_forest() -> void:
	_ridge(740, 84, 208, Color("486661"))
	for i in range(-10, 37):
		var x := float(i * 173)
		var canopy_height := 145.0 + sin(i * 2.93) * 46.0
		var base := Vector2(x, 939 + sin(i * 0.65) * 55.0)
		var top := base + Vector2(12, -canopy_height)
		draw_line(base, top, Color("3c5955"), 11.0)
		_crown(top, 89 + 16 * cos(i * 4.2), Color("3f6057"))
	# The same watercourse is revealed between the three ravines.
	var falls := Vector2(2760, 672)
	draw_colored_polygon(PackedVector2Array([falls + Vector2(-144, -18), falls + Vector2(100, -58), falls + Vector2(146, 262), falls + Vector2(-139, 251)]), Color("4d625d"))
	for i in 9:
		var start := falls + Vector2(i * 13 - 63, 0)
		draw_colored_polygon(PackedVector2Array([start, start + Vector2(12, 0), start + Vector2(34, 248), start + Vector2(8, 258)]), Color("a6c1b8").lerp(Color("5a8583"), float(i % 4) * 0.2))
	for i in 5:
		_crown(falls + Vector2(i * 44 - 86, 250), 63, Color("769d91"))

func _crown(at: Vector2, width: float, tint: Color) -> void:
	draw_colored_polygon(PackedVector2Array([
		at + Vector2(-width, 28), at + Vector2(-width * 0.84, 5), at + Vector2(-width * 0.43, -22),
		at + Vector2(12, -32), at + Vector2(width * 0.72, -13), at + Vector2(width, 11),
		at + Vector2(width * 0.65, 35), at + Vector2(-width * 0.36, 42),
	]), tint)

func _draw_fronds() -> void:
	for i in range(-2, 20):
		var base := Vector2(i * 430 + 165, 1310 + sin(i * 3.1) * 22.0)
		var tint := Color("172f30")
		for direction in [-1.0, 1.0]:
			var tip := base + Vector2(direction * 92, -167)
			draw_line(base, tip, tint, 8)
			for j in range(1, 7):
				var stem := base.lerp(tip, j / 7.0)
				draw_colored_polygon(PackedVector2Array([stem, stem + Vector2(direction * (73 - j * 7), -34), stem + Vector2(direction * 12, 3)]), tint)
