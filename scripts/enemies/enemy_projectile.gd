extends Node2D

var source_id: int
var sequence: int
var damage: float
var motion: Vector2
var life := 0.9

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_PAUSABLE
	queue_redraw()

func _physics_process(delta: float) -> void:
	var next := global_position + motion * delta
	var query := PhysicsRayQueryParameters2D.create(global_position, next, 1 | 32)
	query.collide_with_areas = true
	query.hit_from_inside = true
	var hit := get_world_2d().direct_space_state.intersect_ray(query)
	if not hit.is_empty():
		var hurtbox := hit.collider as Hurtbox
		if hurtbox != null:
			var event := DamageEvent.new()
			event.source_id = source_id
			event.attack_instance_id = sequence
			event.target_id = hurtbox.health.get_instance_id()
			event.direction = motion.normalized()
			event.damage = damage
			event.tags = [&"projectile"]
			hurtbox.health.receive(event)
		queue_free()
		return
	global_position = next
	life -= delta
	if life <= 0.0:
		queue_free()

func _draw() -> void:
	draw_line(-motion.normalized() * 19, Vector2.ZERO, Color("a8875f"), 3)
	draw_circle(Vector2.ZERO, 3, Color("ffe2a2"))
