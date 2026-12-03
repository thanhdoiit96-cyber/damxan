extends Node2D

const BAMBOO_ART := preload("res://scripts/levels/bamboo_art.gd")

var rings: PackedVector2Array
var banks: Array[Rect2] = []
var rock_material: Texture2D
var cliff_foliage: Texture2D
var swing_tree: Texture2D
var longhouse_art: Texture2D
var destination_gate_art: Texture2D
const WOOD := Color("4a3832")
const WOOD_LIGHT := Color("786050")
const STONE := Color("48514e")
const SHADOW := Color("2d3b3c")
const TRIM := Color("cea374")

func _ready() -> void:
	z_index = -3
	if swing_tree == null:
		return
	var palette := ShaderMaterial.new()
	palette.shader = preload("res://scripts/levels/tutorial_tree_palette.gdshader")
	for i in rings.size():
		var point := rings[i]
		var near_wall := i == rings.size() - 1
		var rect := _tree_rect(point, near_wall)
		var tree := Sprite2D.new()
		tree.texture = swing_tree
		tree.centered = false
		tree.position = rect.position
		tree.scale = rect.size / swing_tree.get_size()
		tree.flip_h = near_wall
		tree.modulate = Color("e3e4d6")
		tree.material = palette
		tree.show_behind_parent = true
		add_child(tree)

func _draw() -> void:
	# Course landmarks sit behind actors and have no collision.
	if swing_tree == null:
		_draw_watercourse()
	_draw_outcrops()
	_draw_longhouse(Vector2(-280, 900))
	for x in [245, 962, 1180, 2190, 2330, 3250, 3660, 4080, 4540, 4900, 5320, 5930]:
		for bank in banks:
			if bank.size.y >= 150.0 and x >= bank.position.x and x < bank.end.x:
				BAMBOO_ART.stake(self, Vector2(x, bank.position.y), 44.0)
				break
	for i in rings.size():
		_draw_anchor(rings[i], i == rings.size() - 1)
	_draw_stone_gate(Vector2(6632, 860))

func _draw_outcrops() -> void:
	for profile: Vector3 in [
		Vector3(852, 79, 46), Vector3(1210, 66, 33), Vector3(1605, 138, 88),
		Vector3(2020, 109, 64), Vector3(2420, 65, 42), Vector3(2630, 93, 50),
		Vector3(3510, 104, 62), Vector3(4125, 83, 45), Vector3(4490, 129, 84),
		Vector3(5004, 64, 36), Vector3(5410, 85, 62), Vector3(6215, 121, 69),
	]:
		for bank in banks:
			if bank.size.y < 150.0 or profile.x < bank.position.x or profile.x >= bank.end.x:
				continue
			var foot := Vector2(profile.x, bank.position.y + 5.0)
			_draw_ground_contact(foot, profile.y, 11.0)
			_draw_outcrop(foot + Vector2(-profile.y * 0.23, 0), Vector2(profile.y * 0.56, profile.z * 0.64), true)
			_draw_outcrop(foot + Vector2(profile.y * 0.12, 0), Vector2(profile.y * 0.75, profile.z), false)
			break
	# Lower silhouettes give the ravines depth below the playable lips.
	for at: Vector2 in [Vector2(600, 1285), Vector2(1090, 1350), Vector2(2255, 1295), Vector2(3918, 1340), Vector2(4785, 1360), Vector2(5625, 1350)]:
		_draw_outcrop(at, Vector2(128, 200), true, 240.0)
		_draw_outcrop(at + Vector2(30, 9), Vector2(95, 142), false, 240.0)

func _draw_outcrop(foot: Vector2, size: Vector2, mirror: bool, buried_depth: float = 0.0) -> void:
	var direction := -1.0 if mirror else 1.0
	var scale_by := Vector2(size.x * direction, size.y)
	var outline := PackedVector2Array()
	var uvs := PackedVector2Array()
	for corner: Vector2 in [
		Vector2(-0.5, 0), Vector2(-0.42, -0.58), Vector2(-0.25, -0.91),
		Vector2(0.07, -1), Vector2(0.36, -0.68), Vector2(0.5, -0.08), Vector2(0.22, 0.07),
	]:
		var point := foot + corner * scale_by
		if corner.y >= -0.08:
			point.y += buried_depth
		outline.append(point)
		uvs.append(Vector2(0.5, 0.71) + corner * Vector2(0.33, 0.38))
	draw_colored_polygon(outline, Color("464942"))
	if rock_material != null:
		draw_polygon(outline, PackedColorArray([Color("a0a095")]), uvs, rock_material)
	var crease := foot + Vector2(0.03, -0.53) * scale_by
	draw_colored_polygon(PackedVector2Array([outline[3], outline[4], outline[5], outline[6], crease]), Color("272c3080"))
	draw_polyline(PackedVector2Array([outline[1], outline[2], outline[3], crease]), Color("888f6a"), 2.0)
	draw_polyline(PackedVector2Array([outline[2], crease + Vector2(-size.x * 0.15, size.y * 0.19), foot + Vector2(0, buried_depth)]), Color("252c2b8c"), 2.0)
	if buried_depth == 0.0:
		_draw_moss_crown(outline[2], outline[3], outline[4], size.x)

func _draw_moss_crown(left: Vector2, crest: Vector2, right: Vector2, width: float) -> void:
	var shoulder := left.lerp(crest, 0.28)
	var end := crest.lerp(right, 0.38)
	draw_colored_polygon(PackedVector2Array([
		shoulder, crest + Vector2(0, -2), end, end + Vector2(0, 4),
		crest + Vector2(2, 8), shoulder + Vector2(0, 5),
	]), Color("3c4932"))
	draw_rect(Rect2(crest + Vector2(-4, -1), Vector2(8, 3)), Color("5d6b43"))
	if cliff_foliage != null:
		var span := clampf(width * 0.44, 14.0, 38.0)
		var base := shoulder.lerp(crest, 0.72) + Vector2(0, 2)
		draw_texture_rect(cliff_foliage, Rect2(base - Vector2(span * 0.5, span * 0.61), Vector2(span, span * 0.67)), false, Color("8e9b77"))

func _draw_watercourse() -> void:
	var upper_bank := PackedVector2Array()
	var lower_bank := PackedVector2Array()
	for x in range(440, 6901, 85):
		var y := 1118.0 + sin(x / 250.0) * 33.0 + sin(x / 710.0) * 54.0
		upper_bank.append(Vector2(x, y))
		lower_bank.append(Vector2(x, y + 160))
	lower_bank.reverse()
	var bed := upper_bank.duplicate()
	bed.append_array(lower_bank)
	draw_colored_polygon(bed, Color("345c5e"))
	draw_polyline(upper_bank, Color("5c7e78"), 9, true)
	for i in range(4, upper_bank.size() - 2):
		var from := upper_bank[i] + Vector2(-36, 35 + i % 5 * 14)
		draw_line(from, from + Vector2(30 + i % 4 * 14, 0), Color("669087"), 3)

func _draw_longhouse(at: Vector2) -> void:
	if longhouse_art != null:
		var start := at.x - 49
		_draw_ground_contact(Vector2(start + 255, at.y), 478, 16)
		for offset in [28, 61, 98, 154, 182, 216, 261, 301, 333, 366]:
			var base := Vector2(start + offset, at.y)
			draw_rect(Rect2(base - Vector2(4, 19), Vector2(9, 19)), Color("614232"))
			draw_colored_polygon(PackedVector2Array([
				base + Vector2(-13, 0), base + Vector2(-8, -7), base + Vector2(5, -9),
				base + Vector2(12, -4), base + Vector2(14, 0),
			]), Color("53483b"))
		draw_texture_rect(longhouse_art, Rect2(start, at.y - 283, 500, 348), false, Color("e6dbcb"))
		return
	draw_rect(Rect2(at + Vector2(-152, -144), Vector2(352, 86)), WOOD)
	draw_rect(Rect2(at + Vector2(-150, -133), Vector2(346, 66)), Color("70533e"))
	for x in range(-146, 195, 13):
		draw_rect(Rect2(at + Vector2(x, -132), Vector2(3, 64)), WOOD_LIGHT)
	for x in [-143, -75, 0, 69, 135, 190]:
		draw_rect(Rect2(at + Vector2(x, -71), Vector2(11, 71)), WOOD)
	draw_rect(Rect2(at + Vector2(117, -132), Vector2(57, 74)), Color("302a2a"))
	var roof := PackedVector2Array([at + Vector2(-180, -141), at + Vector2(-126, -206), at + Vector2(151, -206), at + Vector2(224, -141)])
	draw_colored_polygon(roof, Color("6c523e"))
	draw_polyline(roof, Color("9a7551"), 5)
	for x in [121, 157]:
		for step in 5:
			draw_rect(Rect2(at + Vector2(x + step * 4, -55 + step * 11), Vector2(21, 9)), WOOD_LIGHT)

func _draw_anchor(at: Vector2, near_wall: bool) -> void:
	if swing_tree != null:
		var ground := 755.0 if near_wall else 900.0
		var side := -1.0 if near_wall else 1.0
		var rect := _tree_rect(at, near_wall)
		var trunk := Vector2(rect.position.x + rect.size.x * (0.79 if near_wall else 0.21), ground)
		_draw_ground_contact(trunk, rect.size.x * 0.30, 15)
		_draw_vine(at + Vector2(0, -40), at, side)
		return
	var direction := 1.0 if near_wall else -1.0
	var base := at + Vector2(direction * 104, 187)
	var elbow := at + Vector2(direction * 98, -102)
	var branch := at + Vector2(0, -50)
	draw_polyline(PackedVector2Array([base, elbow, branch]), SHADOW, 26)
	draw_polyline(PackedVector2Array([base + Vector2(7, 0), elbow + Vector2(7, 0), branch]), WOOD, 12)
	var crown := elbow + Vector2(0, -25)
	draw_colored_polygon(PackedVector2Array([crown + Vector2(-111, 28), crown + Vector2(-66, -26), crown + Vector2(34, -50), crown + Vector2(102, -15), crown + Vector2(78, 33), crown + Vector2(-39, 50)]), Color("344943"))
	_draw_vine(branch, at, -direction)

func _tree_rect(at: Vector2, near_wall: bool) -> Rect2:
	var ground := 755.0 if near_wall else 900.0
	var height := (ground - at.y + 42.0) / 0.38
	var width := 405.0 if near_wall else (500.0 if at.x < 4000.0 else 560.0)
	var offset := 0.30 if near_wall else 0.70
	return Rect2(at.x - width * offset, ground - height * 0.93 + 6.0, width, height)

func tree_footprints() -> PackedVector2Array:
	var feet := PackedVector2Array()
	if swing_tree == null:
		return feet
	for i in rings.size():
		var near_wall := i == rings.size() - 1
		var rect := _tree_rect(rings[i], near_wall)
		feet.append(Vector2(rect.position.x + rect.size.x * (0.79 if near_wall else 0.21), 755 if near_wall else 900))
	return feet

func _draw_ground_contact(at: Vector2, width: float, height: float) -> void:
	draw_colored_polygon(PackedVector2Array([
		at + Vector2(-width * 0.5, 1), at + Vector2(-width * 0.32, -height * 0.6),
		at + Vector2(width * 0.08, -height), at + Vector2(width * 0.4, -height * 0.4),
		at + Vector2(width * 0.5, 1),
	]), Color("302c2599"))

func _draw_vine(branch: Vector2, grip: Vector2, direction: float) -> void:
	var bark := Color("443b29")
	var rind := Color("736644")
	var light := Color("9a8453")
	var along := Vector2(direction, -0.12)
	# The visible turns cross the bark diagonally and tighten toward the hanging stem.
	draw_polyline(PackedVector2Array([branch - along * 43 + Vector2(0, 1), branch - along * 27 + Vector2(0, -5), branch - along * 7 + Vector2(0, -4)]), bark, 6, true)
	for i in range(3):
		var wrap := branch - along * (25.0 - i * 10.0)
		var turn := PackedVector2Array([wrap + Vector2(-4 * direction, -7), wrap + Vector2(-5 * direction, -1), wrap + Vector2(0, 5), wrap + Vector2(6 * direction, 7)])
		draw_polyline(turn, bark, 7, true)
		draw_polyline(turn, rind, 4, true)
		draw_line(turn[0], turn[1], light, 1.5, true)
	var start := branch + Vector2(-2.0 * direction, 5)
	var stem := PackedVector2Array()
	for i in range(13):
		stem.append(start.bezier_interpolate(start + Vector2(11 * direction, 9), grip + Vector2(-8 * direction, -19), grip, i / 12.0))
	for i in range(1, 7):
		stem.append(grip.bezier_interpolate(grip + Vector2(5 * direction, 8), grip + Vector2(3 * direction, 17), grip + Vector2(-4 * direction, 23), i / 6.0))
	draw_polyline(stem, bark, 7, true)
	draw_polyline(stem, rind, 4, true)
	draw_polyline(stem.slice(1, 12), light, 1.25, true)
	for index in [6, 13, 16]:
		var at := stem[index]
		var side := direction if index != 13 else -direction
		var tip := at + Vector2(side * 12, -7)
		draw_colored_polygon(PackedVector2Array([at, at + Vector2(side * 4, -8), tip, at + Vector2(side * 9, -2)]), Color("66704b"))
		draw_line(at, tip, Color("8a8960"), 1)

func _draw_stone_gate(at: Vector2) -> void:
	if destination_gate_art != null:
		draw_texture_rect(destination_gate_art, Rect2(at.x - 170, at.y - 315, 340, 327), false, Color("dbd6cb"))
		return
	for x in [-126, 126]:
		var foot := at + Vector2(x, 0)
		draw_colored_polygon(PackedVector2Array([foot + Vector2(-36, 0), foot + Vector2(-24, -182), foot + Vector2(18, -196), foot + Vector2(36, 0)]), STONE)
		draw_line(foot + Vector2(-22, -172), foot + Vector2(-34, -6), Color("777c69"), 7)
	draw_colored_polygon(PackedVector2Array([at + Vector2(-169, -183), at + Vector2(-124, -214), at + Vector2(132, -214), at + Vector2(164, -186), at + Vector2(117, -158), at + Vector2(-118, -158)]), STONE)
	draw_line(at + Vector2(-124, -206), at + Vector2(132, -206), Color("777c69"), 6)
	draw_circle(at + Vector2(0, -174), 32, Color("71553c"))
	draw_arc(at + Vector2(0, -174), 25, 0, TAU, 16, TRIM, 3)
	draw_circle(at + Vector2(0, -174), 7, TRIM)
