extends Camera2D

@export var target: SandboxPlayer
var base_look_ahead: float = 0.0
@export var look_ahead: float = 100.0
@export var vertical_lead: float = 150.0

func _ready() -> void:
	target.respawned.connect(_snap_to_target)
	_snap_to_target()

func _process(delta: float) -> void:
	global_position = target.global_position + Vector2(0, -vertical_lead)
	base_look_ahead = lerpf(base_look_ahead, target.facing * look_ahead, 1.0 - exp(-5.0 * delta))
	var shake: Vector2 = get_meta("shake_offset", Vector2.ZERO)
	offset = Vector2(base_look_ahead, 0) + shake
	set_meta("shake_applied", shake)

func _snap_to_target() -> void:
	global_position = target.global_position + Vector2(0, -vertical_lead)
	base_look_ahead = 0.0
	set_meta("shake_offset", Vector2.ZERO)
	set_meta("shake_applied", Vector2.ZERO)
	offset = Vector2.ZERO
	reset_smoothing()
