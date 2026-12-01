extends Node2D

@onready var actor: CharacterBody2D = get_parent()
@onready var settings: Node = get_node("/root/GameSettings")
@onready var sprite: AnimatedSprite2D = $Sprite
var forced_clip: StringName = &""
var forced_left: float = 0.0
var dust_left: float = 0.0
var effects: Array[Node2D] = []

func _ready() -> void:
	actor.movement_event.connect(_movement)
	actor.landed.connect(_landed)
	actor.respawned.connect(_reset)
	settings.changed.connect(_refresh_effects)

func _refresh_effects() -> void:
	for effect in effects:
		if is_instance_valid(effect):
			effect.reduced = settings.values.reduced_flash

func _reset() -> void:
	forced_left = 0
	forced_clip = &""
	for effect in effects:
		if is_instance_valid(effect):
			effect.queue_free()
	effects.clear()

func _landed() -> void:
	forced_clip = &"land"
	forced_left = 0.12
	_burst(&"land")

func _movement(kind: StringName) -> void:
	if kind in [&"air_jump", &"wall_jump"]:
		forced_clip = kind
		forced_left = 0.24
	_burst(kind)

func _burst(kind: StringName) -> void:
	for index in range(effects.size() - 1, -1, -1):
		if not is_instance_valid(effects[index]):
			effects.remove_at(index)
	if effects.size() >= 10:
		return
	var effect: Node2D = preload("res://scripts/vfx/traversal_burst.gd").new()
	effect.kind = kind
	effect.reduced = settings.values.reduced_flash
	actor.get_parent().add_child(effect)
	effect.global_position = actor.global_position + (Vector2(actor.facing * 18, -40) if kind in [&"wall_grip", &"ledge_hang", &"climb"] else Vector2.ZERO)
	effects.append(effect)

func _process(delta: float) -> void:
	forced_left = maxf(0, forced_left - delta)
	dust_left = maxf(0, dust_left - delta)
	var clip: StringName = actor.animation_state()
	if forced_left > 0 and clip not in [&"hurt", &"dead", &"attack", &"parry", &"wall_grip", &"wall_climb", &"ledge_hang", &"mantle"]:
		clip = forced_clip
	if sprite.animation != clip:
		sprite.play(clip)
	sprite.flip_h = actor.facing < 0
	sprite.speed_scale = clampf(absf(actor.velocity.x) / actor.movement.run_speed, 0.6, 1.4) if clip == &"run" else 1.0
	if clip == &"attack":
		sprite.pause()
		sprite.frame = clampi(int(actor.combat.phase) - 1, 0, 2)
	elif clip == &"mantle":
		sprite.pause()
		sprite.frame = clampi(int(4 * actor.traversal.mantle_elapsed / actor.movement.mantle_seconds), 0, 3)
	elif not sprite.is_playing() and clip != &"dead":
		sprite.play()
	if clip in [&"wall_climb", &"dash"] and dust_left <= 0:
		_burst(&"climb" if clip == &"wall_climb" else &"dash")
		dust_left = 0.16
	var reduced: bool = settings.values.reduced_flash
	sprite.modulate = Color(0.4, 0.85, 1.0) if clip == &"parry" else ((Color(0.75, 0.5, 0.4) if reduced else Color(1.0, 0.4, 0.4)) if clip == &"hurt" else (Color(0.6, 0.6, 0.6) if clip == &"dead" else Color.WHITE))
