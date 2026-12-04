class_name EquipmentTransition
extends Node
## Owns item attachment progress. Combat and traversal consume its readiness.
enum State { READY, STOWING, SECURED, DRAWING }
const STORED_LANDING_SECONDS: float = 0.22
const LOADOUTS: Array[StringName] = [&"dao", &"spear", &"crossbow", &"shield", &"dao_shield"]
@export_range(0.05, 2.0, 0.01) var transition_seconds: float = 0.4
@export var use_gameplay_loadout: bool = false
var state: State = State.READY
var requested_loadout: StringName = &"dao"
var displayed_loadout: StringName = &"dao"
var elapsed: float = 0.0
var manual_stow: bool = false
var return_to_ground_pending: bool = false
var release_before_regrab: bool = false
var restored_swing_point: int = -1
var landing_recovery_left: float = 0.0
var actor: SandboxPlayer

func _ready() -> void:
	actor = get_parent()
	actor.respawned.connect(reset)
	actor.landed.connect(_on_landed)
	if use_gameplay_loadout:
		requested_loadout = &"dao_shield"
		reset()

func reset() -> void:
	state = State.READY
	displayed_loadout = requested_loadout
	elapsed = 0
	manual_stow = false
	return_to_ground_pending = false
	release_before_regrab = false
	restored_swing_point = -1
	landing_recovery_left = 0.0

func _on_landed() -> void:
	if use_gameplay_loadout and state == State.SECURED:
		landing_recovery_left = STORED_LANDING_SECONDS

func select_loadout(id: StringName) -> bool:
	if id not in LOADOUTS:
		return false
	requested_loadout = id
	return true

func request_stow() -> void:
	manual_stow = true

func request_draw() -> void:
	manual_stow = false

func hands_free() -> bool:
	return state == State.SECURED

func traversal_allowed() -> bool:
	return hands_free() and not release_before_regrab

func secure_for_grip() -> void:
	state = State.SECURED
	elapsed = 0.0
	return_to_ground_pending = true

func combat_allowed() -> bool:
	# No crossbow-melee or spear damage disguised as the old generic attack.
	return use_gameplay_loadout and state == State.READY

func storage_weight() -> float:
	match state:
		State.STOWING: return clampf(elapsed / transition_seconds, 0, 1)
		State.DRAWING: return 1.0 - clampf(elapsed / transition_seconds, 0, 1)
		State.SECURED: return 1.0
	return 0.0

func item_ids() -> Array[StringName]:
	return [&"dao", &"shield"] if displayed_loadout == &"dao_shield" else [displayed_loadout]

func advance(delta: float) -> void:
	landing_recovery_left = maxf(0.0, landing_recovery_left - delta) if actor.is_on_floor() else 0.0
	if actor.health.current_health <= 0 or actor.hurt_left > 0:
		return
	if use_gameplay_loadout and (actor.combat.phase != MeleeCombat.Phase.IDLE or actor.health.parry_left > 0.0 or actor.dash_left > 0.0):
		return
	var grab: bool = Input.is_action_pressed("grab") and not actor.input_locked
	var traversing: bool = actor.traversal.mode != TraversalMotor.Mode.FREE
	var swing_course: bool = use_gameplay_loadout and not actor.traversal.swing_points.is_empty()
	var nearby_point: int = actor.traversal.nearby_swing_point(TraversalMotor.SWING_APPROACH_RADIUS) if swing_course else -1
	if nearby_point != restored_swing_point:
		restored_swing_point = -1
	if not grab:
		release_before_regrab = false
	var airborne_with_stored_kit: bool = use_gameplay_loadout and not actor.is_on_floor() and state in [State.STOWING, State.SECURED]
	if traversing or airborne_with_stored_kit:
		return_to_ground_pending = true
	elif return_to_ground_pending and actor.is_on_floor():
		return_to_ground_pending = false
		release_before_regrab = grab
		restored_swing_point = nearby_point
		if use_gameplay_loadout and grab:
			actor.traversal.require_release = true
	var auto_stow: bool = grab and not release_before_regrab
	if swing_course:
		auto_stow = nearby_point >= 0 and nearby_point != restored_swing_point and not actor.input_locked
	elif use_gameplay_loadout and state in [State.READY, State.DRAWING]:
		auto_stow = auto_stow and actor.traversal.has_approach_surface(Input.get_axis("move_left", "move_right"), transition_seconds)
	var needs_stow: bool = manual_stow or auto_stow
	match state:
		State.READY:
			if needs_stow or requested_loadout != displayed_loadout:
				state = State.STOWING
				elapsed = 0
		State.STOWING:
			elapsed = minf(transition_seconds, elapsed + delta)
			if elapsed >= transition_seconds:
				state = State.SECURED
		State.SECURED:
			if not traversing and actor.is_on_floor() and not needs_stow and landing_recovery_left <= 0.0:
				# Selection is a demo profile swap, not a complete inventory transfer.
				displayed_loadout = requested_loadout
				state = State.DRAWING
				elapsed = 0
		State.DRAWING:
			if needs_stow:
				elapsed = transition_seconds - elapsed
				state = State.STOWING
			else:
				elapsed = minf(transition_seconds, elapsed + delta)
				if elapsed >= transition_seconds:
					state = State.READY
