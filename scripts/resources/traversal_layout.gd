class_name TraversalLayout
extends Resource

@export var entry_position: Vector2 = Vector2(3450, 900)
@export var platforms: Array[Rect2] = []
@export var swing_points: PackedVector2Array = []
## Maps a swing point index to the platform whose near lip can be grabbed.
@export var swing_exit_platforms: Dictionary[int, int] = {}
@export var checkpoints: Dictionary = {}
@export var finish_region: Rect2 = Rect2(6380, 856, 420, 8)
@export var right_limit: int = 6800
@export var bottom_limit: int = 1450
