extends Node2D

@onready var player: SandboxPlayer = $Player
@onready var pause_label: Label = $HUD/PauseLabel

func _ready() -> void:
	# Independent test stations; no chapter content.
	_add_platform(Rect2(0, 900, 1050, 80))
	_add_platform(Rect2(1150, 900, 1050, 80))
	_add_platform(Rect2(2300, 900, 900, 80))
	_add_platform(Rect2(400, 820, 120, 24))
	_add_platform(Rect2(650, 740, 64, 24))
	_add_platform(Rect2(1250, 790, 260, 24))
	_add_platform(Rect2(2050, 700, 40, 200))
	_add_platform(Rect2(-40, -1000, 40, 2300))
	_add_platform(Rect2(3200, -1000, 40, 2300))
	_add_slope()
	_add_moving_platform()
	_label(Vector2(90, 700), "01 RUN / JUMP / JUMP CUT")
	_label(Vector2(420, 620), "02 NARROW LEDGE")
	_label(Vector2(900, 650), "03 COYOTE / BUFFER: 100px GAP")
	_label(Vector2(1250, 650), "04 LOW CEILING")
	_label(Vector2(1680, 620), "05 SLOPE / WALL DASH")
	_label(Vector2(2360, 600), "06 MOVING PLATFORM")

func set_paused(value: bool) -> void:
	player.clear_input_buffer()
	get_tree().paused = value
	pause_label.visible = value

func _label(at: Vector2, text: String) -> void:
	var label := Label.new()
	label.position = at
	label.text = text
	label.add_theme_font_size_override("font_size", 20)
	add_child(label)

func _add_slope() -> void:
	var body := StaticBody2D.new()
	body.position = Vector2(1680, 900)
	body.collision_layer = 1
	body.collision_mask = 2
	var points := PackedVector2Array([Vector2.ZERO, Vector2(200, -80), Vector2(200, 0)])
	var collision := CollisionPolygon2D.new()
	collision.polygon = points
	body.add_child(collision)
	var visual := Polygon2D.new()
	visual.polygon = points
	visual.color = Color(0.25, 0.43, 0.42)
	body.add_child(visual)
	add_child(body)

func _add_moving_platform() -> void:
	var platform := AnimatableBody2D.new()
	platform.name = "MovingPlatform"
	platform.position = Vector2(2450, 780)
	platform.collision_layer = 1
	platform.collision_mask = 2
	platform.process_mode = Node.PROCESS_MODE_PAUSABLE
	var shape := RectangleShape2D.new()
	shape.size = Vector2(160, 24)
	var collider := CollisionShape2D.new()
	collider.shape = shape
	platform.add_child(collider)
	var visual := Polygon2D.new()
	visual.polygon = PackedVector2Array([Vector2(-80, -12), Vector2(80, -12), Vector2(80, 12), Vector2(-80, 12)])
	visual.color = Color(0.35, 0.6, 0.75)
	platform.add_child(visual)
	add_child(platform)
	var tween: Tween = platform.create_tween().set_loops()
	tween.set_process_mode(Tween.TWEEN_PROCESS_PHYSICS)
	tween.tween_property(platform, "position:x", 2890.0, 3.0)
	tween.tween_property(platform, "position:x", 2450.0, 3.0)

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("pause"):
		if event is InputEventKey and event.echo:
			return
		set_paused(not get_tree().paused)
		get_viewport().set_input_as_handled()
	elif event.is_action_pressed("restart") and not get_tree().paused:
		player.respawn()

func _add_platform(rect: Rect2) -> void:
	var body := StaticBody2D.new()
	body.position = rect.position
	body.collision_layer = 1
	body.collision_mask = 2
	var shape := RectangleShape2D.new()
	shape.size = rect.size
	var collider := CollisionShape2D.new()
	collider.position = rect.size / 2.0
	collider.shape = shape
	body.add_child(collider)
	var visual := Polygon2D.new()
	visual.polygon = PackedVector2Array([Vector2.ZERO, Vector2(rect.size.x, 0), rect.size, Vector2(0, rect.size.y)])
	visual.color = Color(0.25, 0.43, 0.42)
	body.add_child(visual)
	add_child(body)
