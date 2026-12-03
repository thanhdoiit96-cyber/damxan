extends Node2D
const TUTORIAL_FRAMES := preload("res://scripts/enemies/tutorial_pose_frames.gd")

@onready var settings: Node = get_node("/root/GameSettings")

@onready var health: HealthComponent = $Health
@onready var body: Polygon2D = $Body
@onready var label: Label = $Label
var flash_left: float = 0.0
var tutorial_art := false
var idle_clock := 0.0
var fall_time := 0.0
const FALL_DURATION := 0.30

func use_tutorial_art() -> void:
	tutorial_art = true
	body.hide()
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	queue_redraw()

func _ready() -> void:
	health.damaged.connect(_on_damaged)
	health.died.connect(_refresh)
	_refresh()

func _on_damaged(_event: DamageEvent) -> void:
	flash_left = 0.1
	_refresh()

func reset() -> void:
	health.reset()
	flash_left = 0.0
	fall_time = 0.0
	_refresh()

func _process(delta: float) -> void:
	flash_left = maxf(0.0, flash_left - delta)
	body.color = Color(1, 0.8, 0.5) if flash_left > 0.0 and not settings.values.reduced_flash else (Color(0.25, 0.25, 0.25) if health.current_health <= 0.0 else Color(0.7, 0.35, 0.3))
	if tutorial_art:
		idle_clock += delta
		if health.current_health <= 0.0:
			fall_time += delta
		queue_redraw()

func defeat_pose_settled() -> bool:
	return not tutorial_art or fall_time >= FALL_DURATION + 0.14

func _draw() -> void:
	if not tutorial_art:
		return
	var defeated := health.current_health <= 0.0
	var frame := 0 if defeated else TUTORIAL_FRAMES.frame_index(0, false, idle_clock)
	var tint := Color.WHITE
	var impact := flash_left / 0.1
	if flash_left > 0.0 and not settings.values.reduced_flash:
		tint = Color(1.0, 0.8, 0.5)
	var fall := clampf(fall_time / FALL_DURATION, 0.0, 1.0)
	var angle := 1.51 * fall * fall if defeated else sin(impact * PI) * 0.075
	draw_set_transform(Vector2(0, -fall * 9.0), angle)
	TUTORIAL_FRAMES.draw_pose(self, 0, frame, 88.0, tint)
	draw_set_transform(Vector2.ZERO)
	if defeated and fall > 0.64:
		for stem: Vector2 in [Vector2(38, -3), Vector2(59, -2), Vector2(73, -4), Vector2(84, -1)]:
			var flight := sin(fall * PI) * (stem.x * 0.12)
			var root := stem - Vector2(0, flight)
			draw_line(root, root + Vector2(5, -2), Color("b49763"), 1.5)

func _refresh() -> void:
	$HealthBar.max_value = health.max_health
	$HealthBar.value = health.current_health
	label.text = ("Bù nhìn %d / %d" if tutorial_art else "DUMMY %d / %d") % [health.current_health, health.max_health]
	if health.current_health <= 0.0:
		label.text = "Bù nhìn đã đổ" if tutorial_art else label.text + " | DEFEATED - R to reset"
	elif tutorial_art and health.current_health <= health.minimum_combat_health:
		label.text = "Nối đủ combo 3 đòn"
