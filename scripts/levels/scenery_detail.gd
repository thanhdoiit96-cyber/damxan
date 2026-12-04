@tool
extends Node2D

const BAMBOO_ART := preload("res://scripts/levels/bamboo_art.gd")
const GROWTH := preload("res://scripts/levels/rock_growth.gd")

enum Detail { ROCK, STAKE, HOUSE_FOOTING, SHADOW, DIRECTION_STAKE, CLOTH_STAKE }

@export var detail := Detail.ROCK:
	set(value):
		detail = value
		_update_animation()
		queue_redraw()
@export var dimensions := Vector2(80, 48):
	set(value):
		dimensions = value.max(Vector2.ONE)
		queue_redraw()
@export var mirror := false:
	set(value):
		mirror = value
		queue_redraw()
@export var rock_texture: Texture2D = preload("res://assets/levels/shared/basalt-columns.png"):
	set(value):
		rock_texture = value
		queue_redraw()
@export var moss_texture: Texture2D:
	set(value):
		moss_texture = value
		queue_redraw()
@export var flag_phase := 0.0
var flag_time := 0.0

func _ready() -> void:
	_update_animation()

func _update_animation() -> void:
	set_process(not Engine.is_editor_hint() and detail == Detail.CLOTH_STAKE)

func _process(delta: float) -> void:
	flag_time += delta
	queue_redraw()

func _draw() -> void:
	match detail:
		Detail.ROCK:
			_draw_outcrop(Vector2.ZERO, dimensions, mirror)
		Detail.STAKE:
			BAMBOO_ART.stake(self, Vector2.ZERO, dimensions.y)
		Detail.HOUSE_FOOTING:
			draw_rect(Rect2(-4, -19, 9, 19), Color("614232"))
			draw_colored_polygon(PackedVector2Array([
				Vector2(-13, 0), Vector2(-8, -7), Vector2(5, -9),
				Vector2(12, -4), Vector2(14, 0),
			]), Color("53483b"))
		Detail.SHADOW:
			draw_ground_contact(self, Vector2.ZERO, dimensions.x, dimensions.y)
		Detail.DIRECTION_STAKE:
			BAMBOO_ART.stake(self, Vector2.ZERO, dimensions.y, true, -1.0 if mirror else 1.0)
		Detail.CLOTH_STAKE:
			BAMBOO_ART.cloth_stake(self, Vector2.ZERO, dimensions.y, sin(flag_time * 2.0 + flag_phase) * 3.0)

func _draw_outcrop(foot: Vector2, size: Vector2, mirror: bool) -> void:
	var direction := -1.0 if mirror else 1.0
	var scale_by := Vector2(size.x * direction, size.y)
	var outline := PackedVector2Array()
	var uvs := PackedVector2Array()
	for corner: Vector2 in [
		Vector2(-0.5, 0), Vector2(-0.42, -0.58), Vector2(-0.25, -0.91),
		Vector2(0.07, -1), Vector2(0.36, -0.68), Vector2(0.5, -0.08), Vector2(0.22, 0.07),
	]:
		outline.append(foot + corner * scale_by)
		uvs.append(Vector2(0.5, 0.71) + corner * Vector2(0.33, 0.38))
	draw_colored_polygon(outline, Color("464942"))
	if rock_texture != null:
		draw_polygon(outline, PackedColorArray([Color("a0a095")]), uvs, rock_texture)
	var crease := foot + Vector2(0.03, -0.53) * scale_by
	draw_colored_polygon(PackedVector2Array([outline[3], outline[4], outline[5], outline[6], crease]), Color("272c3080"))
	draw_polyline(PackedVector2Array([outline[1], outline[2], outline[3], crease]), Color("918879"), 2.0)
	draw_polyline(PackedVector2Array([outline[2], crease + Vector2(-size.x * 0.15, size.y * 0.19), foot]), Color("252c2b8c"), 2.0)
	_draw_moss_crown(outline[2], outline[3], outline[4], size.x)

func _draw_moss_crown(left: Vector2, crest: Vector2, right: Vector2, width: float) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = int(width * 119.0 + dimensions.y * 53.0)
	var tint := Color("5a6946")
	var rock_edge := crest - left
	var root := left.lerp(crest, rng.randf_range(0.46, 0.65))
	GROWTH.moss(self, root, rock_edge, maxf(8.0, rock_edge.length() * 0.77), clampf(width * 0.13, 4.0, 11.0), tint, rng, moss_texture)
	var shoulder := crest.lerp(right, 0.56)
	if width > 40.0:
		GROWTH.moss(self, shoulder, right - crest, (right - crest).length() * 0.68, 5.0, tint, rng, moss_texture)
	if width > 36.0 and not mirror:
		GROWTH.grass(self, root, rng.randf_range(6.0, 11.0), rng)

static func draw_ground_contact(canvas: CanvasItem, at: Vector2, width: float, height: float) -> void:
	canvas.draw_colored_polygon(PackedVector2Array([
		at + Vector2(-width * 0.5, 1), at + Vector2(-width * 0.32, -height * 0.6),
		at + Vector2(width * 0.08, -height), at + Vector2(width * 0.4, -height * 0.4),
		at + Vector2(width * 0.5, 1),
	]), Color("252c2399"))
