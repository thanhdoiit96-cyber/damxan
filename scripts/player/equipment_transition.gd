class_name EquipmentTransition
extends Node
## Opt-in technical demo. Owns item attachment progress, never damage or movement.
enum State { READY, STOWING, SECURED, DRAWING }
const LOADOUTS: Array[StringName] = [&"dao", &"spear", &"crossbow", &"shield", &"dao_shield"]
@export_range(0.05, 2.0, 0.01) var transition_seconds: float = 0.4
var state: State = State.READY
var requested_loadout: StringName = &"dao"
var displayed_loadout: StringName = &"dao"
var elapsed: float = 0.0
var manual_stow: bool = false
var traversal_seen: bool = false
var release_before_regrab: bool = false
var actor: SandboxPlayer

func _ready() -> void:
	actor = get_parent()
	actor.ready.connect(func() -> void: actor.respawned.connect(reset))

func reset() -> void:
	state = State.READY
	displayed_loadout = requested_loadout
	elapsed = 0
	manual_stow = false
	traversal_seen = false
	release_before_regrab = false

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

func combat_allowed() -> bool:
	# No crossbow-melee or spear damage disguised as the old generic attack.
	return false

func storage_weight() -> float:
	match state:
		State.STOWING: return clampf(elapsed / transition_seconds, 0, 1)
		State.DRAWING: return 1.0 - clampf(elapsed / transition_seconds, 0, 1)
		State.SECURED: return 1.0
	return 0.0

func item_ids() -> Array[StringName]:
	return [&"dao", &"shield"] if displayed_loadout == &"dao_shield" else [displayed_loadout]

func advance(delta: float) -> void:
	if actor.health.current_health <= 0 or actor.hurt_left > 0:
		return
	var grab: bool = Input.is_action_pressed("grab") and not actor.input_locked
	var traversing: bool = actor.traversal.mode != TraversalMotor.Mode.FREE
	if not grab:
		release_before_regrab = false
	if traversing:
		traversal_seen = true
	elif traversal_seen and actor.is_on_floor():
		traversal_seen = false
		release_before_regrab = grab
	var needs_stow: bool = manual_stow or (grab and not release_before_regrab)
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
			if not traversing and actor.is_on_floor() and not needs_stow:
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
