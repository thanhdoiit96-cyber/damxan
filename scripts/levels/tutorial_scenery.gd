@tool
extends Node2D

const BAMBOO_ART := preload("res://scripts/levels/bamboo_art.gd")
const DETAIL := preload("res://scripts/levels/scenery_detail.gd")
const VINE := preload("res://scripts/levels/scenery_vine.gd")

var rings: PackedVector2Array
var banks: Array[Rect2] = []
@export var rock_material: Texture2D
@export var rapids_art: Texture2D

func tree_footprints() -> PackedVector2Array:
	var feet := PackedVector2Array()
	var trees := get_node_or_null("SwingTrees")
	if trees == null:
		return feet
	for tree in trees.get_children():
		if tree is Sprite2D and tree.texture != null:
			var rect: Rect2 = tree.get_rect()
			var root := rect.position + rect.size * Vector2(0.79 if tree.flip_h else 0.21, 0.923)
			feet.append(to_local(tree.to_global(root)) - Vector2(0, 9))
	return feet

func _draw_ground_contact(at: Vector2, width: float, height: float) -> void:
	DETAIL.draw_ground_contact(self, at, width, height)

func _draw_vine(branch: Vector2, grip: Vector2, direction: float) -> void:
	VINE.draw_vine(self, branch, grip, direction)
