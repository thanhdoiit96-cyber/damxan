extends Node2D

const FADE_SECONDS := 0.11
var combat: MeleeCombat
var reduced := false

func _draw() -> void:
	if combat.phase not in [MeleeCombat.Phase.ACTIVE, MeleeCombat.Phase.RECOVERY]:
		return
	var since_start := combat.elapsed - combat.attack.startup_s
	var active := combat.attack.active_s
	var fade := clampf(1.0 - maxf(0.0, since_start - active) / FADE_SECONDS, 0.0, 1.0)
	if fade <= 0.0:
		return
	var t := clampf(since_start / maxf(active, 0.001), 0.0, 1.0)
	var strength := fade * (0.55 if reduced else 0.92)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2(combat.direction, 1.0))
	match combat.combo_index:
		1: _draw_slash(Vector2(16, -37), Vector2(60, 34), 0.92, -1.16, t, strength, 9.0)
		2: _draw_slash(Vector2(17, -36), Vector2(66, 42), -1.15, 0.73, t, strength, 12.0)
		_: _draw_thrust(t, strength)
	draw_set_transform(Vector2.ZERO)

func _draw_thrust(t: float, strength: float) -> void:
	var y := -42.0
	var tip := lerpf(55.0, 83.0, t)
	draw_colored_polygon(PackedVector2Array([
		Vector2(25, y), Vector2(tip - 19, y - 5), Vector2(tip, y - 1),
		Vector2(tip - 24, y + 5),
	]), Color("c9824b", strength * 0.62))
	draw_line(Vector2(39, y), Vector2(tip, y - 1), Color("fff0c9", strength), 3.0)
	draw_line(Vector2(53, y + 6), Vector2(tip - 9, y + 4), Color("e9b27c", strength * 0.65), 2.0)

func _draw_slash(center: Vector2, radius: Vector2, start: float, end: float, t: float, strength: float, width: float) -> void:
	var head := lerpf(start, end, 0.35 + t * 0.65)
	var tail := lerpf(start, end, t * 0.23)
	var edge := PackedVector2Array()
	var inner := PackedVector2Array()
	for i in range(9):
		var u := i / 8.0
		var normal := Vector2.from_angle(lerpf(tail, head, u))
		edge.append(center + normal * radius)
		var taper := width * sin(u * PI * 0.86)
		inner.append(center + normal * (radius - Vector2.ONE * taper))
	var ribbon := edge.duplicate()
	inner.remove_at(0)
	inner.reverse()
	ribbon.append_array(inner)
	draw_colored_polygon(ribbon, Color("d68c51", strength * 0.70))
	draw_polyline(edge.slice(2), Color("fff2ce", strength), 2.5)
