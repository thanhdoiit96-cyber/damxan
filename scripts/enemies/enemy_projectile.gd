extends Node2D
const SHOT_HEIGHT := -55.0
const TIP_REACH := 38.0
const SHAFT_LENGTH := 45.0

var source_id: int
var sequence: int
var damage: float
var motion: Vector2
var life := 0.9
var launch_backtrack := 0.0
var shaft_length := SHAFT_LENGTH

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_PAUSABLE
	queue_redraw()

func _physics_process(delta: float) -> void:
	var next := global_position + motion * delta
	var from := global_position - motion.normalized() * launch_backtrack
	launch_backtrack = 0.0
	var query := PhysicsRayQueryParameters2D.create(from, next, 1 | 32)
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
	draw_arrow(self, Vector2.ZERO, motion.normalized(), shaft_length)

static func draw_arrow(canvas: CanvasItem, tip: Vector2, axis: Vector2, length: float) -> void:
	var normal := axis.orthogonal()
	var tail := tip - axis * length
	var head_base := tip - axis * 9.0
	var binding := tail + axis * 10.0
	canvas.draw_line(tail, head_base, Color("3d2922"), 3.0)
	canvas.draw_line(tail, head_base, Color("c9a774"), 1.5)
	canvas.draw_colored_polygon(PackedVector2Array([
		tail - normal * 3.0, binding - normal * 2.0, binding + normal * 2.0,
		tail + normal * 3.0, tail + axis * 2.0,
	]), Color("a95b48"))
	canvas.draw_colored_polygon(PackedVector2Array([
		tip, head_base - normal * 3.2, head_base + axis * 2.0, head_base + normal * 3.2,
	]), Color("c6cbc4"))
	canvas.draw_line(head_base + axis * 2.0, tip, Color("eff0da"), 1.0)
