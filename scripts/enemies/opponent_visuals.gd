extends Node2D
## Original vector puppet. Reads simulation state; never drives combat or collision.
const TUTORIAL_FRAMES := preload("res://scripts/enemies/tutorial_pose_frames.gd")
const DEFEAT_HOLD := 0.48
const PARRY_READ_TIME := 0.30
@onready var actor: CharacterBody2D = get_parent()
var clock: float = 0.0
var pose: StringName = &"PATROL"
var role: StringName = &"guard"
var tutorial_subject := -1
var tutorial_clock := 0.0
var tutorial_walking := false
var pose_time := 0.0
var parry_recoil := false
var enraged := false
var rage_cue_left := 0.0
@onready var default_attack_shape: bool = actor.get_node("Combat").show_attack_shape

func use_tutorial_art(subject: int) -> void:
	tutorial_subject = subject
	tutorial_clock = 0.0
	tutorial_walking = false
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST if subject >= 0 else CanvasItem.TEXTURE_FILTER_PARENT_NODE
	actor.combat.show_attack_shape = default_attack_shape and subject < 0
	refresh()

func _ready() -> void:
	role = &"boss" if actor is SandboxBoss else (&"brute" if actor.get_node("Health").max_health > 100 else &"guard")
	actor.get_node("Body").hide()
	refresh()

func _process(delta: float) -> void:
	clock += delta
	pose_time += delta
	rage_cue_left = maxf(0.0, rage_cue_left - delta)
	var now_enraged: bool = actor.is_enraged()
	if now_enraged and not enraged:
		rage_cue_left = 0.65
	elif not now_enraged:
		rage_cue_left = 0.0
	enraged = now_enraged
	if tutorial_subject >= 0:
		var moving := absf(actor.velocity.x) > 5.0 and pose in [&"PATROL", &"CHASE", &"RETURN"]
		if moving != tutorial_walking:
			tutorial_clock = 0.0
			tutorial_walking = moving
		tutorial_clock += delta * (1.2 if moving and enraged else 1.0)
	refresh()

func refresh() -> void:
	var next_pose := StringName(SandboxBoss.State.keys()[actor.state] if actor is SandboxBoss else SandboxGuard.State.keys()[actor.state])
	if next_pose != pose:
		pose = next_pose
		pose_time = 0.0
		if pose != &"STAGGER":
			parry_recoil = false
	scale = Vector2(actor.facing, 1)
	if tutorial_subject < 0 and actor is SandboxBoss and actor.config.encounter_role == &"trail_beast":
		scale *= Vector2(1.4, 1.65)
	queue_redraw()

func mark_parried() -> void:
	refresh()
	pose_time = 0.0
	parry_recoil = true

func showing_parry_recoil() -> bool:
	return tutorial_subject >= 0 and pose == &"STAGGER" and parry_recoil and pose_time < PARRY_READ_TIME

func defeat_pose_settled() -> bool:
	return tutorial_subject < 0 or (pose == &"DEAD" and pose_time >= DEFEAT_HOLD)

func _draw() -> void:
	if tutorial_subject >= 0:
		_draw_tutorial_actor()
		_draw_battle_wear([0.0, 80.0, 48.0, 112.0][tutorial_subject])
		return
	if (actor is SandboxGuard and actor.config.role == &"beast") or (actor is SandboxBoss and actor.config.encounter_role == &"trail_beast"):
		_draw_beast()
		_draw_battle_wear(42.0)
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
	_draw_battle_wear(h)

func _draw_tutorial_actor() -> void:
	var height: float = [0.0, 80.0, 48.0, 112.0][tutorial_subject]
	var walking := tutorial_walking and pose in [&"PATROL", &"CHASE", &"RETURN"]
	var frame := TUTORIAL_FRAMES.frame_index(tutorial_subject, walking, tutorial_clock)
	var ranged: bool = actor is SandboxGuard and actor.config.projectile_speed > 0.0
	var attack_row := 1 if ranged else (0 if tutorial_subject == 1 else tutorial_subject)
	var sweep: bool = actor is SandboxBoss and actor.pattern != null and actor.pattern.lunge_speed <= 0.0
	match pose:
		&"TELEGRAPH":
			TUTORIAL_FRAMES.draw_attack(self, attack_row, 0, height)
			_draw_attack_warning(height, ranged, sweep)
			return
		&"ATTACK":
			var attack_frame := 0
			if actor.combat.phase == MeleeCombat.Phase.STARTUP:
				_draw_attack_warning(height, ranged, sweep, true)
			elif actor.combat.phase == MeleeCombat.Phase.ACTIVE:
				attack_frame = 2 if sweep else 1
				_draw_active_edge(height, sweep)
			elif actor.combat.phase == MeleeCombat.Phase.RECOVERY:
				attack_frame = 2 if not sweep else 0
			TUTORIAL_FRAMES.draw_attack(self, attack_row, attack_frame, height)
			return
		&"RECOVER":
			var recovery_time: float = actor.recovery_duration()
			var since: float = recovery_time - actor.timer
			if ranged or since < 0.16:
				TUTORIAL_FRAMES.draw_attack(self, attack_row, 1 if ranged and since < 0.12 else 2, height)
				return
		&"STAGGER":
			if parry_recoil:
				var recoil := lerpf(7.0, 0.0, clampf(pose_time / 0.18, 0.0, 1.0))
				draw_set_transform(Vector2(-recoil, 0))
				TUTORIAL_FRAMES.draw_reaction(self, attack_row, 0, height)
				draw_set_transform(Vector2.ZERO)
				_draw_parry_cue(height, pose_time)
				return
			draw_set_transform(Vector2(-3, 0), -0.06)
		&"DEAD":
			TUTORIAL_FRAMES.draw_reaction(self, attack_row, 1 if pose_time < 0.20 else 2, height)
			return
	if ranged:
		TUTORIAL_FRAMES.draw_attack(self, attack_row, 2, height)
	else:
		TUTORIAL_FRAMES.draw_pose(self, tutorial_subject, frame, height)
	draw_set_transform(Vector2.ZERO)
	if pose == &"TRANSITION":
		draw_arc(Vector2(0, -height * 0.38), height * 0.66, PI, TAU, 24, Color("addded"), 3)

func _draw_parry_cue(height: float, elapsed: float) -> void:
	var at := Vector2(0, -height - 15.0)
	var points := PackedVector2Array([at + Vector2(0, -7), at + Vector2(7, 0), at + Vector2(0, 7), at + Vector2(-7, 0)])
	draw_colored_polygon(points, Color("263742"))
	draw_polyline(PackedVector2Array([points[0], points[1], points[2], points[3], points[0]]), Color("b9ede3"), 2.0)
	if elapsed < 0.16:
		draw_line(at + Vector2(-14, -3), at + Vector2(-20, -7), Color("e3f5e8"), 2.0)
		draw_line(at + Vector2(14, -3), at + Vector2(20, -7), Color("e3f5e8"), 2.0)

func _draw_attack_warning(height: float, ranged: bool, sweep: bool, committed: bool = false) -> void:
	var attack: AttackData = actor.combat.attack
	var readiness := 1.0 if committed else 1.0 - clampf(actor.timer / maxf(actor.telegraph_duration(), 0.001), 0.0, 1.0)
	var lunge: float = actor.strike_speed()
	var far_edge := attack.hitbox_offset.x + attack.hitbox_size.x * 0.5 + absf(lunge) * attack.active_s
	var near_edge := maxf(0.0, attack.hitbox_offset.x - attack.hitbox_size.x * 0.5)
	var warning := Color("ffd797") if sweep or tutorial_subject == 1 else Color("efa071")
	var from := Vector2(near_edge, -3)
	var to := Vector2(far_edge, -3)
	if ranged:
		from = Vector2(32, -38)
		to = Vector2(132, -38)
		warning = Color("f0ddab")
	draw_dashed_line(from, to, Color(warning, 0.58), 2.0, 9.0)
	draw_line(from, from.lerp(to, readiness), warning, 3.0)
	if ranged or lunge > 0.0:
		draw_polyline(PackedVector2Array([to + Vector2(-10, -6), to, to + Vector2(-10, 6)]), warning, 3.0)
	else:
		draw_line(to - Vector2(0, 9), to + Vector2(0, 3), warning, 3.0)
	var cue := Vector2(0, -height - 15.0)
	draw_colored_polygon(PackedVector2Array([cue + Vector2(-11, -7), cue + Vector2(11, -7), cue + Vector2(0, 8)]), Color("322b2b"))
	draw_polyline(PackedVector2Array([cue + Vector2(-9, -6), cue + Vector2(0, 6), cue + Vector2(9, -6)]), warning, 2.0)
	if readiness >= 0.78:
		draw_line(cue + Vector2(0, -4), cue + Vector2(0, 2), Color("fff4d5"), 3.0)

func _draw_active_edge(height: float, sweep: bool) -> void:
	var attack: AttackData = actor.combat.attack
	var edge := attack.hitbox_offset.x + attack.hitbox_size.x * 0.5
	var color := Color("f8dfb7aa")
	if sweep or tutorial_subject == 1:
		draw_arc(Vector2(edge * 0.54, attack.hitbox_offset.y), minf(height * 0.48, edge * 0.48), -0.8, 1.08, 13, color, 3.0)
	else:
		draw_line(Vector2(edge - 24, attack.hitbox_offset.y + 9), Vector2(edge, attack.hitbox_offset.y + 5), color, 2.0)

func _draw_battle_wear(height: float) -> void:
	var ratio: float = actor.health.current_health / maxf(actor.health.max_health, 1.0)
	if ratio >= 1.0:
		return
	var human: bool = tutorial_subject == 1 or (tutorial_subject < 0 and actor is SandboxGuard and actor.config.role != &"beast")
	var center := Vector2(-height * 0.12, -height * (0.63 if human else 0.53))
	if pose == &"DEAD":
		center = Vector2(-height * 0.10, -height * 0.16)
	var count := 3 if ratio <= 0.25 else (2 if ratio <= 0.5 else 1)
	for i in count:
		var at := center + Vector2((i % 2) * height * 0.10, i * height * 0.075)
		var end := at + Vector2(height * 0.07, height * 0.042)
		draw_line(at + Vector2(0, -1), end + Vector2(0, -1), Color("422a2a"), 3.0)
		draw_line(at, end, Color("a15649"), 2.0)
		if ratio <= 0.5:
			draw_line(end, end + Vector2(-1, height * 0.038), Color("79372e"), 2.0)
	if rage_cue_left > 0.0 and pose not in [&"TELEGRAPH", &"ATTACK", &"STAGGER"]:
		for offset in [-6, 6]:
			var tip := Vector2(offset, -height - 8.0)
			draw_polyline(PackedVector2Array([tip + Vector2(-4, 4), tip, tip + Vector2(4, 4)]), Color("ef9d67"), 2.0)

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
