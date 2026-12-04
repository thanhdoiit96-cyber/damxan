class_name SandboxGuard
extends CharacterBody2D

enum State { PATROL, CHASE, TELEGRAPH, ATTACK, RECOVER, STAGGER, RETURN, DEAD }
const PATROL_REST := 1.25
@export var config: EnemyConfig
@export var target: SandboxPlayer
@export var patrol_enabled := true
var coordinator: AttackCoordinator
@onready var health: HealthComponent = $Health
@onready var combat: MeleeCombat = $Combat
var state: State = State.PATROL
var home: Vector2
var facing: float = -1.0
var patrol_direction: float = -1.0
var timer: float = 0.0
var shot_number := 0
var shot: Node2D
const PROJECTILE := preload("res://scripts/enemies/enemy_projectile.gd")

func _ready() -> void:
	home = global_position
	if config.max_health_override > 0.0:
		health.max_health = config.max_health_override
		health.reset()
	if config.role == &"beast":
		var body_shape := RectangleShape2D.new()
		body_shape.size = Vector2(56, 40)
		$CollisionShape2D.position.y = -20
		$CollisionShape2D.shape = body_shape
		var hurt_shape := RectangleShape2D.new()
		hurt_shape.size = Vector2(68, 46)
		$Hurtbox.position.y = -23
		$Hurtbox/CollisionShape2D.shape = hurt_shape
	health.damaged.connect(_damaged)
	health.died.connect(_died)
	if target != null:
		target.health.parried.connect(_parried)
	match config.role:
		&"shield", &"ranged":
			$Visuals.use_tutorial_art(1)
			$Label.hide()
		&"beast":
			$Visuals.use_tutorial_art(2)
			$Label.hide()

func reset() -> void:
	clear_projectile()
	_release_slot()
	global_position = home
	velocity = Vector2.ZERO
	health.reset()
	combat.cancel()
	state = State.PATROL
	timer = 0.0
	patrol_direction = -1.0
	$Visuals.reset_ground_effects()

func _release_slot() -> void:
	if coordinator != null:
		coordinator.release(self)

func _damaged(_event: DamageEvent) -> void:
	_release_slot()
	combat.cancel()
	state = State.STAGGER
	timer = config.stagger_s

func _died() -> void:
	clear_projectile()
	_release_slot()
	combat.cancel()
	state = State.DEAD

func _parried(event: DamageEvent) -> void:
	if event.source_id in [combat.get_instance_id(), get_instance_id()] and state != State.DEAD:
		_release_slot()
		combat.cancel()
		state = State.STAGGER
		timer = config.stagger_s
		$Visuals.mark_parried()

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

func is_enraged() -> bool:
	return health.current_health > 0.0 and health.current_health <= health.max_health * 0.5

func telegraph_duration() -> float:
	return maxf(config.telegraph_s * 0.88, minf(config.telegraph_s, 0.38)) if is_enraged() else config.telegraph_s

func recovery_duration() -> float:
	return config.recover_s * 0.8 if is_enraged() else config.recover_s

func strike_speed() -> float:
	return config.lunge_speed * (1.20 if is_enraged() else 1.0)

func _patrol() -> void:
	if not patrol_enabled or config.patrol_distance <= 0.0 or timer > 0.0 or not is_on_floor():
		return
	var limit := minf(config.patrol_distance, config.leash_radius)
	var reached_end := (global_position.x - home.x) * patrol_direction >= limit
	var hit_wall := is_on_wall() and get_wall_normal().x * patrol_direction < -0.5
	var ahead := global_position + Vector2(patrol_direction * 20.0, 0.0)
	var probe := PhysicsRayQueryParameters2D.create(ahead - Vector2(0, 16), ahead + Vector2(0, 24), collision_mask)
	if reached_end or hit_wall or get_world_2d().direct_space_state.intersect_ray(probe).is_empty():
		patrol_direction *= -1.0
		timer = PATROL_REST
		return
	facing = patrol_direction
	velocity.x = facing * config.speed * 0.55

func _physics_process(delta: float) -> void:
	timer = maxf(0.0, timer - delta)
	velocity.x = 0.0
	var chase_speed := config.speed * (1.25 if is_enraged() else 1.0)
	if not is_on_floor():
		velocity.y += config.gravity * delta
	var visible_target: bool = _can_see_target()
	var target_in_leash := target != null and target.global_position.distance_to(home) <= config.leash_radius
	if state not in [State.PATROL, State.DEAD, State.RETURN] and (global_position.distance_to(home) > config.leash_radius or not target_in_leash):
		combat.cancel()
		state = State.RETURN
	match state:
		State.PATROL:
			if visible_target and target_in_leash:
				state = State.CHASE
			else:
				_patrol()
		State.CHASE:
			if not visible_target:
				state = State.RETURN
			else:
				var offset := target.global_position - global_position
				facing = 1.0 if offset.x >= 0.0 else -1.0
				if absf(offset.x) <= config.attack_range and absf(offset.y) < 60.0:
					if coordinator == null or coordinator.acquire(self):
						state = State.TELEGRAPH
						timer = telegraph_duration()
				else:
					velocity.x = facing * chase_speed
		State.TELEGRAPH:
			if not visible_target:
				state = State.RETURN
			elif timer <= 0.0:
				if config.projectile_speed > 0.0:
					_fire()
					state = State.RECOVER
					timer = recovery_duration()
				else:
					combat.begin(facing)
					state = State.ATTACK
		State.ATTACK:
			if not visible_target:
				combat.cancel()
				state = State.RETURN
			else:
				combat.advance(delta)
				if state == State.ATTACK and combat.phase == MeleeCombat.Phase.ACTIVE:
					velocity.x = facing * strike_speed()
				if state == State.ATTACK and combat.phase == MeleeCombat.Phase.IDLE:
					state = State.RECOVER
					timer = recovery_duration()
		State.RECOVER, State.STAGGER:
			if timer <= 0.0:
				state = State.CHASE
		State.RETURN:
			if absf(home.x - global_position.x) < 4.0:
				state = State.PATROL
				timer = PATROL_REST
			else:
				facing = signf(home.x - global_position.x)
				velocity.x = facing * config.speed
	if state != State.TELEGRAPH and state != State.ATTACK:
		_release_slot()
	health.guard_facing = facing
	health.shield_guard = config.role == &"shield" and state in [State.PATROL, State.CHASE]
	move_and_slide()
	$Body.color = Color(0.25, 0.25, 0.25) if state == State.DEAD else (Color(1, 0.8, 0.2) if state == State.TELEGRAPH else (Color(0.5, 0.7, 1) if state == State.STAGGER else config.body_color))
	$Label.text = "%s\n%s\nHP %d" % [config.display_name, State.keys()[state], health.current_health] if config.role == &"melee" else config.display_name
	$Telegraph.visible = state == State.TELEGRAPH and $Visuals.tutorial_subject < 0
	$Telegraph.value = 100.0 * (1.0 - timer / maxf(telegraph_duration(), 0.001))
	queue_redraw()

func _fire() -> void:
	clear_projectile()
	var projectile := PROJECTILE.new()
	var tip: Vector2 = $Visuals.arrow_tip()
	projectile.position = get_parent().to_local(global_position + Vector2(facing * tip.x, tip.y))
	projectile.launch_backtrack = maxf(0.0, tip.x - 20.0)
	projectile.shaft_length *= tip.x / PROJECTILE.TIP_REACH
	projectile.source_id = get_instance_id()
	shot_number += 1
	projectile.sequence = shot_number
	projectile.damage = config.projectile_damage
	projectile.motion = Vector2(facing * config.projectile_speed, 0)
	shot = projectile
	get_parent().add_child(projectile)

func clear_projectile() -> void:
	if is_instance_valid(shot):
		shot.queue_free()
	shot = null

func _draw() -> void:
	if state == State.TELEGRAPH and $Visuals.tutorial_subject < 0:
		var end := Vector2(facing * config.attack_range, -30)
		draw_line(Vector2(0, -30), end, Color(1, 0.85, 0.3), 3.0)
		draw_line(end, end + Vector2(-facing * 12, -10), Color(1, 0.85, 0.3), 3.0)
		draw_line(end, end + Vector2(-facing * 12, 10), Color(1, 0.85, 0.3), 3.0)
