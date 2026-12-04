@tool
extends Node2D
## Decorative goal marker, no trigger or collision.
const BAMBOO_ART := preload("res://scripts/levels/bamboo_art.gd")

@export var show_in_game := true
@export_range(20.0, 180.0, 1.0) var height := 88.0:
	set(value):
		height = value
		queue_redraw()

func _draw() -> void:
	BAMBOO_ART.stake(self, Vector2.ZERO, height, true)
	BAMBOO_ART.tie(self, Vector2(0, 36.0 - height), 14.0)
