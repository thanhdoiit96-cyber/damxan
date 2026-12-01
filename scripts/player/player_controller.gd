class_name SandboxPlayer
extends CharacterBody2D

signal landed
signal respawned
signal movement_event(kind: StringName)

enum State { IDLE, RUN, AIR, DASH, ATTACK, PARRY, HURT, DEAD, WALL_GRIP, WALL_CLIMB, LEDGE_HANG, MANTLE }
@export var movement: MovementConfig
var state: State = State.IDLE
var facing: float = 1.0
var coyote_left: float = 0.0
var buffer_left: float = 0.0
var dash_left: float = 0.0
var cooldown_left: float = 0.0
var spawn_position: Vector2
var input_locked: bool = false
var air_jumps_left: int = 0
var last_failure_reason: StringName = &"combat"
@onready var traversal: TraversalMotor = $Traversal
var parry_cooldown_left: float = 0.0
var hurt_left: float = 0.0
@onready var health: HealthComponent = $Health
@onready var combat: MeleeCombat = $Combat
@onready var equipment: Node = get_node_or_null("Equipment")

func _ready() -> void:
	spawn_position = global_position
	air_jumps_left = movement.extra_jumps
	health.damaged.connect(_on_damaged)
	health.died.connect(_on_died)

func clear_input_buffer() -> void:
	health.parry_left = 0.0
	buffer_left = 0.0
	coyote_left = 0.0
	dash_left = 0.0
	velocity = Vector2.ZERO
	input_locked = true
	if is_instance_valid(traversal):
		traversal.cancel(false)
	if is_instance_valid(combat):
		combat.cancel()

func respawn() -> void:
	health.reset()
	air_jumps_left = movement.extra_jumps
	hurt_left = 0.0
	parry_cooldown_left = 0.0
	global_position = spawn_position
	clear_input_buffer()
	cooldown_left = 0.0
	state = State.IDLE
	respawned.emit()

func _on_damaged(_event: DamageEvent) -> void:
	last_failure_reason = &"combat"
	clear_input_buffer()
	hurt_left = movement.hurt_seconds
	state = State.HURT

func _on_died() -> void:
	clear_input_buffer()
	state = State.DEAD

func _physics_process(delta: float) -> void:
	if health.current_health <= 0.0:
		state = State.DEAD
		return
	hurt_left = maxf(0.0, hurt_left - delta)
	parry_cooldown_left = maxf(0.0, parry_cooldown_left - delta)
	cooldown_left = maxf(0.0, cooldown_left - delta)
	if input_locked:
		input_locked = Input.is_action_pressed("move_left") or Input.is_action_pressed("move_right") or Input.is_action_pressed("jump") or Input.is_action_pressed("dash") or Input.is_action_pressed("attack") or Input.is_action_pressed("parry") or Input.is_action_pressed("grab") or Input.is_action_pressed("climb_up") or Input.is_action_pressed("climb_down")
	if equipment != null:
		equipment.advance(delta)
	var can_traverse: bool = not input_locked and hurt_left <= 0 and health.parry_left <= 0 and combat.phase == MeleeCombat.Phase.IDLE and dash_left <= 0
	can_traverse = can_traverse and (equipment == null or equipment.traversal_allowed())
	if traversal.step(delta, can_traverse):
		if is_on_floor():
			air_jumps_left = movement.extra_jumps
		match traversal.mode:
			TraversalMotor.Mode.WALL:
				state = State.WALL_CLIMB if absf(velocity.y) > 0.1 else State.WALL_GRIP
			TraversalMotor.Mode.HANG:
				state = State.LEDGE_HANG
			TraversalMotor.Mode.MANTLE:
				state = State.MANTLE
			_:
				state = State.AIR
		return
	var equipment_combat: bool = equipment == null or equipment.combat_allowed()
	if equipment_combat and not input_locked and hurt_left <= 0.0 and dash_left <= 0.0 and combat.phase == MeleeCombat.Phase.IDLE and parry_cooldown_left <= 0.0 and Input.is_action_just_pressed("parry"):
		health.guard_facing = facing
		health.parry_left = movement.parry_seconds
		parry_cooldown_left = movement.parry_cooldown
	if equipment_combat and not input_locked and hurt_left <= 0.0 and health.parry_left <= 0.0 and dash_left <= 0.0 and Input.is_action_just_pressed("attack"):
		combat.request_attack(facing)
	combat.advance(delta)
	var attacking: bool = combat.phase != MeleeCombat.Phase.IDLE or health.parry_left > 0.0 or hurt_left > 0.0
	var was_grounded: bool = is_on_floor()
	if was_grounded:
		air_jumps_left = movement.extra_jumps
	coyote_left = movement.coyote_seconds if was_grounded else maxf(0.0, coyote_left - delta)
	buffer_left = maxf(0.0, buffer_left - delta)
	if not input_locked and not attacking and Input.is_action_just_pressed("jump"):
		buffer_left = movement.buffer_seconds
	var axis: float = 0.0 if input_locked or attacking else Input.get_axis("move_left", "move_right")
	if axis != 0.0:
		facing = signf(axis)
	if not input_locked and not attacking and Input.is_action_just_pressed("dash") and cooldown_left <= 0.0:
		dash_left = movement.dash_seconds
		cooldown_left = movement.dash_cooldown
	if dash_left > 0.0:
		state = State.DASH
		dash_left = maxf(0.0, dash_left - delta)
		velocity = Vector2(facing * movement.dash_speed, 0.0)
	else:
		var rate: float = movement.acceleration if axis != 0.0 else movement.deceleration
		if traversal.jump_lock_left <= 0:
			velocity.x = move_toward(velocity.x, axis * movement.run_speed, rate * delta)
		if not was_grounded:
			velocity.y += movement.gravity * delta
		if not attacking and buffer_left > 0.0 and coyote_left > 0.0:
			velocity.y = movement.jump_velocity
			buffer_left = 0.0
			coyote_left = 0.0
			movement_event.emit(&"jump")
		elif not attacking and buffer_left > 0 and not was_grounded and air_jumps_left > 0:
			air_jumps_left -= 1
			velocity.y = movement.air_jump_velocity
			buffer_left = 0
			coyote_left = 0
			movement_event.emit(&"air_jump")
		if Input.is_action_just_released("jump") and velocity.y < 0.0:
			velocity.y *= movement.jump_cut
		state = State.AIR if not was_grounded else (State.RUN if axis != 0.0 else State.IDLE)
	move_and_slide()
	if is_on_wall():
		dash_left = 0.0
	state = State.DASH if dash_left > 0.0 else (State.AIR if not is_on_floor() else (State.RUN if absf(velocity.x) > 0.1 else State.IDLE))
	if attacking:
		state = State.ATTACK
	if health.parry_left > 0.0:
		state = State.PARRY
	if hurt_left > 0.0:
		state = State.HURT
	if not was_grounded and is_on_floor():
		air_jumps_left = movement.extra_jumps
		landed.emit()
	if global_position.y > 1400.0:
		fail(&"fall")

func fail(reason: StringName = &"combat") -> void:
	last_failure_reason = reason
	health.defeat()

func animation_state() -> StringName:
	match state:
		State.DEAD: return &"dead"
		State.HURT: return &"hurt"
		State.ATTACK: return &"attack"
		State.PARRY: return &"parry"
		State.DASH: return &"dash"
		State.WALL_GRIP: return &"wall_grip"
		State.WALL_CLIMB: return &"wall_climb"
		State.LEDGE_HANG: return &"ledge_hang"
		State.MANTLE: return &"mantle"
		State.AIR: return &"jump" if velocity.y < 0 else &"fall"
	return &"run" if absf(velocity.x) > 1 else &"idle"
