extends Node2D

@onready var settings: Node = get_node("/root/GameSettings")

@onready var health: HealthComponent = $Health
@onready var body: Polygon2D = $Body
@onready var label: Label = $Label
var flash_left: float = 0.0

func _ready() -> void:
	health.damaged.connect(_on_damaged)
	_refresh()

func _on_damaged(_event: DamageEvent) -> void:
	flash_left = 0.1
	_refresh()

func reset() -> void:
	health.reset()
	flash_left = 0.0
	_refresh()

func _process(delta: float) -> void:
	flash_left = maxf(0.0, flash_left - delta)
	body.color = Color(1, 0.8, 0.5) if flash_left > 0.0 and not settings.values.reduced_flash else (Color(0.25, 0.25, 0.25) if health.current_health <= 0.0 else Color(0.7, 0.35, 0.3))

func _refresh() -> void:
	$HealthBar.max_value = health.max_health
	$HealthBar.value = health.current_health
	label.text = "DUMMY %d / %d" % [health.current_health, health.max_health]
	if health.current_health <= 0.0:
		label.text += " | DEFEATED - R to reset"
