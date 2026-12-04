@tool
extends Node2D

const BUTTERFLY := preload("res://scripts/levels/tutorial_butterfly.gd")

@export var fern: Texture2D
@export var automatic_ground_cover := true
@export_range(0.25, 3.0, 0.05) var plant_spacing := 1.0
var banks: Array[Rect2] = []
var layout: TraversalLayout
var tree_feet := PackedVector2Array()
@export var saplings := PackedVector2Array([Vector2(867, 862), Vector2(1555, 855), Vector2(2110, 900), Vector2(3345, 900), Vector2(4320, 900), Vector2(5260, 860)])
@export var butterfly_sites := PackedVector2Array([Vector2(735, 816), Vector2(1500, 783), Vector2(3410, 848), Vector2(4260, 852), Vector2(5140, 817)])

func _ready() -> void:
	# The feet of these plants are authored in world coordinates.
	z_index = -1
	if Engine.is_editor_hint() or has_node("Butterflies"):
		return
	for at in butterfly_sites:
		var butterfly := BUTTERFLY.new()
		butterfly.position = at
		add_child(butterfly)

func _draw() -> void:
	if automatic_ground_cover:
		for bank in banks:
			if bank.size.y >= 150.0:
				_plant_bank(bank)
	if not has_node("Saplings"):
		for at in saplings:
			_draw_sapling(Vector2(at.x, layout.surface_y(at)) if layout != null else at)
	for foot in tree_feet:
		_draw_roots(foot)

func _draw_sapling(at: Vector2) -> void:
	var fork := at + Vector2(-2, -26)
	draw_line(at + Vector2(0, 2), fork + Vector2(3, -22), Color("574c38"), 4)
	draw_line(fork, fork + Vector2(-14, -11), Color("756548"), 3)
	draw_line(fork, fork + Vector2(13, -14), Color("756548"), 3)
	_draw_shrub(fork + Vector2(-14, -8), 25, 22)
	_draw_shrub(fork + Vector2(14, -11), 28, 23)
	_draw_shrub(fork + Vector2(2, -16), 30, 25)

func _plant_bank(bank: Rect2) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = int(bank.position.x) * 17 + 140
	var x := bank.position.x + 44.0
	while x < bank.end.x - 43.0:
		var ground := layout.surface_y(Vector2(x, bank.position.y)) if layout != null else bank.position.y
		var at := Vector2(x, ground + 2)
		_draw_grass(at, rng)
		if rng.randf() < 0.62:
			_draw_shrub(at, rng.randf_range(30, 58), rng.randf_range(14, 29))
		if rng.randf() < 0.66:
			_draw_flowers(at + Vector2(19, -1), rng)
		x += rng.randf_range(90, 154) * plant_spacing

func _draw_shrub(at: Vector2, width: float, height: float) -> void:
	if fern == null:
		return
	draw_rect(Rect2(at.x - width * 0.26, at.y - 2, width * 0.52, 4), Color("3d4531"))
	draw_texture_rect(fern, Rect2(at.x - width * 0.5, at.y - height * 0.92, width, height), false, Color("a9b697"))

func _draw_grass(at: Vector2, rng: RandomNumberGenerator) -> void:
	for i in range(8):
		var foot := at + Vector2(rng.randf_range(-14, 15), 0)
		var height := rng.randf_range(3, 14)
		var tip := foot + Vector2(rng.randf_range(-6, 6), -height)
		draw_line(foot, tip, Color("52623f").lerp(Color("a4a575"), rng.randf()), 1.5)

func _draw_flowers(at: Vector2, rng: RandomNumberGenerator) -> void:
	var petal := Color("e8d7b0") if rng.randf() < 0.58 else Color("c8949d")
	for i in range(3):
		var foot := at + Vector2(i * 5.0, 0)
		var head := foot + Vector2(rng.randf_range(-3, 3), -rng.randf_range(9, 18))
		draw_line(foot, head, Color("53683d"), 1.5)
		draw_rect(Rect2(head - Vector2(2, 1), Vector2(5, 3)), petal)
		draw_rect(Rect2(head - Vector2(0, 2), Vector2(2, 2)), petal.lightened(0.14))
		draw_rect(Rect2(head, Vector2(2, 1)), Color("b88952"))

func _draw_roots(foot: Vector2) -> void:
	draw_colored_polygon(PackedVector2Array([
		foot + Vector2(-94, 3), foot + Vector2(-51, -7), foot + Vector2(4, -10),
		foot + Vector2(55, -4), foot + Vector2(89, 4), foot + Vector2(25, 10), foot + Vector2(-41, 9),
	]), Color("352f2580"))
	for side in [-1.0, 1.0]:
		for scale in [0.65, 1.0]:
			var end := foot + Vector2(side * 76 * scale, 7.0 * scale)
			var root := PackedVector2Array([
				foot + Vector2(side * 19, -12), foot + Vector2(side * 38 * scale, -4),
				foot + Vector2(side * 57 * scale, 0), end,
			])
			draw_polyline(root, Color("4e3a2b"), 4.0 * scale)
			draw_polyline(root.slice(0, 3), Color("816449"), 1.5)
		_draw_shrub(foot + Vector2(56 * side, 2), 22, 17)
