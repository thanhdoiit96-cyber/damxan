@tool
class_name TraversalLayout
extends Resource

@export var entry_position: Vector2 = Vector2(3450, 900)
@export var platforms: Array[Rect2] = []
## Interior top-edge points in local coordinates, keyed by the platform's world X.
@export var bank_profiles: Dictionary[int, PackedVector2Array] = {}
@export var swing_points: PackedVector2Array = []
## Maps a swing point index to the platform whose near lip can be grabbed.
@export var swing_exit_platforms: Dictionary[int, int] = {}
@export var checkpoints: Dictionary = {}
@export var finish_region: Rect2 = Rect2(6380, 856, 420, 8)
@export var left_limit: int = 0
@export var right_limit: int = 6800
@export var bottom_limit: int = 1450
@export var fall_stop_y := 1045.0

static func bank_top(profile: PackedVector2Array, width: float) -> PackedVector2Array:
	var points := PackedVector2Array([Vector2.ZERO])
	points.append_array(profile)
	points.append(Vector2(width, 0))
	return points

func surface_y(at: Vector2) -> float:
	for bank in platforms:
		if not bank_profiles.has(int(bank.position.x)) or not is_equal_approx(bank.position.y, at.y):
			continue
		if at.x < bank.position.x or at.x >= bank.end.x:
			continue
		var top := bank_top(bank_profiles[int(bank.position.x)], bank.size.x)
		var x := at.x - bank.position.x
		for i in range(1, top.size()):
			if x <= top[i].x:
				return bank.position.y + lerpf(top[i - 1].y, top[i].y, inverse_lerp(top[i - 1].x, top[i].x, x))
	return at.y
