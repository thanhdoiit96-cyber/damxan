@tool
extends "res://scripts/levels/tutorial_scenery.gd"

@export var tree_art: Texture2D
@export var fig_art: Texture2D
@export var gate_art: Texture2D
@export var house_art: Texture2D
@export var bridge_stream := Rect2(1147, 931, 490, 620)
@export var ravine_stream := Rect2(4533, 952, 441, 640)
@export var entry_gate := Rect2(32, 545, 340, 327)
@export var village_houses := PackedVector3Array([Vector3(5990, 605, 175), Vector3(6230, 575, 221), Vector3(6480, 622, 190)])
var water_clock := 0.0
var layout: TraversalLayout
@export var tree_sites: Array[Vector3] = [
	Vector3(386, 860, 420), Vector3(970, 946, 650), Vector3(1850, 877, 620),
	Vector3(2320, 850, 480), Vector3(3080, 850, 400), Vector3(3690, 850, 460),
	Vector3(4555, 860, 575), Vector3(5145, 755, 505), Vector3(5674, 789, 380),
]

func build_trees(course: TraversalLayout) -> void:
	layout = course
	z_index = -3
	if has_node("Trees"):
		return
	for child in get_children():
		if child is Sprite2D and child.owner == null:
			remove_child(child)
			child.queue_free()
	var palette := ShaderMaterial.new()
	palette.shader = preload("res://scripts/levels/tutorial_tree_palette.gdshader")
	for i in tree_sites.size():
		var site: Vector3 = tree_sites[i]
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
		var ground := layout.surface_y(Vector2(site.x, site.y))
		tree.position = Vector2(site.x - width * root_fraction, ground - site.z * root_height + 9.0)
		tree.scale = Vector2(width, site.z) / tree.texture.get_size()
		tree.modulate = Color("cbd3bb") if i % 2 == 0 else Color("b5c2a9")
		tree.material = palette
		tree.show_behind_parent = true
		add_child(tree)

func _process(delta: float) -> void:
	if Engine.is_editor_hint():
		return
	water_clock = fposmod(water_clock + delta, 9.0)
	queue_redraw()

func _draw() -> void:
	if layout == null:
		return
	_draw_stream()
	_draw_village()
	if has_node("Trees"):
		for tree in $Trees.get_children():
			if tree is Sprite2D and tree.texture != null and tree.visible:
				_draw_ground_contact(to_local(tree.global_position), tree.texture.get_height() * tree.scale.y * 0.25, 14.0)
	else:
		for site: Vector3 in tree_sites:
			var foot := Vector2(site.x, layout.surface_y(Vector2(site.x, site.y)))
			_draw_ground_contact(foot, site.z * 0.25, 14.0)
	draw_texture_rect(gate_art, entry_gate, false, Color("d9d3bf"))
	if not rings.is_empty():
		var grip := rings[0]
		var branch := grip + Vector2(0, -29)
		var tree := get_node_or_null("Trees/SwingTree") as Sprite2D
		if tree != null and tree.texture != null:
			branch = to_local(tree.to_global(tree.offset + tree.texture.get_size() * Vector2(0.6706, 0.5352)))
		_draw_vine(branch, grip, 1.0)

func _draw_stream() -> void:
	draw_texture_rect(rapids_art, bridge_stream, false, Color("c4dad1"))
	draw_texture_rect(rapids_art, ravine_stream, false, Color("a5c0b6"), true)
	for water: Rect2 in [bridge_stream, ravine_stream]:
		var x: float = water.get_center().x
		for i in 8:
			var y := water.position.y + water.size.y * 0.23 + i * 42.0 + fposmod(water_clock * 12.0, 42.0)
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
	for site: Vector3 in village_houses:
		draw_line(Vector2(site.x - site.z * 0.39, site.y + 3.0), Vector2(site.x + site.z * 0.43, site.y + 3.0), Color("47584c"), 4.0)
		draw_texture_rect(house_art, Rect2(site.x - site.z / 2.0, site.y - site.z * 0.567, site.z, site.z * 0.70), false, Color("9aaca0"))
