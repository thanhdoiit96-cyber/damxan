extends Node2D

var kind: StringName = &"jump"
var reduced: bool = false
var elapsed: float = 0.0
var lifetime: float = 0.35
var contact_power := 1.0
var contact_direction := 0.0
var contact_seed := 0

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_PAUSABLE
	z_index = -1 if kind.begins_with("ground_") else 8

func _process(delta: float) -> void:
	elapsed += delta
	if elapsed >= lifetime:
		queue_free()
	else:
		queue_redraw()

func _draw() -> void:
	var progress: float = elapsed / lifetime
	if kind.begins_with("ground_"):
		_draw_ground_contact(progress)
		return
	var alpha: float = (1.0 - progress) * (0.35 if reduced else 0.75)
	var tint := Color(0.45, 0.9, 0.83, alpha) if kind == &"air_jump" else Color(0.85, 0.73, 0.48, alpha)
	if kind == &"air_jump":
		draw_arc(Vector2.ZERO, 10 + progress * 24, 0, TAU, 24, tint, 2)
	for i in range(6):
		var direction := Vector2.from_angle(float(i) * TAU / 6.0 - PI / 2)
		var point: Vector2 = direction * (6 + progress * 22) + Vector2(0, progress * progress * 18)
		draw_line(point, point - direction * 4, tint, 2)

func _draw_ground_contact(progress: float) -> void:
	var spread := 1.0 - pow(1.0 - progress, 2.0)
	var power := sqrt(contact_power)
	var wide := kind == &"ground_land" or kind == &"ground_push"
	var strong_contact := contact_power >= 1.0
	var visibility_scale := 1.20 if strong_contact else 1.08
	var alpha := (1.0 - smoothstep(0.20, 1.0, progress)) * (0.28 if reduced else (0.69 if strong_contact else 0.56))
	var count := clampi(roundi(3.0 + contact_power), 3, 7)
	var bias := contact_direction * (0.38 if kind == &"ground_land" else 0.76)
	var runway := (30.0 if wide else 19.0) * power * visibility_scale
	for i in count:
		var lane := lerpf(-0.55, 0.65, float(i) / (count - 1))
		var grain := float(posmod(contact_seed + i * 11, 17)) / 16.0
		var x := (lane - bias * spread) * (6.0 + runway * spread)
		var lift := grain * (4.0 if wide else 2.5) * power
		var y := -1.0 - lift * sin(progress * PI * 0.83)
		var size := Vector2(3.5 + grain * 3.5 + spread * 2.0, 1.5 + grain * 2.0 + spread) * power * visibility_scale
		var point := Vector2(roundf(x), roundf(y))
		var tint := Color("7b6552").lerp(Color("c1a580"), grain * 0.65)
		_draw_dust_clump(point, size, Color(tint, alpha * (0.72 + grain * 0.24)))
	if contact_power > 1.8 and wide and not reduced and progress < 0.7:
		for i in range(2):
			var side := -1.0 if i == 0 else 1.0
			var pebble := Vector2((side - bias) * (7.0 + progress * 31.0) * power, -sin(progress / 0.7 * PI) * (4.0 + i * 2.0) * power)
			draw_rect(Rect2(pebble.round(), Vector2(3, 2)), Color(Color("776252"), alpha))

func _draw_dust_clump(at: Vector2, size: Vector2, tint: Color) -> void:
	draw_colored_polygon(PackedVector2Array([
		at + Vector2(-0.9, 0) * size, at + Vector2(-0.84, -0.34) * size,
		at + Vector2(-0.51, -0.46) * size, at + Vector2(-0.31, -0.91) * size,
		at + Vector2(0.13, -1.0) * size, at + Vector2(0.37, -0.68) * size,
		at + Vector2(0.67, -0.61) * size, at + Vector2(0.92, -0.31) * size,
		at + Vector2(0.87, 0) * size,
	]), tint)
