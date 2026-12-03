class_name SandboxBoss
extends CharacterBody2D

signal phase_changed(phase_number: int)
signal telegraph_started(pattern_name: String)
enum State { DORMANT, CHASE, TELEGRAPH, ATTACK, RECOVER, STAGGER, TRANSITION, DEAD }
@export var config: BossConfig
@export var target: SandboxPlayer
@onready var health: HealthComponent = $Health
@onready var combat: MeleeCombat = $Combat
var state: State = State.DORMANT
var phase_number: int = 1
var phase_transitions: int = 0
var pattern_index: int = 0
var pattern: BossPattern
var timer: float = 0.0
var facing: float = -1.0
var home: Vector2

func _ready() -> void:
	home = global_position
	health.damaged.connect(_damaged)
	health.died.connect(_died)
	if target != null:
		target.health.parried.connect(_parried)
	reset()

func reset() -> void:
	global_position = home
	velocity = Vector2.ZERO
	combat.cancel()
	health.reset()
	health.invulnerability_left = INF
	phase_number = 1
	phase_transitions = 0
	pattern_index = 0
	pattern = config.phase_one[0]
	timer = 0.0
	state = State.DORMANT
	$Visuals.reset_ground_effects()
	_update_presentation()

func start() -> void:
	if state == State.DORMANT:
		health.invulnerability_left = 0.0
		state = State.CHASE

func _damaged(_event: DamageEvent) -> void:
	if health.current_health <= 0.0:
		return
	if phase_number == 1 and health.current_health <= health.max_health * config.phase_threshold:
		phase_number = 2
		phase_transitions += 1
		pattern_index = 0
		combat.cancel()
		velocity = Vector2.ZERO
		state = State.TRANSITION
		timer = config.transition_s
		health.invulnerability_left = config.transition_s
		phase_changed.emit(phase_number)

func _died() -> void:
	combat.cancel()
	velocity = Vector2.ZERO
	state = State.DEAD

func _parried(event: DamageEvent) -> void:
	if event.source_id == combat.get_instance_id() and state == State.ATTACK:
		combat.cancel()
		state = State.STAGGER
		timer = config.parry_stagger_s
		$Visuals.mark_parried()

func interrupt_for_pause() -> void:
	if state == State.ATTACK or state == State.TELEGRAPH:
		combat.cancel()
		state = State.RECOVER
		timer = recovery_duration()

func is_enraged() -> bool:
	return health.current_health > 0.0 and health.current_health <= health.max_health * 0.5

func telegraph_duration() -> float:
	return maxf(pattern.telegraph_s * 0.9, minf(pattern.telegraph_s, 0.42)) if is_enraged() else pattern.telegraph_s

func recovery_duration() -> float:
	return pattern.recover_s * 0.82 if is_enraged() else pattern.recover_s

func strike_speed() -> float:
	return pattern.lunge_speed * (1.15 if is_enraged() else 1.0)

func _begin_telegraph() -> void:
	var patterns: Array[BossPattern] = config.phase_one if phase_number == 1 else config.phase_two
	pattern = patterns[pattern_index % patterns.size()]
	pattern_index += 1
	combat.attack = pattern.attack
	state = State.TELEGRAPH
	timer = telegraph_duration()
	telegraph_started.emit(pattern.label)

func _physics_process(delta: float) -> void:
	timer = maxf(0.0, timer - delta)
	velocity.x = 0.0
	if not is_on_floor():
		velocity.y += config.gravity * delta
	if target != null and target.health.current_health <= 0.0 and state != State.DEAD:
		combat.cancel()
		state = State.DORMANT
		health.invulnerability_left = INF
	match state:
		State.CHASE:
			facing = 1.0 if target.position.x >= position.x else -1.0
			if absf(target.position.x - position.x) <= config.attack_range and absf(target.position.y - position.y) < 80:
				_begin_telegraph()
			else:
				velocity.x = facing * config.chase_speed * (1.20 if is_enraged() else 1.0)
		State.TELEGRAPH:
			if timer <= 0.0:
				combat.begin(facing)
				state = State.ATTACK
		State.ATTACK:
			combat.advance(delta)
			if state == State.ATTACK:
				if combat.phase == MeleeCombat.Phase.ACTIVE:
					velocity.x = facing * strike_speed()
				elif combat.phase == MeleeCombat.Phase.IDLE:
					state = State.RECOVER
					timer = recovery_duration()
		State.RECOVER, State.STAGGER, State.TRANSITION:
			if timer <= 0.0:
				state = State.CHASE
	move_and_slide()
	position.x = clampf(position.x, config.arena_left, config.arena_right)
	health.guard_facing = facing
	health.shield_guard = config.guard_first_phase and phase_number == 1 and state == State.CHASE
	_update_presentation()

func _update_presentation() -> void:
	$Body.color = Color(0.3, 0.3, 0.3) if state == State.DEAD else (Color(1, 0.8, 0.2) if state == State.TELEGRAPH else (Color(0.5, 0.8, 1) if state == State.STAGGER or state == State.TRANSITION else Color(0.7, 0.25, 0.55)))
	$Label.text = "PHASE %d\n%s" % [phase_number, State.keys()[state]]
	$Telegraph.visible = state == State.TELEGRAPH and $Visuals.tutorial_subject < 0
	$Telegraph.value = 100 * (1.0 - timer / maxf(telegraph_duration(), 0.001))
	queue_redraw()

func _draw() -> void:
	if state == State.TELEGRAPH and $Visuals.tutorial_subject < 0:
		var reach: float = pattern.attack.hitbox_offset.x + pattern.attack.hitbox_size.x / 2.0
		draw_line(Vector2(0, -34), Vector2(facing * reach, -34), Color(1, 0.85, 0.2), 5)
		draw_circle(Vector2(facing * reach, -34), 7, Color(1, 0.85, 0.2))
