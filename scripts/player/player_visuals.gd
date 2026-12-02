extends Node2D

const AIR_ROLL_SECONDS: float = 0.32
const CLIMB_VISUAL_SCALE: float = 1.18
const STORED_VISUAL_SCALE: float = 1.08
const WALL_CONTACT_ATLAS_X: float = 18.5

@onready var actor: CharacterBody2D = get_parent()
@onready var settings: Node = get_node("/root/GameSettings")
@onready var sprite: AnimatedSprite2D = $Sprite
@onready var sprite_rest_position: Vector2 = sprite.position
var forced_clip: StringName = &""
var air_jump_facing_left: bool = false
var forced_left: float = 0.0
var dust_left: float = 0.0
var parry_pose_left: float = 0.0
var effects: Array[Node2D] = []

func _ready() -> void:
	actor.movement_event.connect(_movement)
	actor.landed.connect(_landed)
	actor.respawned.connect(_reset)
	var health := get_node("../Health") as HealthComponent
	health.parried.connect(_parry_confirmed)
	settings.changed.connect(_refresh_effects)

func _refresh_effects() -> void:
	for effect in effects:
		if is_instance_valid(effect):
			effect.reduced = settings.values.reduced_flash

func _reset() -> void:
	forced_left = 0
	parry_pose_left = 0.0
	forced_clip = &""
	for effect in effects:
		if is_instance_valid(effect):
			effect.queue_free()
	effects.clear()

func _parry_confirmed(_event: DamageEvent) -> void:
	parry_pose_left = 0.14

func _landed() -> void:
	forced_clip = &"land"
	var equipment := actor.equipment as EquipmentTransition
	var landing_stored: bool = equipment != null and equipment.use_gameplay_loadout and equipment.hands_free()
	forced_left = EquipmentTransition.STORED_LANDING_SECONDS if landing_stored else 0.18
	_burst(&"land")

func _movement(kind: StringName) -> void:
	if kind == &"jump" and forced_clip == &"land":
		forced_left = 0.0
	if kind in [&"air_jump", &"wall_jump"]:
		forced_clip = kind
		forced_left = AIR_ROLL_SECONDS if kind == &"air_jump" else 0.24
		if kind == &"air_jump":
			air_jump_facing_left = actor.facing < 0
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
	parry_pose_left = maxf(0, parry_pose_left - delta)
	var clip: StringName = actor.animation_state()
	if parry_pose_left > 0.0 and clip in [&"idle", &"guard", &"parry"]:
		clip = &"parry"
	if forced_left > 0 and clip not in [&"hurt", &"dead", &"attack", &"parry", &"guard", &"wall_grip", &"wall_climb", &"ledge_hang", &"mantle", &"swing"]:
		clip = forced_clip
	var visible_clip := clip
	var facing_left: bool = actor.facing < 0
	if clip == &"idle" and facing_left:
		visible_clip = &"idle_left"
	elif clip == &"run":
		visible_clip = &"run_left" if facing_left else &"run_right"
	var aerial: bool = clip in [&"jump", &"fall", &"air_jump", &"land"]
	if aerial:
		var clip_facing_left: bool = air_jump_facing_left if clip == &"air_jump" else facing_left
		visible_clip = StringName(str(clip) + ("_left" if clip_facing_left else "_right"))
	var combat_pose: bool = clip in [&"attack", &"guard", &"parry"]
	if combat_pose:
		var pose: String = str(clip)
		var facing: float = actor.health.guard_facing
		if clip == &"attack":
			pose = "attack_%d" % (actor.combat.combo_index + 1)
			facing = actor.combat.direction
		visible_clip = StringName(pose + ("_left" if facing < 0.0 else "_right"))
	var equipment := actor.equipment as EquipmentTransition
	var equipped_traversal: bool = equipment != null and equipment.use_gameplay_loadout and equipment.state != EquipmentTransition.State.READY
	var storage_clip: StringName = &""
	if equipped_traversal and clip not in [&"hurt", &"dead"]:
		if clip == &"swing":
			storage_clip = &"ledge_hang"
		elif clip in [&"wall_grip", &"wall_climb", &"ledge_hang", &"mantle"]:
			storage_clip = clip
			facing_left = actor.traversal.direction < 0
		elif clip == &"land" and equipment.landing_recovery_left > 0.0:
			storage_clip = &"stored_land"
		elif equipment.state == EquipmentTransition.State.SECURED:
			match clip:
				&"jump": storage_clip = &"stored_jump"
				&"fall": storage_clip = &"stored_fall"
				&"air_jump":
					storage_clip = &"stored_air_jump"
					facing_left = air_jump_facing_left
				_: storage_clip = &"stored"
		else:
			storage_clip = &"stow"
	if storage_clip != &"":
		visible_clip = StringName(str(storage_clip) + ("_left" if facing_left else "_right"))
	if sprite.animation != visible_clip:
		sprite.play(visible_clip)
	var directional: bool = storage_clip != &"" or aerial or combat_pose or visible_clip in [&"idle", &"idle_left", &"walk_left", &"walk_right", &"run_left", &"run_right"]
	sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST if directional else CanvasItem.TEXTURE_FILTER_PARENT_NODE
	sprite.flip_h = facing_left and not directional
	sprite.speed_scale = clampf(absf(actor.velocity.x) / actor.movement.run_speed, 0.6, 1.4) if clip == &"run" else 1.0
	if storage_clip == &"stow":
		sprite.pause()
		sprite.frame = mini(1, int(2.0 * equipment.storage_weight()))
	elif storage_clip == &"stored_land":
		sprite.pause()
		var progress: float = 1.0 - equipment.landing_recovery_left / EquipmentTransition.STORED_LANDING_SECONDS
		sprite.frame = mini(2, int(3.0 * progress))
	elif clip == &"attack":
		sprite.pause()
		sprite.frame = clampi(int(actor.combat.phase) - 1, 0, 2)
	elif clip == &"mantle":
		sprite.pause()
		sprite.frame = clampi(int(4 * actor.traversal.mantle_elapsed / actor.movement.mantle_seconds), 0, 3)
	elif not sprite.is_playing() and clip not in [&"dead", &"jump", &"air_jump", &"land"]:
		sprite.play()
	var storage_weight: float = equipment.storage_weight() if storage_clip != &"" else 0.0
	_align_traversal_sprite(storage_clip, storage_weight)
	sprite.rotation = 0.0
	if clip == &"swing":
		var hand: Vector2 = to_local(actor.traversal.swing_hand_position())
		var palm := Vector2(16.0 if not facing_left else -16.0, -23.0 if not facing_left else -24.0)
		sprite.scale = Vector2.ONE * CLIMB_VISUAL_SCALE
		sprite.rotation = -actor.traversal.swing_angle * 0.38
		sprite.position = hand - palm.rotated(sprite.rotation) * CLIMB_VISUAL_SCALE
	if clip in [&"wall_climb", &"dash"] and dust_left <= 0:
		_burst(&"climb" if clip == &"wall_climb" else &"dash")
		dust_left = 0.16
	var reduced: bool = settings.values.reduced_flash
	sprite.modulate = Color(0.88, 0.98, 1.0) if clip == &"parry" else ((Color(0.75, 0.5, 0.4) if reduced else Color(1.0, 0.4, 0.4)) if clip == &"hurt" else (Color(0.6, 0.6, 0.6) if clip == &"dead" else Color.WHITE))

func _align_traversal_sprite(clip: StringName, storage_weight: float) -> void:
	var visual_scale: float = lerpf(1.0, STORED_VISUAL_SCALE, storage_weight)
	sprite.scale = Vector2.ONE * visual_scale
	sprite.position = sprite_rest_position
	if clip != &"stored_air_jump":
		sprite.position.y *= visual_scale
	var motor: TraversalMotor = actor.traversal
	if clip in [&"wall_grip", &"wall_climb"] and motor.mode == TraversalMotor.Mode.WALL:
		sprite.scale = Vector2.ONE * CLIMB_VISUAL_SCALE
		sprite.position.x = to_local(Vector2(motor.wall_contact_x, actor.global_position.y)).x - motor.direction * WALL_CONTACT_ATLAS_X * CLIMB_VISUAL_SCALE
		# Keep the foot baseline as the body grows around the wall grip pose.
		sprite.position.y = sprite_rest_position.y * CLIMB_VISUAL_SCALE
	elif (clip == &"ledge_hang" and motor.mode == TraversalMotor.Mode.HANG) or (clip == &"mantle" and sprite.frame < 3):
		sprite.scale = Vector2.ONE * CLIMB_VISUAL_SCALE
		var palm := Vector2(motor.direction * 16.0, -23.0 if motor.direction > 0 else -24.0)
		var contact: Vector2 = motor.edge
		if clip == &"mantle" and sprite.frame > 0:
			palm = Vector2(18.0 if motor.direction > 0 else -19.0, 12.0)
			contact.x += motor.direction * (4.0 if sprite.frame == 1 else 11.0)
		sprite.position = to_local(contact) - palm * CLIMB_VISUAL_SCALE
