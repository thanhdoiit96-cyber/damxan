extends Node2D

const AIR_ROLL_SECONDS: float = 0.32
const CLIMB_VISUAL_SCALE: float = 1.18
const STORED_VISUAL_SCALE: float = 1.08
const WALL_CONTACT_ATLAS_X: float = 18.5
const GROUND_CONTACT := preload("res://scripts/vfx/ground_contact.gd")
# Registration corrections for the drawn poses, in startup/active/recovery order.
const COMBO_FRAME_SCALE: Array[Vector3] = [
	Vector3.ONE,
	Vector3(1.075, 1.045, 1.04),
	Vector3(1.00, 1.01, 1.01),
]
# Each entry is the neck pivot in atlas-cell pixels and the local head scale.
const HEAD_POSES: Dictionary[StringName, Array] = {
	&"attack_2_right": [Vector3(56, 40, 1.11), Vector3(63, 35, 1.11), Vector3(63, 34, 1.11)],
	&"attack_2_left": [Vector3(69, 42, 1.11), Vector3(66, 37, 1.11), Vector3(65, 34, 1.11)],
	&"guard_right": [Vector3(66, 29, 0.89)],
	&"parry_right": [Vector3(58, 29, 0.89)],
	&"guard_left": [Vector3(64, 30, 0.89)],
	&"parry_left": [Vector3(59, 30, 0.89)],
}
const POSE_SCALE: Dictionary[StringName, float] = {
	&"walk_left": 0.96, &"walk_right": 0.96,
	&"run_left": 1.03, &"run_right": 1.03,
	&"hurt_left": 0.96,
	&"dead_left": 0.96, &"dead_right": 0.96,
	&"stored_dead_left": 0.94, &"stored_dead_right": 0.94,
}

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
var player_palette: ShaderMaterial
var head_adjustment: Vector3 = Vector3.ZERO
var weapon_swing: Node2D
var ground_contact: GROUND_CONTACT

func _ready() -> void:
	weapon_swing = preload("res://scripts/vfx/weapon_swing.gd").new()
	weapon_swing.name = "WeaponSwing"
	weapon_swing.z_index = 1
	weapon_swing.combat = actor.get_node("Combat")
	weapon_swing.hide()
	add_child(weapon_swing)
	ground_contact = GROUND_CONTACT.new()
	ground_contact.name = "GroundContact"
	ground_contact.actor = actor
	ground_contact.use_animation_steps = true
	add_child(ground_contact)
	sprite.frame_changed.connect(_on_stride_frame)
	actor.movement_event.connect(_movement)
	actor.landed.connect(_landed)
	actor.respawned.connect(_reset)
	var health := get_node("../Health") as HealthComponent
	health.parried.connect(_parry_confirmed)
	settings.changed.connect(_refresh_effects)
	if sprite.material is ShaderMaterial:
		player_palette = sprite.material.duplicate() as ShaderMaterial
		sprite.material = player_palette
		player_palette.set_shader_parameter("head_adjustment", head_adjustment)

func _on_stride_frame() -> void:
	var clip := String(sprite.animation)
	if (clip.begins_with("run_") or clip.begins_with("walk_")) and sprite.frame in [0, 2]:
		var foot := 19.0 if clip.begins_with("run_") else 15.0
		ground_contact.queue_step(-foot if clip.ends_with("_left") else foot)

func _refresh_effects() -> void:
	for effect in effects:
		if is_instance_valid(effect):
			effect.reduced = settings.values.reduced_flash

func _reset() -> void:
	ground_contact.reset_contact()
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

func _movement(kind: StringName) -> void:
	if kind == &"jump" and forced_clip == &"land":
		forced_left = 0.0
	if kind in [&"air_jump", &"wall_jump"]:
		forced_clip = kind
		forced_left = AIR_ROLL_SECONDS if kind == &"air_jump" else 0.24
		if kind == &"air_jump":
			air_jump_facing_left = actor.facing < 0
	if kind != &"jump":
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
	var aerial: bool = clip in [&"jump", &"fall", &"air_jump", &"land", &"wall_jump"]
	if aerial:
		var clip_facing_left: bool = air_jump_facing_left if clip == &"air_jump" else facing_left
		var pose: StringName = &"jump" if clip == &"wall_jump" else clip
		visible_clip = StringName(str(pose) + ("_left" if clip_facing_left else "_right"))
	var reaction_pose: bool = clip in [&"dash", &"hurt", &"dead"]
	if reaction_pose:
		visible_clip = StringName(str(clip) + ("_left" if facing_left else "_right"))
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
	var traversal_pose: bool = clip in [&"swing", &"wall_grip", &"wall_climb", &"ledge_hang", &"mantle"]
	var storage_clip: StringName = &""
	if traversal_pose:
		storage_clip = &"ledge_hang" if clip == &"swing" else clip
		if clip != &"swing":
			facing_left = actor.traversal.direction < 0
	elif equipped_traversal and clip in [&"hurt", &"dead"]:
		if equipment.storage_weight() >= 0.5:
			storage_clip = StringName("stored_" + str(clip))
	elif equipped_traversal:
		if clip == &"land" and equipment.landing_recovery_left > 0.0:
			storage_clip = &"stored_land"
		elif equipment.state == EquipmentTransition.State.SECURED:
			match clip:
				&"jump", &"wall_jump", &"dash": storage_clip = &"stored_jump"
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
	var directional: bool = storage_clip != &"" or aerial or combat_pose or reaction_pose or visible_clip in [&"idle", &"idle_left", &"walk_left", &"walk_right", &"run_left", &"run_right"]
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
	_update_head_pose(visible_clip)
	var storage_weight: float = 1.0 if traversal_pose else (equipment.storage_weight() if storage_clip != &"" else 0.0)
	var visual_scale: float = lerpf(1.0, STORED_VISUAL_SCALE, storage_weight) * POSE_SCALE.get(visible_clip, 1.0)
	if clip == &"attack" and actor.combat.combo_index < COMBO_FRAME_SCALE.size():
		visual_scale *= COMBO_FRAME_SCALE[actor.combat.combo_index][sprite.frame]
	if sprite.frame == 0 and visible_clip in [&"jump_right", &"air_jump_right"]:
		visual_scale *= 0.95
	elif storage_clip == &"stored_air_jump" and sprite.frame in [1, 3]:
		visual_scale *= 1.04
	_align_traversal_sprite(storage_clip, visual_scale)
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
	weapon_swing.visible = clip == &"attack"
	weapon_swing.reduced = reduced
	if weapon_swing.visible:
		weapon_swing.queue_redraw()
	match clip:
		&"parry": sprite.modulate = Color(0.88, 0.98, 1.0)
		&"hurt": sprite.modulate = Color(0.93, 0.85, 0.80) if reduced else Color(1.0, 0.76, 0.73)
		&"dead": sprite.modulate = Color(0.6, 0.6, 0.6)
		_: sprite.modulate = Color.WHITE

func _update_head_pose(visible_clip: StringName) -> void:
	if player_palette == null:
		return
	var adjustment := Vector3.ZERO
	if HEAD_POSES.has(visible_clip):
		var pose: Vector3 = HEAD_POSES[visible_clip][sprite.frame]
		var texture := sprite.sprite_frames.get_frame_texture(visible_clip, sprite.frame) as AtlasTexture
		if texture != null:
			var pivot: Vector2 = texture.region.position + Vector2(pose.x, pose.y)
			adjustment = Vector3(pivot.x, pivot.y, 1.0 - 1.0 / pose.z)
	if adjustment != head_adjustment:
		head_adjustment = adjustment
		player_palette.set_shader_parameter("head_adjustment", adjustment)

func _align_traversal_sprite(clip: StringName, visual_scale: float) -> void:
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
		var anchor_scale: float = CLIMB_VISUAL_SCALE
		var palm := Vector2(motor.direction * 16.0, -23.0 if motor.direction > 0 else -24.0)
		var contact: Vector2 = motor.edge
		if clip == &"mantle" and sprite.frame > 0:
			anchor_scale = lerpf(CLIMB_VISUAL_SCALE, STORED_VISUAL_SCALE, sprite.frame / 3.0)
			palm = Vector2(18.0 if motor.direction > 0 else -19.0, 12.0)
			contact.x += motor.direction * (4.0 if sprite.frame == 1 else 11.0)
		sprite.scale = Vector2.ONE * anchor_scale
		sprite.position = to_local(contact) - palm * anchor_scale
