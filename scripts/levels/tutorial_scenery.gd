extends Node2D

var rings: PackedVector2Array
const WOOD := Color("4a3832")
const WOOD_LIGHT := Color("786050")
const STONE := Color("48514e")
const SHADOW := Color("2d3b3c")
const CLOTH := Color("9c5145")
const TRIM := Color("cea374")

func _ready() -> void:
	z_index = -3

func _draw() -> void:
	# Course landmarks sit behind actors and have no collision.
	_draw_watercourse()
	_draw_trail_shelter(Vector2(106, 900))
	for x in [245, 962, 1180, 2190, 2330, 3250, 3660, 4080, 4540, 4900, 5320, 5930]:
		_draw_stake(Vector2(x, 860 if x >= 4880 else 900))
	for at in [Vector2(2435, 900), Vector2(2740, 900), Vector2(3170, 900)]:
		_draw_banner(at)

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

func _draw_stake(at: Vector2) -> void:
	draw_rect(Rect2(at + Vector2(-4, -44), Vector2(8, 44)), WOOD)
	draw_rect(Rect2(at + Vector2(-5, -34), Vector2(10, 4)), TRIM)
	for i in rings.size():
		_draw_anchor(rings[i], i == rings.size() - 1)
	for at in [Vector2(3850, 1030), Vector2(4730, 1010), Vector2(5570, 1040)]:
		draw_colored_polygon(PackedVector2Array([at + Vector2(-95, 420), at, at + Vector2(69, 16), at + Vector2(125, 420)]), SHADOW)
		draw_polyline(PackedVector2Array([at, at + Vector2(24, 46), at + Vector2(38, 104)]), STONE, 5)
	_draw_stone_gate(Vector2(6200, 860))
	for at in [Vector2(6490, 860), Vector2(6700, 860)]:
		_draw_banner(at)

func _draw_trail_shelter(at: Vector2) -> void:
	draw_rect(Rect2(at + Vector2(-100, -106), Vector2(174, 106)), WOOD)
	draw_rect(Rect2(at + Vector2(-81, -85), Vector2(132, 80)), Color("5f4b3d"))
	draw_rect(Rect2(at + Vector2(16, -88), Vector2(36, 88)), Color("302a2a"))
	for x in range(-80, 16, 12):
		draw_rect(Rect2(at + Vector2(x, -83), Vector2(3, 78)), WOOD_LIGHT)
	draw_colored_polygon(PackedVector2Array([at + Vector2(-124, -96), at + Vector2(-66, -154), at + Vector2(31, -154), at + Vector2(101, -96)]), Color("6c523e"))
	draw_polyline(PackedVector2Array([at + Vector2(-124, -96), at + Vector2(-66, -154), at + Vector2(31, -154), at + Vector2(101, -96)]), Color("9a7551"), 5)

func _draw_banner(at: Vector2) -> void:
	draw_rect(Rect2(at + Vector2(-7, -164), Vector2(14, 164)), WOOD)
	draw_rect(Rect2(at + Vector2(-5, -164), Vector2(4, 158)), WOOD_LIGHT)
	draw_rect(Rect2(at + Vector2(-24, -158), Vector2(86, 7)), WOOD_LIGHT)
	draw_colored_polygon(PackedVector2Array([at + Vector2(2, -151), at + Vector2(54, -151), at + Vector2(54, -74), at + Vector2(28, -86), at + Vector2(2, -74)]), CLOTH)
	for y in [-143, -102]:
		draw_rect(Rect2(at + Vector2(2, y), Vector2(52, 4)), TRIM)
	var center := at + Vector2(28, -121)
	draw_colored_polygon(PackedVector2Array([center + Vector2(-11, 0), center + Vector2(0, -10), center + Vector2(11, 0), center + Vector2(0, 10)]), TRIM)

func _draw_anchor(at: Vector2, near_wall: bool) -> void:
	var direction := 1.0 if near_wall else -1.0
	var base := at + Vector2(direction * 104, 187)
	var elbow := at + Vector2(direction * 98, -102)
	var branch := at + Vector2(0, -50)
	draw_polyline(PackedVector2Array([base, elbow, branch]), SHADOW, 26)
	draw_polyline(PackedVector2Array([base + Vector2(7, 0), elbow + Vector2(7, 0), branch]), WOOD, 12)
	var crown := elbow + Vector2(0, -25)
	draw_colored_polygon(PackedVector2Array([crown + Vector2(-111, 28), crown + Vector2(-66, -26), crown + Vector2(34, -50), crown + Vector2(102, -15), crown + Vector2(78, 33), crown + Vector2(-39, 50)]), Color("344943"))
	draw_line(branch, at + Vector2(0, -14), TRIM, 4)

func _draw_stone_gate(at: Vector2) -> void:
	for x in [-126, 126]:
		var foot := at + Vector2(x, 0)
		draw_colored_polygon(PackedVector2Array([foot + Vector2(-36, 0), foot + Vector2(-24, -182), foot + Vector2(18, -196), foot + Vector2(36, 0)]), STONE)
		draw_line(foot + Vector2(-22, -172), foot + Vector2(-34, -6), Color("777c69"), 7)
	draw_colored_polygon(PackedVector2Array([at + Vector2(-169, -183), at + Vector2(-124, -214), at + Vector2(132, -214), at + Vector2(164, -186), at + Vector2(117, -158), at + Vector2(-118, -158)]), STONE)
	draw_line(at + Vector2(-124, -206), at + Vector2(132, -206), Color("777c69"), 6)
	draw_circle(at + Vector2(0, -174), 32, Color("71553c"))
	draw_arc(at + Vector2(0, -174), 25, 0, TAU, 16, TRIM, 3)
	draw_circle(at + Vector2(0, -174), 7, TRIM)
