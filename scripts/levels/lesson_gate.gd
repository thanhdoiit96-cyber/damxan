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
	for y in range(int(floor_y - 484), int(floor_y - 102), 34):
		draw_rect(Rect2(7, y, 2, 9), Color("c6bc8580"))
	BAMBOO_ART.stake(self, Vector2(8, floor_y), 105.0)
	BAMBOO_ART.pole(self, Vector2(-16, floor_y - 85), Vector2(32, floor_y - 85), 8.0)
	BAMBOO_ART.tie(self, Vector2(8, floor_y - 85), 14.0, PI * 0.25)
