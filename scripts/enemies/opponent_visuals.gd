extends Node2D
## Original vector puppet. Reads simulation state; never drives combat or collision.
@onready var actor: CharacterBody2D = get_parent()
var clock: float = 0.0
var pose: StringName = &"PATROL"
var role: StringName = &"guard"

func _ready() -> void:
	role = &"boss" if actor is SandboxBoss else (&"brute" if actor.get_node("Health").max_health > 100 else &"guard")
	actor.get_node("Body").hide()
	refresh()

func _process(delta: float) -> void:
	clock += delta
	refresh()

func refresh() -> void:
	pose = StringName(SandboxBoss.State.keys()[actor.state] if actor is SandboxBoss else SandboxGuard.State.keys()[actor.state])
	scale = Vector2(actor.facing, 1)
	if actor is SandboxBoss and actor.config.encounter_role == &"trail_beast":
		scale *= Vector2(1.4, 1.65)
	queue_redraw()

func _draw() -> void:
	if (actor is SandboxGuard and actor.config.role == &"beast") or (actor is SandboxBoss and actor.config.encounter_role == &"trail_beast"):
		_draw_beast()
		return
	var heavy: bool = role != &"guard"
	var boss: bool = role == &"boss"
	var armor: Color = Color("637f78") if not heavy else (Color("96694b") if not boss else Color("775c94"))
	if actor is SandboxGuard and actor.config.role == &"forest":
		armor = Color("66684c")
	var trim := Color("e6c58c")
	var ink := Color("202c34")
	var h: float = 82 if boss else (70 if heavy else 60)
	var w: float = 23 if heavy else 16
	var stride: float = sin(clock * 12) * 7 if absf(actor.velocity.x) > 5 else 0.0
	var bob: float = absf(stride) * 0.3 + sin(clock * 2.5) * 0.7
	var lean: float = -7 if pose == &"TELEGRAPH" else (10 if pose == &"ATTACK" else 0)
	if pose == &"STAGGER":
		lean = -10
	if pose == &"DEAD":
		draw_ellipse_shadow(32)
		draw_style_box(_plate(armor.darkened(0.4)), Rect2(-30, -15, 56, 13))
		draw_circle(Vector2(30, -10), 9, ink)
		return
	draw_ellipse_shadow(w + 9)
	# Boots and separated legs make movement direction readable.
	for side in [-1.0, 1.0]:
		var foot := Vector2(side * 10 + stride * side, -3)
		draw_line(Vector2(side * 8, -25), foot, ink, 10)
		draw_line(foot + Vector2(-5, 0), foot + Vector2(8, 0), trim.darkened(0.45), 7)
	var chest := Vector2(lean, -h * 0.58 - bob)
	draw_style_box(_plate(ink), Rect2(chest - Vector2(w + 3, 18), Vector2((w + 3) * 2, 38)))
	draw_style_box(_plate(armor), Rect2(chest - Vector2(w, 17), Vector2(w * 2, 32)))
	draw_line(chest + Vector2(0, -16), chest + Vector2(0, 15), trim, 3)
	draw_line(chest + Vector2(-w, 12), chest + Vector2(w, 12), ink, 6)
	var head := Vector2(lean, -h - bob + 9)
	draw_circle(head, 12 if heavy else 10, ink)
	draw_arc(head, 10 if heavy else 8, PI, TAU, 12, armor.lightened(0.2), 7)
	draw_line(head + Vector2(1, 0), head + Vector2(10, 0), trim, 3)
	if boss:
		for side in [-1.0, 1.0]:
			draw_polyline(PackedVector2Array([head + Vector2(side * 9, -5), head + Vector2(side * 20, -18), head + Vector2(side * 17, -2)]), trim, 4)
	elif actor is SandboxGuard and actor.config.role == &"forest":
		draw_polyline(PackedVector2Array([head + Vector2(-13, -19), head + Vector2(-6, -7), head + Vector2(7, -22)]), Color("a6a066"), 4)
	var hand := chest + Vector2(w + 9, 9)
	var tip := hand + Vector2(9, -42)
	if pose == &"TELEGRAPH":
		hand = chest + Vector2(-w - 6, -13)
		tip = hand + Vector2(-22, -34)
	elif pose == &"ATTACK":
		hand = chest + Vector2(w + 13, 5)
		tip = hand + Vector2(38, 6)
	elif pose == &"RECOVER" or pose == &"STAGGER":
		tip = hand + Vector2(17, 29)
	draw_line(chest + Vector2(5, -8), hand, ink, 11)
	draw_circle(hand, 5, trim)
	draw_line(hand, tip, trim.darkened(0.3), 5)
	if actor is SandboxGuard and actor.config.role == &"ranged":
		draw_arc(hand, 22, -1.18, 1.18, 14, trim, 4)
		draw_line(hand + Vector2(8, -20), hand + Vector2(8, 20), Color("e1d5ac"), 1)
	elif actor is SandboxGuard and actor.config.role == &"shield":
		draw_style_box(_plate(armor.darkened(0.32)), Rect2(chest + Vector2(7, -7), Vector2(27, 33)))
		draw_line(chest + Vector2(20, -3), chest + Vector2(20, 22), trim, 3)
	elif heavy:
		draw_style_box(_plate(armor.lightened(0.3)), Rect2(tip - Vector2(12, 9), Vector2(24, 18)))
	else:
		draw_line(hand.lerp(tip, 0.3), tip, Color("c7ddd8"), 7)
		draw_line(hand + Vector2(-7, -4), hand + Vector2(9, -4), trim, 4)
	if pose == &"TELEGRAPH":
		# Static geometry remains visible with reduced effects enabled.
		draw_polyline(PackedVector2Array([Vector2(28, -24), Vector2(38, -18), Vector2(28, -12)]), Color("ffd879"), 4)
	if pose == &"TRANSITION":
		draw_arc(chest, 40, PI, TAU, 24, Color("addded"), 3)
	if boss and actor.phase_number == 2:
		draw_circle(chest + Vector2(0, -6), 5, Color("f5b568"))

func _draw_beast() -> void:
	var fur := Color("6d493b")
	var ink := Color("29242a")
	draw_ellipse_shadow(37)
	if pose == &"DEAD":
		draw_style_box(_plate(ink), Rect2(-31, -15, 62, 13))
		return
	var lowered := 7.0 if pose == &"TELEGRAPH" else 0.0
	var back := Vector2(-5, -30 + lowered)
	var head := Vector2(29, -20 + lowered)
	var stride := sin(clock * 16.0) * 8.0 if absf(actor.velocity.x) > 5.0 else 0.0
	for x in [-25, -12, 8, 19]:
		draw_line(Vector2(x, back.y), Vector2(x + stride * signf(x), -2), ink, 6)
	draw_style_box(_plate(fur), Rect2(back - Vector2(30, 11), Vector2(58, 24)))
	draw_style_box(_plate(fur.darkened(0.22)), Rect2(head - Vector2(12, 9), Vector2(27, 17)))
	draw_line(head + Vector2(10, 7), head + Vector2(18, 2), Color("e4c09a"), 3)
	draw_circle(head + Vector2(1, -4), 2, Color("ecc383"))

func _plate(color: Color) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = color
	style.corner_radius_top_left = 4
	style.corner_radius_top_right = 4
	return style

func draw_ellipse_shadow(width: float) -> void:
	draw_set_transform(Vector2.ZERO, 0, Vector2(1, 0.2))
	draw_circle(Vector2.ZERO, width, Color(0.02, 0.04, 0.06, 0.4))
	draw_set_transform(Vector2.ZERO)
