extends Node2D

var kind: StringName = &"jump"
var reduced: bool = false
var elapsed: float = 0.0
var lifetime: float = 0.35

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_PAUSABLE
	z_index = 8

func _process(delta: float) -> void:
	elapsed += delta
	if elapsed >= lifetime:
		queue_free()
	else:
		queue_redraw()

func _draw() -> void:
	var progress: float = elapsed / lifetime
	var alpha: float = (1.0 - progress) * (0.35 if reduced else 0.75)
	var tint := Color(0.45, 0.9, 0.83, alpha) if kind == &"air_jump" else Color(0.85, 0.73, 0.48, alpha)
	if kind == &"air_jump":
		draw_arc(Vector2.ZERO, 10 + progress * 24, 0, TAU, 24, tint, 2)
	for i in range(6):
		var direction := Vector2.from_angle(float(i) * TAU / 6.0 - PI / 2)
		var point: Vector2 = direction * (6 + progress * 22) + Vector2(0, progress * progress * 18)
		draw_line(point, point - direction * 4, tint, 2)
