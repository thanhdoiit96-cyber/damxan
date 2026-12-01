extends Camera2D

@export var target: SandboxPlayer
@export var look_ahead: float = 100.0

func _ready() -> void:
	target.respawned.connect(_snap_to_target)
	_snap_to_target()

func _process(delta: float) -> void:
	global_position = target.global_position + Vector2(0, -150)
	offset.x = lerpf(offset.x, target.facing * look_ahead, 1.0 - exp(-5.0 * delta))

func _snap_to_target() -> void:
	global_position = target.global_position + Vector2(0, -150)
	offset = Vector2.ZERO
	reset_smoothing()
