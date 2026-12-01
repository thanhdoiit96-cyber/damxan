extends Camera2D

func _process(_delta: float) -> void:
	offset = get_meta("shake_offset", Vector2.ZERO)
	set_meta("shake_applied", offset)
