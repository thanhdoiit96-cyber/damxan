@tool
extends Node2D

const HARDWOOD := preload("res://assets/levels/shared/forked-hardwood.png")
const BAMBOO := preload("res://assets/levels/shared/bamboo-clump.png")
const PALETTE := preload("res://scripts/levels/tutorial_tree_palette.gdshader")

@export var rock: Texture2D
@export var hardwood_sites := PackedVector2Array()
@export var bamboo_sites := PackedVector2Array()
var left_edge: Vector2
var right_edge: Vector2

func set_banks(banks: Array[Rect2], layout: TraversalLayout = null) -> void:
	if banks.is_empty():
		return
	for child in get_children():
		if child is Sprite2D and child.owner == null:
			remove_child(child)
			child.queue_free()
	texture_repeat = CanvasItem.TEXTURE_REPEAT_ENABLED
	var left_bank := banks[0]
	var right_bank := left_bank
	for bank in banks:
		if bank.size.y >= 150.0:
			if bank.position.x < left_bank.position.x:
				left_bank = bank
			if bank.end.x > right_bank.end.x:
				right_bank = bank
	left_edge = left_bank.position
	right_edge = Vector2(right_bank.end.x, right_bank.position.y)
	var palette := ShaderMaterial.new()
	palette.shader = PALETTE
	if not has_node("Plants"):
		_add_plants(banks, hardwood_sites, HARDWOOD, 0.936, palette, layout)
		_add_plants(banks, bamboo_sites, BAMBOO, 0.959, palette, layout)
	queue_redraw()

func _add_plants(banks: Array[Rect2], sites: PackedVector2Array, art: Texture2D, foot_fraction: float, palette: ShaderMaterial, layout: TraversalLayout) -> void:
	for i in sites.size():
		var site := sites[i]
		for bank in banks:
			if bank.size.y < 150.0 or site.x < bank.position.x or site.x >= bank.end.x:
				continue
			var height := site.y
			var width := height * art.get_width() / art.get_height()
			var tree := Sprite2D.new()
			tree.texture = art
			tree.centered = false
			tree.flip_h = i % 2 == 1
			var ground := layout.surface_y(Vector2(site.x, bank.position.y)) if layout != null else bank.position.y
			tree.position = Vector2(site.x - width * 0.5, ground - height * foot_fraction + 8.0)
			tree.scale = Vector2(width, height) / art.get_size()
			tree.modulate = Color("bbcbb1") if i % 3 == 0 else Color("a4b69f")
			tree.material = palette
			add_child(tree)
			break

func _draw() -> void:
	if rock == null or left_edge == right_edge:
		return
	_draw_end_wall(left_edge, 1.0)
	_draw_end_wall(right_edge, -1.0)

func _draw_end_wall(foot: Vector2, inside: float) -> void:
	var face := PackedVector2Array([
		Vector2(-1850, -710), Vector2(-164, -695), Vector2(-110, -640),
		Vector2(-65, -558), Vector2(-51, -476), Vector2(-7, -430), Vector2(-23, -346),
		Vector2(11, -282), Vector2(-4, -235), Vector2(25, -162), Vector2(13, -103),
		Vector2(36, -56), Vector2(15, -6), Vector2(33, 100), Vector2(65, 980),
		Vector2(-1850, 980),
	])
	var outline := PackedVector2Array()
	var uvs := PackedVector2Array()
	for point in face:
		outline.append(foot + Vector2(point.x * inside, point.y))
		uvs.append(Vector2((point.x + 340.0) / 340.0, (point.y + 710.0) / 275.0))
	draw_colored_polygon(outline, Color("333a35"))
	draw_polygon(outline, PackedColorArray([Color("817f69")]), uvs, rock)
	draw_polyline(outline.slice(3, 13), Color("787e5c"), 4.0)
	for index in [4, 6, 8, 10, 12]:
		var ledge := outline[index]
		draw_line(ledge - Vector2(26.0 * inside, 2), ledge, Color("5b6d49"), 7.0)
		draw_line(ledge - Vector2(19.0 * inside, 5), ledge - Vector2(4.0 * inside, 2), Color("87916a"), 2.0)
