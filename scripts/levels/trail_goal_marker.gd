extends Node2D
## Decorative goal marker, no trigger or collision.
const BAMBOO_ART := preload("res://scripts/levels/bamboo_art.gd")

func _draw() -> void:
	BAMBOO_ART.stake(self, Vector2.ZERO, 88.0, true)
	BAMBOO_ART.tie(self, Vector2(0, -52), 14.0)
