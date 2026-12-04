@tool
extends Node2D
## DRAFT / UNAPPROVED: decorative wayfinding, no collision or gameplay triggers.
const BAMBOO_ART := preload("res://scripts/levels/bamboo_art.gd")

@export var signs: Array[Vector2] = []:
	set(value):
		signs = value
		queue_redraw()
@export var sign_titles: Array[String] = []:
	set(value):
		sign_titles = value
		queue_redraw()
@export var rest_points: Array[Vector2] = []
@export var arena_posts: Array[Vector2] = []
@export var bamboo_wayfinding := false:
	set(value):
		bamboo_wayfinding = value
		queue_redraw()
@export var show_rest_markers := true:
	set(value):
		show_rest_markers = value
		queue_redraw()
var active_rest: int = -1
var player: Node2D
@export_node_path("Node2D") var player_path := NodePath("../Player")

func _ready() -> void:
	z_index = -1
	player = get_node_or_null(player_path)

func _process(_delta: float) -> void:
	if Engine.is_editor_hint():
		return
	var next: int = -1
	if player != null:
		for i in range(rest_points.size()):
			if player.spawn_position.distance_to(rest_points[i]) < 2:
				next = i
	if next != active_rest:
		active_rest = next
		queue_redraw()

func _draw() -> void:
	var wood := Color("5a4b3e")
	var trim := Color("d9c698")
	for i in range(signs.size()):
		var at: Vector2 = signs[i]
		if bamboo_wayfinding:
			BAMBOO_ART.stake(self, at, 72.0, true)
			continue
		var title := sign_titles[i] if i < sign_titles.size() else "ROUTE"
		var edge := maxf(88, ThemeDB.fallback_font.get_string_size(title, HORIZONTAL_ALIGNMENT_LEFT, -1, 14).x + 2)
		draw_line(at, at + Vector2(0, -88), wood, 8)
		draw_colored_polygon(PackedVector2Array([at + Vector2(-20, -86), at + Vector2(edge, -86), at + Vector2(edge + 16, -70), at + Vector2(edge, -54), at + Vector2(-20, -54)]), wood)
		draw_string(ThemeDB.fallback_font, at + Vector2(-12, -65), title, HORIZONTAL_ALIGNMENT_LEFT, -1, 14, trim)
	for i in range(rest_points.size() if show_rest_markers else 0):
		var at: Vector2 = rest_points[i] + Vector2(-42, 0)
		var active: bool = i == active_rest
		var color: Color = Color("a7e6d3") if active else Color("79918b")
		draw_rect(Rect2(at + Vector2(-16, -12), Vector2(32, 12)), wood)
		draw_line(at, at + Vector2(0, -75), wood, 7)
		draw_rect(Rect2(at + Vector2(-12, -70), Vector2(24, 28)), color)
		draw_line(at + Vector2(-16, -74), at + Vector2(16, -74), trim, 5)
		# Diamond vs circle and text communicate state without relying on color.
		if active:
			draw_colored_polygon(PackedVector2Array([at + Vector2(0, -66), at + Vector2(8, -56), at + Vector2(0, -46), at + Vector2(-8, -56)]), wood)
		else:
			draw_circle(at + Vector2(0, -56), 5, wood)
		draw_string(ThemeDB.fallback_font, at + Vector2(-28, -87), "ACTIVE" if active else "REST", HORIZONTAL_ALIGNMENT_LEFT, -1, 14, color)
	for at in arena_posts:
		draw_rect(Rect2(at + Vector2(-12, -116), Vector2(24, 116)), wood)
		draw_line(at + Vector2(-17, -118), at + Vector2(17, -118), trim, 7)
		draw_colored_polygon(PackedVector2Array([at + Vector2(14, -104), at + Vector2(51, -104), at + Vector2(44, -68), at + Vector2(14, -76)]), Color("806b82"))
		for y in [-96, -86]:
			draw_line(at + Vector2(20, y), at + Vector2(39, y), trim, 3)
