extends StaticBody2D

const BAMBOO_ART := preload("res://scripts/levels/bamboo_art.gd")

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

func set_open(value: bool) -> void:
	opened = value
	visible = not value
	if collider != null:
		collider.set_deferred("disabled", value)
	queue_redraw()

func _draw() -> void:
	if opened:
		return
	draw_closed(self, Vector2(0, floor_y))

static func draw_closed(canvas: CanvasItem, at: Vector2) -> void:
	for y in range(-484, -102, 34):
		canvas.draw_rect(Rect2(at + Vector2(7, y), Vector2(2, 9)), Color("c6bc8580"))
	BAMBOO_ART.stake(canvas, at + Vector2(8, 0), 105.0)
	BAMBOO_ART.pole(canvas, at + Vector2(-16, -85), at + Vector2(32, -85), 8.0)
	BAMBOO_ART.tie(canvas, at + Vector2(8, -85), 14.0, PI * 0.25)
