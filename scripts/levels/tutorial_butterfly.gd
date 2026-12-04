@tool
extends Node2D

var home: Vector2
var age := 0.0
var seed_phase := 0.0

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_PAUSABLE
	home = position
	seed_phase = fmod(home.x * 0.029, TAU)

func _process(delta: float) -> void:
	if Engine.is_editor_hint():
		return
	age += delta
	var phase := age * 1.35 + seed_phase
	position = (home + Vector2(sin(phase) * 34, cos(phase * 1.38) * 14 + sin(phase * 3.0) * 4)).round()
	queue_redraw()

func _draw() -> void:
	var spread := 2.0 + absf(sin(age * 10 + seed_phase)) * 3.0
	for direction in [-1.0, 1.0]:
		var tip := Vector2(direction * spread, -4)
		var wing := PackedVector2Array([Vector2.ZERO, tip, tip + Vector2(direction, 4), Vector2(direction * 2, 3)])
		draw_colored_polygon(wing, Color("d6ae77") if home.x < 3000 else Color("d3bdb0"))
		draw_rect(Rect2(tip + Vector2(-0.5, 1), Vector2(1.4, 1.4)), Color("f4d799"))
	draw_line(Vector2(0, -2), Vector2(0, 3), Color("4a3730"), 1)
