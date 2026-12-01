class_name SandboxGuard
extends CharacterBody2D

enum State { PATROL, CHASE, TELEGRAPH, ATTACK, RECOVER, STAGGER, RETURN, DEAD }
@export var config: EnemyConfig
@export var target: SandboxPlayer
var coordinator: AttackCoordinator
@onready var health: HealthComponent = $Health
@onready var combat: MeleeCombat = $Combat
var state: State = State.PATROL
var home: Vector2
var facing: float = -1.0
var timer: float = 0.0

func _ready() -> void:
	home = global_position
	health.damaged.connect(_damaged)
	health.died.connect(_died)
	if target != null:
		target.health.parried.connect(_parried)

func reset() -> void:
	_release_slot()
	global_position = home
	velocity = Vector2.ZERO
	health.reset()
	combat.cancel()
	state = State.PATROL
	timer = 0.0

func _release_slot() -> void:
	if coordinator != null:
		coordinator.release(self)

func _damaged(_event: DamageEvent) -> void:
	_release_slot()
	combat.cancel()
	state = State.STAGGER
	timer = config.stagger_s

func _died() -> void:
	_release_slot()
	combat.cancel()
	state = State.DEAD

func _parried(event: DamageEvent) -> void:
	if event.source_id == combat.get_instance_id() and state != State.DEAD:
		_release_slot()
		combat.cancel()
		state = State.STAGGER
		timer = config.stagger_s

func _can_see_target() -> bool:
	if target == null or target.health.current_health <= 0.0:
		return false
	if global_position.distance_to(target.global_position) > config.detection_radius:
		return false
	var camera: Camera2D = get_viewport().get_camera_2d()
	if camera != null:
		var screen_half: Vector2 = get_viewport_rect().size / (2.0 * camera.zoom)
		var relative: Vector2 = global_position - camera.get_screen_center_position()
		if absf(relative.x) > screen_half.x or absf(relative.y) > screen_half.y:
			return false
	var ray := PhysicsRayQueryParameters2D.create(global_position + Vector2(0, -32), target.global_position + Vector2(0, -32), 1)
	return get_world_2d().direct_space_state.intersect_ray(ray).is_empty()

func _physics_process(delta: float) -> void:
	timer = maxf(0.0, timer - delta)
	velocity.x = 0.0
	if not is_on_floor():
		velocity.y += config.gravity * delta
	var visible_target: bool = _can_see_target()
	if state != State.DEAD and state != State.RETURN and (global_position.distance_to(home) > config.leash_radius or (target != null and target.global_position.distance_to(home) > config.leash_radius)):
		combat.cancel()
		state = State.RETURN
	match state:
		State.PATROL:
			if visible_target:
				state = State.CHASE
			else:
				if absf(position.x - home.x) > 60.0:
					facing = signf(home.x - position.x)
				velocity.x = facing * config.speed * 0.4
		State.CHASE:
			if not visible_target:
				state = State.RETURN
			else:
				facing = 1.0 if target.position.x >= position.x else -1.0
				if absf(target.position.x - position.x) <= config.attack_range and absf(target.position.y - position.y) < 60.0:
					if coordinator == null or coordinator.acquire(self):
						state = State.TELEGRAPH
						timer = config.telegraph_s
				else:
					velocity.x = facing * config.speed
		State.TELEGRAPH:
			if not visible_target:
				state = State.RETURN
			elif timer <= 0.0:
				combat.begin(facing)
				state = State.ATTACK
		State.ATTACK:
			if not visible_target:
				combat.cancel()
				state = State.RETURN
			else:
				combat.advance(delta)
				if state == State.ATTACK and combat.phase == MeleeCombat.Phase.ACTIVE:
					velocity.x = facing * config.lunge_speed
				if state == State.ATTACK and combat.phase == MeleeCombat.Phase.IDLE:
					state = State.RECOVER
					timer = config.recover_s
		State.RECOVER, State.STAGGER:
			if timer <= 0.0:
				state = State.CHASE
		State.RETURN:
			if absf(home.x - position.x) < 4.0:
				state = State.PATROL
			else:
				velocity.x = signf(home.x - position.x) * config.speed
	if state != State.TELEGRAPH and state != State.ATTACK:
		_release_slot()
	move_and_slide()
	$Body.color = Color(0.25, 0.25, 0.25) if state == State.DEAD else (Color(1, 0.8, 0.2) if state == State.TELEGRAPH else (Color(0.5, 0.7, 1) if state == State.STAGGER else config.body_color))
	$Label.text = "%s\n%s\nHP %d" % [config.display_name, State.keys()[state], health.current_health]
	$Telegraph.visible = state == State.TELEGRAPH
	$Telegraph.value = 100.0 * (1.0 - timer / config.telegraph_s)
	queue_redraw()

func _draw() -> void:
	if state == State.TELEGRAPH:
		var end := Vector2(facing * config.attack_range, -30)
		draw_line(Vector2(0, -30), end, Color(1, 0.85, 0.3), 3.0)
		draw_line(end, end + Vector2(-facing * 12, -10), Color(1, 0.85, 0.3), 3.0)
		draw_line(end, end + Vector2(-facing * 12, 10), Color(1, 0.85, 0.3), 3.0)
