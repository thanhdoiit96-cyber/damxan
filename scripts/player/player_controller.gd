class_name SandboxPlayer
extends CharacterBody2D

signal landed
signal respawned

enum State { IDLE, RUN, AIR, DASH }
@export var movement: MovementConfig
var state: State = State.IDLE
var facing: float = 1.0
var coyote_left: float = 0.0
var buffer_left: float = 0.0
var dash_left: float = 0.0
var cooldown_left: float = 0.0
var spawn_position: Vector2
var input_locked: bool = false

func _ready() -> void:
	spawn_position = global_position

func clear_input_buffer() -> void:
	buffer_left = 0.0
	coyote_left = 0.0
	dash_left = 0.0
	velocity = Vector2.ZERO
	input_locked = true

func respawn() -> void:
	global_position = spawn_position
	clear_input_buffer()
	cooldown_left = 0.0
	state = State.IDLE
	respawned.emit()

func _physics_process(delta: float) -> void:
	if input_locked:
		input_locked = Input.is_action_pressed("move_left") or Input.is_action_pressed("move_right") or Input.is_action_pressed("jump") or Input.is_action_pressed("dash")
	var was_grounded: bool = is_on_floor()
	coyote_left = movement.coyote_seconds if was_grounded else maxf(0.0, coyote_left - delta)
	buffer_left = maxf(0.0, buffer_left - delta)
	cooldown_left = maxf(0.0, cooldown_left - delta)
	if not input_locked and Input.is_action_just_pressed("jump"):
		buffer_left = movement.buffer_seconds
	var axis: float = 0.0 if input_locked else Input.get_axis("move_left", "move_right")
	if axis != 0.0:
		facing = signf(axis)
	if not input_locked and Input.is_action_just_pressed("dash") and cooldown_left <= 0.0:
		dash_left = movement.dash_seconds
		cooldown_left = movement.dash_cooldown
	if dash_left > 0.0:
		state = State.DASH
		dash_left = maxf(0.0, dash_left - delta)
		velocity = Vector2(facing * movement.dash_speed, 0.0)
	else:
		var rate: float = movement.acceleration if axis != 0.0 else movement.deceleration
		velocity.x = move_toward(velocity.x, axis * movement.run_speed, rate * delta)
		if not was_grounded:
			velocity.y += movement.gravity * delta
		if buffer_left > 0.0 and coyote_left > 0.0:
			velocity.y = movement.jump_velocity
			buffer_left = 0.0
			coyote_left = 0.0
		if Input.is_action_just_released("jump") and velocity.y < 0.0:
			velocity.y *= movement.jump_cut
		state = State.AIR if not was_grounded else (State.RUN if axis != 0.0 else State.IDLE)
	move_and_slide()
	if is_on_wall():
		dash_left = 0.0
	state = State.DASH if dash_left > 0.0 else (State.AIR if not is_on_floor() else (State.RUN if absf(velocity.x) > 0.1 else State.IDLE))
	if not was_grounded and is_on_floor():
		landed.emit()
	if global_position.y > 1400.0:
		respawn()
