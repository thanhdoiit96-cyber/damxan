class_name MeleeCombat
extends Node2D

signal attack_started
signal hit_confirmed(event: DamageEvent)
enum Phase { IDLE, STARTUP, ACTIVE, RECOVERY }
@export var attack: AttackData
@export var combo: Array[AttackData] = []
@export var hit_layer: int = 8
@export var target_mask: int = 64
@export var show_attack_shape: bool = true
@export_range(0.0, 0.15, 0.01) var combo_buffer_seconds: float = 0.0
var combo_index: int = 0
var combo_hit_count: int = 0
var strike_landed: bool = false
var queued: bool = false
var base_attack: AttackData
var phase: Phase = Phase.IDLE
var elapsed: float = 0.0
var sequence: int = 0
var direction: float = 1.0
var hit_targets: Dictionary = {}
var hitbox: Area2D
var visual: Polygon2D

func _ready() -> void:
	hitbox = Area2D.new()
	base_attack = attack
	hitbox.collision_layer = hit_layer
	hitbox.collision_mask = target_mask
	hitbox.monitorable = false
	var shape := RectangleShape2D.new()
	shape.size = attack.hitbox_size
	var collider := CollisionShape2D.new()
	collider.shape = shape
	hitbox.add_child(collider)
	add_child(hitbox)
	visual = Polygon2D.new()
	var half: Vector2 = attack.hitbox_size / 2.0
	visual.polygon = PackedVector2Array([-half, Vector2(half.x, -half.y), half, Vector2(-half.x, half.y)])
	hitbox.add_child(visual)
	_update_visual()

func combo_window_open() -> bool:
	return _combo_input_allowed(0.0)

func can_queue_combo() -> bool:
	return not queued and _combo_input_allowed(combo_buffer_seconds)

func _combo_input_allowed(lead_time: float) -> bool:
	if phase == Phase.IDLE or combo_index + 1 >= combo.size():
		return false
	for window in attack.cancel_windows:
		if elapsed >= maxf(0.0, window.x - lead_time) and elapsed <= window.y:
			return true
	return false

func request_attack(facing: float) -> bool:
	if phase == Phase.IDLE:
		combo_index = 0
		combo_hit_count = 0
		attack = combo[0] if not combo.is_empty() else base_attack
		return begin(facing)
	if can_queue_combo():
		queued = true
		return true
	return false

func begin(facing: float) -> bool:
	if phase != Phase.IDLE:
		return false
	queued = false
	strike_landed = false
	direction = facing
	sequence += 1
	hit_targets.clear()
	elapsed = 0.0
	var shape: RectangleShape2D = hitbox.get_child(0).shape
	shape.size = attack.hitbox_size
	var half: Vector2 = attack.hitbox_size / 2.0
	visual.polygon = PackedVector2Array([-half, Vector2(half.x, -half.y), half, Vector2(-half.x, half.y)])
	phase = Phase.STARTUP
	hitbox.position = Vector2(attack.hitbox_offset.x * direction, attack.hitbox_offset.y)
	_update_visual()
	attack_started.emit()
	return true

func cancel() -> void:
	queued = false
	combo_index = 0
	combo_hit_count = 0
	strike_landed = false
	attack = base_attack
	phase = Phase.IDLE
	elapsed = 0.0
	hit_targets.clear()
	_update_visual()

# Called by the controller in the physics tick; presentation never applies damage.
func advance(delta: float) -> void:
	if phase == Phase.IDLE:
		return
	elapsed += delta
	if not strike_landed and elapsed >= attack.startup_s + attack.active_s:
		combo_hit_count = 0
	if elapsed >= attack.startup_s + attack.active_s + attack.recovery_s:
		phase = Phase.IDLE
		if queued:
			combo_index += 1
			attack = combo[combo_index]
			begin(direction)
		else:
			combo_index = 0
			combo_hit_count = 0
			attack = base_attack
	elif elapsed >= attack.startup_s + attack.active_s:
		phase = Phase.RECOVERY
	elif elapsed >= attack.startup_s:
		phase = Phase.ACTIVE
	if phase == Phase.ACTIVE:
		for area in hitbox.get_overlapping_areas():
			if area is Hurtbox and area.health != null:
				var target: HealthComponent = area.health
				var target_id: int = target.get_instance_id()
				if hit_targets.has(target_id):
					continue
				var ray := PhysicsRayQueryParameters2D.create(global_position + Vector2(0, -32), area.global_position, 1)
				if not get_world_2d().direct_space_state.intersect_ray(ray).is_empty():
					continue
				hit_targets[target_id] = true
				var event := DamageEvent.new()
				event.attack_instance_id = sequence
				event.source_id = get_instance_id()
				event.target_id = target_id
				event.damage = attack.damage
				event.direction = Vector2(direction, 0)
				event.tags = [&"melee", attack.id]
				if target.receive(event):
					if not strike_landed:
						strike_landed = true
						combo_hit_count += 1
					hit_confirmed.emit(event)
	_update_visual()

func _update_visual() -> void:
	if visual == null:
		return
	visual.visible = show_attack_shape and phase != Phase.IDLE
	visual.color = Color(1, 0.85, 0.3, 0.65) if phase == Phase.ACTIVE else Color(0.5, 0.7, 1, 0.15)
