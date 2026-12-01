extends StaticBody2D

var floor_y: float = 900.0
var opened: bool = false
var collider: CollisionShape2D

func _ready() -> void:
	collision_layer = 1
	collision_mask = 6
	var shape := RectangleShape2D.new()
	shape.size = Vector2(16, 500)
	collider = CollisionShape2D.new()
	collider.shape = shape
	collider.position = Vector2(8, floor_y - 250)
	add_child(collider)
	var label := Label.new()
	label.position = Vector2(-64, floor_y - 220)
	label.text = "LESSON GATE"
	label.add_theme_font_size_override("font_size", 18)
	add_child(label)

func set_open(value: bool) -> void:
	opened = value
	visible = not value
	if collider != null:
		collider.set_deferred("disabled", value)
	queue_redraw()

func _draw() -> void:
	if opened:
		return
	draw_rect(Rect2(0, floor_y - 500, 16, 500), Color(0.8, 0.6, 0.2, 0.7))
	draw_line(Vector2(0, floor_y - 500), Vector2(0, floor_y), Color("f0d98b"), 3)
	draw_line(Vector2(16, floor_y - 500), Vector2(16, floor_y), Color("f0d98b"), 3)
	for y in range(int(floor_y - 492), int(floor_y), 32):
		draw_line(Vector2(0, y), Vector2(16, y + 12), Color("f0d98b"), 2)
