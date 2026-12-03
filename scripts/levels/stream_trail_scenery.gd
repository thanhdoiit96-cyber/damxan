extends "res://scripts/levels/tutorial_scenery.gd"

@export var tree_art: Texture2D
@export var fig_art: Texture2D
@export var gate_art: Texture2D
@export var house_art: Texture2D
var water_clock := 0.0
const TREE_SITES := [
	Vector3(386, 860, 420), Vector3(970, 946, 610), Vector3(1644, 946, 525),
	Vector3(2320, 850, 580), Vector3(3080, 850, 400), Vector3(3690, 850, 460),
	Vector3(4555, 860, 575), Vector3(5145, 755, 505), Vector3(5674, 789, 380),
]

func _ready() -> void:
	z_index = -3
	var palette := ShaderMaterial.new()
	palette.shader = preload("res://scripts/levels/tutorial_tree_palette.gdshader")
	for i in TREE_SITES.size():
		var site: Vector3 = TREE_SITES[i]
		var river_tree: bool = i not in [0, 6, 8]
		var width := site.z * (1.38 if river_tree else 0.84)
		var tree := Sprite2D.new()
		tree.texture = fig_art if river_tree else tree_art
		tree.centered = false
		tree.flip_h = i in [2, 4, 7]
		var root_fraction := 0.31 if river_tree else 0.24
		if tree.flip_h:
			root_fraction = 1.0 - root_fraction
		var root_height := 0.970 if river_tree else 0.923
		tree.position = Vector2(site.x - width * root_fraction, site.y - site.z * root_height + 9.0)
		tree.scale = Vector2(width, site.z) / tree.texture.get_size()
		tree.modulate = Color("cbd3bb") if i % 2 == 0 else Color("b5c2a9")
		tree.material = palette
		tree.show_behind_parent = true
		add_child(tree)

func _process(delta: float) -> void:
	water_clock = fposmod(water_clock + delta, 9.0)
	queue_redraw()

func _draw() -> void:
	_draw_stream()
	_draw_village()
	for site: Vector3 in TREE_SITES:
		var foot := Vector2(site.x, site.y)
		_draw_ground_contact(foot, site.z * 0.25, 14.0)
	draw_texture_rect(gate_art, Rect2(32, 545, 340, 327), false, Color("d9d3bf"))
	if not rings.is_empty():
		var grip := rings[0]
		_draw_vine(grip + Vector2(-34, -68), grip, 1.0)
	for at: Vector2 in [Vector2(935, 946), Vector2(1698, 946), Vector2(3860, 850), Vector2(5135, 755), Vector2(6140, 742)]:
		BAMBOO_ART.stake(self, at, 51.0, true)
	BAMBOO_ART.cloth_stake(self, Vector2(1105, 946), 78.0, sin(water_clock * 2.0) * 3.0)
	BAMBOO_ART.cloth_stake(self, Vector2(2190, 850), 72.0, sin(water_clock * 2.0 + 1.4) * 3.0)

func _draw_stream() -> void:
	draw_texture_rect(rapids_art, Rect2(1147, 931, 490, 620), false, Color("c4dad1"))
	draw_texture_rect(rapids_art, Rect2(4533, 952, 441, 640), false, Color("a5c0b6"), true)
	for x: float in [1390.0, 4740.0]:
		for i in 8:
			var y := 1085.0 + i * 42.0 + fposmod(water_clock * 12.0, 42.0)
			var center := x + sin(i * 1.41 + water_clock * 0.3) * 37.0
			var alpha := 0.33 + sin(water_clock * 1.5 + i) * 0.10
			draw_line(Vector2(center - 8.0, y), Vector2(center + 7.0, y + 2.0), Color(Color("bcdad2"), alpha), 1.0)

func _draw_village() -> void:
	var ridge := PackedVector2Array([
		Vector2(5640, 774), Vector2(5750, 708), Vector2(5838, 663),
		Vector2(5890, 605), Vector2(6096, 605), Vector2(6120, 575),
		Vector2(6350, 575), Vector2(6380, 622), Vector2(6582, 622),
		Vector2(6670, 665), Vector2(6820, 725), Vector2(6880, 934), Vector2(5640, 934),
	])
	draw_colored_polygon(ridge, Color("4b665a"))
	var uvs := PackedVector2Array()
	for point in ridge:
		uvs.append(Vector2((point.x - 5640.0) / 1240.0, (point.y - 575.0) / 360.0))
	draw_polygon(ridge, PackedColorArray([Color("979b8737")]), uvs, rock_material)
	var crest := ridge.slice(1, 11)
	draw_polyline(crest, Color("7f8c71"), 3.0)
	for site: Vector3 in [Vector3(5990, 605, 175), Vector3(6230, 575, 221), Vector3(6480, 622, 190)]:
		draw_line(Vector2(site.x - site.z * 0.39, site.y + 3.0), Vector2(site.x + site.z * 0.43, site.y + 3.0), Color("47584c"), 4.0)
		draw_texture_rect(house_art, Rect2(site.x - site.z / 2.0, site.y - site.z * 0.567, site.z, site.z * 0.70), false, Color("9aaca0"))
