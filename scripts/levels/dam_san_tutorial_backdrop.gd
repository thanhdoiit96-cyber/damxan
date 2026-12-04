extends Node2D

const INK := Color("161923")
const DEEP := Color("24222e")
const IVORY := Color("f0e3c9")
const TERRACOTTA := Color("a94e43")
const JADE := Color("8bc2ac")
const GOLD := Color("c7a66a")

var camera: Camera2D
var viewport_size: Vector2
var camera_x: float = 0.0
var camera_y: float = 0.0

func _ready() -> void:
	name = "DamSanTutorialBackdrop"
	z_index = -100

func _process(_delta: float) -> void:
	camera = get_viewport().get_camera_2d()
	if camera == null:
		return
	viewport_size = get_viewport().get_visible_rect().size
	camera_x = camera.get_screen_center_position().x
	camera_y = camera.get_screen_center_position().y
	global_position = camera.get_screen_center_position() - viewport_size / 2.0
	queue_redraw()

func _draw() -> void:
	if viewport_size == Vector2.ZERO:
		return
	_draw_sky()
	_draw_far_hills()
	_draw_mid_hills()
	_draw_world_landmarks()
	_draw_foreground_canopy()
	_draw_film_edges()

func _draw_sky() -> void:
	for band in range(72):
		var t := float(band) / 71.0
		var top := Color("1a2632")
		var bottom := Color("d1aa72")
		var tint := top.lerp(bottom, t)
		tint = tint.lerp(Color("a94e43"), maxf(0.0, t - 0.78) * 0.24)
		var y := band * viewport_size.y / 72.0
		draw_rect(Rect2(0, y, viewport_size.x, viewport_size.y / 72.0 + 1), tint)

	var sun_x := viewport_size.x * 0.76 - fposmod(camera_x * 0.018, 150.0)
	var sun_y := viewport_size.y * 0.19
	draw_circle(Vector2(sun_x, sun_y), 46, Color(1.0, 0.82, 0.52, 0.16))
	draw_circle(Vector2(sun_x, sun_y), 28, Color(1.0, 0.86, 0.58, 0.30))

func _draw_far_hills() -> void:
	var base_y := viewport_size.y * 0.60
	for layer in range(3):
		var speed := 0.018 + layer * 0.028
		var offset := -fposmod(camera_x * speed, viewport_size.x * 0.5)
		var points := PackedVector2Array([Vector2(-viewport_size.x, viewport_size.y)])
		for i in range(-2, 8):
			var x := offset + i * viewport_size.x * 0.25
			var h := viewport_size.y * (0.20 - layer * 0.018)
			var y := base_y - h - sin((i + layer * 1.7) * 1.13) * (34.0 + layer * 14.0)
			points.append(Vector2(x, y))
		points.append(Vector2(viewport_size.x * 2, base_y + 300))
		points.append(Vector2(viewport_size.x * 2, viewport_size.y))
		var colors := [Color("7a6f63"), Color("52666a"), Color("344e50")]
		draw_colored_polygon(points, colors[layer])

func _draw_mid_hills() -> void:
	for i in range(-1, 20):
		var spacing := 118.0
		var x := i * spacing - fposmod(camera_x * 0.09, spacing)
		var base := viewport_size.y * 0.82
		var height := 92.0 + fposmod(float(i * 37), 50.0)
		draw_colored_polygon(PackedVector2Array([
			Vector2(x - 42, base),
			Vector2(x - 3, base - height),
			Vector2(x + 38, base),
		]), Color("2d4b45"))
		draw_line(Vector2(x - 3, base - height), Vector2(x - 3, base + 20), Color("263a38"), 5)
		for branch in range(3):
			var cy := base - height + 20 + branch * 24
			draw_colored_polygon(PackedVector2Array([
				Vector2(x - 3, cy - 18),
				Vector2(x - 48 + branch * 5, cy + 22),
				Vector2(x + 42 - branch * 4, cy + 20),
			]), Color("36574d").darkened(branch * 0.06))

func _draw_world_landmarks() -> void:
	var local_left := camera_x - viewport_size.x * 0.5
	var local_right := camera_x + viewport_size.x * 0.5

	if local_right > -400 and local_left < 1900:
		_draw_village(local_left)
	if local_right > 2100 and local_left < 3650:
		_draw_training_field(local_left)
	if local_right > 3500 and local_left < 5700:
		_draw_grove(local_left)
	if local_right > 5600:
		_draw_ancestor_gate(local_left)

func world_to_screen(world_x: float) -> float:
	return world_x - camera_x + viewport_size.x * 0.5

func _draw_village(local_left: float) -> void:
	var world := 380.0
	var x := world_to_screen(world)
	var base_y := viewport_size.y * 0.84
	if x < -700 or x > viewport_size.x + 700:
		return

	_draw_longhouse(Vector2(x - 490, base_y), 1.25)
	_draw_gong_group(Vector2(x + 255, base_y), 1.0)

	# A slow-breathing woven field inspired by diamond textile rhythm.
	var pattern_x := x - 210
	for row in range(3):
		for col in range(9):
			var px := pattern_x + col * 38
			var py := base_y - 92 + row * 22
			_draw_diamond(Vector2(px, py), 14, [JADE, TERRACOTTA, IVORY][(row + col) % 3])

func _draw_longhouse(at: Vector2, scale: float) -> void:
	var w := 560.0 * scale
	var h := 210.0 * scale
	var roof_y := at.y - h
	draw_rect(Rect2(at.x - w * 0.5, at.y - h * 0.66, w, h * 0.66), Color("5a4938"))
	draw_colored_polygon(PackedVector2Array([
		Vector2(at.x - w * 0.62, roof_y + h * 0.28),
		Vector2(at.x - w * 0.30, roof_y - 22),
		Vector2(at.x + w * 0.32, roof_y - 22),
		Vector2(at.x + w * 0.62, roof_y + h * 0.28),
	]), Color("3f3329"))
	draw_line(Vector2(at.x - w * 0.48, roof_y + h * 0.24), Vector2(at.x + w * 0.48, roof_y + h * 0.24), GOLD, 5)
	for i in range(-3, 4):
		draw_rect(Rect2(at.x + i * 42 * scale - 5, at.y - h * 0.58, 10 * scale, h * 0.58), Color("352e29"))
	for i in range(5):
		var px := at.x - w * 0.38 + i * w * 0.19
		draw_rect(Rect2(px, at.y - h * 0.49, w * 0.10, h * 0.32), Color("7a6044"))

func _draw_gong_group(at: Vector2, scale: float) -> void:
	for i in range(3):
		var cx := at.x + i * 24 * scale
		var cy := at.y - (82 + i * 8) * scale
		draw_circle(Vector2(cx, cy), (24 - i * 3) * scale, Color("6f5538"))
		draw_circle(Vector2(cx, cy), (17 - i * 2) * scale, GOLD)
		draw_circle(Vector2(cx, cy), 4 * scale, TERRACOTTA)

func _draw_diamond(center: Vector2, radius: float, color: Color) -> void:
	draw_colored_polygon(PackedVector2Array([
		center + Vector2(0, -radius),
		center + Vector2(radius, 0),
		center + Vector2(0, radius),
		center + Vector2(-radius, 0),
	]), color)
	draw_colored_polygon(PackedVector2Array([
		center + Vector2(0, -radius * 0.45),
		center + Vector2(radius * 0.45, 0),
		center + Vector2(0, radius * 0.45),
		center + Vector2(-radius * 0.45, 0),
	]), DEEP)

func _draw_training_field(local_left: float) -> void:
	var field_x := world_to_screen(2780)
	var base_y := viewport_size.y * 0.84
	if field_x < -500 or field_x > viewport_size.x + 500:
		return
	draw_line(Vector2(field_x - 280, base_y - 80), Vector2(field_x - 280, base_y + 30), GOLD, 6)
	draw_line(Vector2(field_x + 280, base_y - 80), Vector2(field_x + 280, base_y + 30), GOLD, 6)
	for side in [-1.0, 1.0]:
		var cx: float = field_x + side * 280
		draw_colored_polygon(PackedVector2Array([
			Vector2(cx, base_y - 76),
			Vector2(cx + side * 92, base_y - 56),
			Vector2(cx + side * 30, base_y),
			Vector2(cx, base_y - 12),
		]), TERRACOTTA)
		for row in range(4):
			draw_rect(Rect2(cx - 5 + row * side * 12, base_y - 68 + row * 12, 22, 6), IVORY)

func _draw_grove(local_left: float) -> void:
	var offset := -fposmod(camera_x * 0.18, 260.0)
	for i in range(-2, 12):
		var x := offset + i * 260.0
		var base := viewport_size.y * 0.88
		var h := 330.0 + fposmod(float(i * 71), 130.0)
		draw_colored_polygon(PackedVector2Array([
			Vector2(x - 25, base),
			Vector2(x - 12, base - h),
			Vector2(x + 18, base - h),
			Vector2(x + 42, base),
		]), Color("263a38"))
		for branch in range(3):
			var bx := x + (branch - 1) * 22
			var by := base - h + 70 + branch * 64
			draw_colored_polygon(PackedVector2Array([
				Vector2(bx - 75, by),
				Vector2(bx - 20, by - 36),
				Vector2(bx + 46, by - 18),
				Vector2(bx + 82, by + 22),
			]), Color("34574d").darkened(branch * 0.08))

	var spirit_x := world_to_screen(4450)
	if spirit_x > -100 and spirit_x < viewport_size.x + 100:
		draw_line(Vector2(spirit_x - 72, viewport_size.y * 0.55), Vector2(spirit_x - 72, viewport_size.y * 0.81), GOLD, 4)
		draw_colored_polygon(PackedVector2Array([
			Vector2(spirit_x - 72, viewport_size.y * 0.55),
			Vector2(spirit_x - 12, viewport_size.y * 0.60),
			Vector2(spirit_x - 72, viewport_size.y * 0.68),
		]), TERRACOTTA)

func _draw_ancestor_gate(local_left: float) -> void:
	var gate_x := world_to_screen(6160)
	var base_y := viewport_size.y * 0.84
	if gate_x < -900 or gate_x > viewport_size.x + 900:
		return
	draw_colored_polygon(PackedVector2Array([
		Vector2(gate_x - 260, base_y),
		Vector2(gate_x - 210, base_y - 350),
		Vector2(gate_x - 125, base_y - 380),
		Vector2(gate_x - 80, base_y),
	]), Color("4a514e"))
	draw_colored_polygon(PackedVector2Array([
		Vector2(gate_x + 80, base_y),
		Vector2(gate_x + 125, base_y - 380),
		Vector2(gate_x + 210, base_y - 350),
		Vector2(gate_x + 260, base_y),
	]), Color("4a514e"))
	draw_colored_polygon(PackedVector2Array([
		Vector2(gate_x - 250, base_y - 340),
		Vector2(gate_x - 210, base_y - 390),
		Vector2(gate_x + 210, base_y - 390),
		Vector2(gate_x + 250, base_y - 340),
		Vector2(gate_x + 160, base_y - 300),
		Vector2(gate_x - 160, base_y - 300),
	]), Color("5f665d"))
	for i in range(-2, 3):
		_draw_diamond(Vector2(gate_x + i * 55, base_y - 322), 22, TERRACOTTA if i % 2 else JADE)

func _draw_foreground_canopy() -> void:
	var offset := -fposmod(camera_x * 0.12, 360.0)
	for i in range(-1, 8):
		var x := offset + i * 360.0
		var base_y := viewport_size.y
		draw_line(Vector2(x, base_y), Vector2(x - 28, viewport_size.y * 0.78), Color("1c302f"), 22)
		draw_colored_polygon(PackedVector2Array([
			Vector2(x - 28, viewport_size.y * 0.78),
			Vector2(x - 170, viewport_size.y * 0.70),
			Vector2(x - 92, viewport_size.y * 0.86),
		]), Color("243b38"))

func _draw_film_edges() -> void:
	var shade := INK
	for i in range(44):
		var alpha := (44 - i) / 44.0 * 0.22
		draw_rect(Rect2(0, i * 2, viewport_size.x, 2), Color(shade.lightened(i * 0.005), alpha))
