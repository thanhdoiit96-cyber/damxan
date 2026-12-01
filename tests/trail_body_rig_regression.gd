extends SceneTree
var failures: int = 0
func _initialize() -> void:
	call_deferred("run")
func check(ok: bool, title: String) -> void:
	print(("PASS " if ok else "FAIL ") + title)
	if not ok:
		failures += 1
func ticks(count: int = 2) -> void:
	for i in range(count):
		await physics_frame
		await process_frame
func run() -> void:
	var lab: Node2D = load("res://scenes/levels/sandbox/equipment_sandbox.tscn").instantiate()
	root.add_child(lab)
	await ticks(6)
	var actor: SandboxPlayer = lab.player
	var rig: Node2D = actor.get_node("EquipmentPreview")
	check(rig.parts.size() == 17 and rig.parts.has(&"sash_tail") and rig.SOURCE.atlas != null, "painted rig loads calibrated source regions and separate sash tail")
	check(actor.get_node("CollisionShape2D").shape.size == Vector2(32, 64) and actor.scale == Vector2.ONE, "painted body preserves physical collider and actor scale")
	check(rig.gait == &"idle", "stationary body selects idle breathing loop")
	var registration_error: float = 0
	for id in rig.REGISTRATION.SEGMENTS:
		var data: Dictionary = rig.REGISTRATION.SEGMENTS[id]
		for endpoint in [Vector2(8, -22), Vector2(-9, -34), Vector2(0, -6)]:
			var start := Vector2(2, -40)
			var transform: Transform2D = rig.segment_transform(id, start, endpoint)
			registration_error = maxf(registration_error, (transform * data.a).distance_to(start))
			registration_error = maxf(registration_error, (transform * data.b).distance_to(endpoint))
	check(registration_error < 0.001, "painted source joint pivots map to both rendered segment endpoints")
	check(not lab.set_gait(&"unknown"), "unknown gait rejected")
	var state_before_view: int = lab.equipment.state
	lab.set_view_mode(&"wide")
	var wide: float = lab.get_node("Camera").zoom.y
	lab.set_view_mode(&"near")
	check(lab.get_node("Camera").zoom.y > wide and actor.scale == Vector2.ONE and lab.equipment.state == state_before_view, "larger near view changes framing without scaling collision or equipment state")
	var buttons_work: bool = true
	var modes: Array[StringName] = [&"slow_walk", &"walk", &"run"]
	for i in range(modes.size()):
		lab.get_node("HUD/Panel/GaitButtons").get_child(i).pressed.emit()
		buttons_work = buttons_work and lab.gait_mode == modes[i]
	check(buttons_work, "three UI buttons select their matching gait profiles")
	for mode in [&"slow_walk", &"walk", &"run"]:
		lab.set_gait(mode)
		actor.spawn_position = Vector2(220, 800)
		actor.respawn()
		await ticks(5)
		Input.action_press("move_right")
		await ticks(8)
		check(rig.gait == mode and absf(actor.velocity.x - actor.movement.run_speed) < 1, str(mode) + " uses distinct motor speed and matching gait")
		var previous: Array[Vector2] = [rig.foot_world(0), rig.foot_world(1)]
		var was_planted: Array[bool] = rig.planted.duplicate()
		var max_slide: float = 0
		var max_stretch: float = 0
		var samples: int = 0
		for i in range(24):
			await ticks(1)
			for foot in range(2):
				var hip: Vector2 = rig.hip_socket(foot == 0)
				var knee: Vector2 = rig._joint(hip, rig.feet[foot], rig.LEG_LENGTH, rig.LEG_LENGTH, -1)
				max_stretch = maxf(max_stretch, absf(knee.distance_to(rig.feet[foot]) - rig.LEG_LENGTH))
				if rig.planted[foot] and was_planted[foot]:
					max_slide = maxf(max_slide, previous[foot].distance_to(rig.foot_world(foot)))
					samples += 1
				previous[foot] = rig.foot_world(foot)
				was_planted[foot] = rig.planted[foot]
		check(samples > 8 and max_slide < 0.05, str(mode) + " stance foot remains planted in world space")
		check(max_stretch < 0.3, str(mode) + " leg segments keep calibrated lengths through actual stride")
		var phase: float = rig.cycle
		var clock: float = rig.clock
		lab.set_paused(true)
		await ticks(5)
		check(rig.cycle == phase and rig.clock == clock, str(mode) + " pause freezes animation phase and breathing clock")
		Input.action_release("move_right")
		lab.set_paused(false)
		await ticks(12)
		check(rig.gait == &"idle", str(mode) + " stops back into idle")
		actor.respawn()
		await ticks(5)
		var old_feet: Array[Vector2] = rig.feet.duplicate()
		var old_knees: Array[Vector2] = rig.knees.duplicate()
		var max_foot_step: float = 0
		var max_knee_step: float = 0
		Input.action_press("move_right")
		for frame in range(80 if mode != &"run" else 55):
			if frame == (60 if mode != &"run" else 35):
				Input.action_release("move_right")
			await ticks(1)
			for leg in range(2):
				max_foot_step = maxf(max_foot_step, rig.feet[leg].distance_to(old_feet[leg]))
				max_knee_step = maxf(max_knee_step, rig.knees[leg].distance_to(old_knees[leg]))
			old_feet = rig.feet.duplicate()
			old_knees = rig.knees.duplicate()
		print("METRIC ", mode, " max foot/knee local step at 60Hz: ", max_foot_step, " / ", max_knee_step)
		check(max_foot_step < 10 and max_knee_step < 10, str(mode) + " full stride and stop avoid joint position jumps")
	for id in EquipmentTransition.LOADOUTS:
		lab.equipment.select_loadout(id)
		actor.respawn()
		await ticks(5)
		var hands: Array[Vector2] = rig.hand_targets()
		var valid: bool = hands[0].is_equal_approx(rig.item_position(&"dao")) if id == &"dao" else true
		if id in [&"spear", &"crossbow"]:
			valid = hands[0].is_equal_approx(rig.item_position(id)) and hands[1].distance_to(hands[0]) > 5
		if id in [&"shield", &"dao_shield"]:
			valid = hands[1].is_equal_approx(rig.item_position(&"shield"))
		check(valid, str(id) + " hands follow item grip anchors")
		var contact_error: float = 0
		var max_reach: float = 0
		var max_hand_step: float = 0
		var prior: Array[Vector2] = rig.hand_targets()
		lab.equipment.request_stow()
		for frame in range(60):
			if frame == 30:
				lab.equipment.request_draw()
			await ticks(1)
			var targets: Array[Vector2] = rig.hand_targets()
			for arm in range(2):
				var pose: Dictionary = rig.hand_pose(arm, targets[arm])
				var part: StringName = &"hand_near" if arm == 0 else &"hand_far"
				var transform: Transform2D = rig.hand_transform(part, pose)
				var source: Dictionary = rig.REGISTRATION.HANDS[part]
				contact_error = maxf(contact_error, (transform * source.wrist).distance_to(pose.wrist))
				contact_error = maxf(contact_error, (transform * source.grip).distance_to(targets[arm]))
				max_reach = maxf(max_reach, rig.shoulder_socket(arm == 1).distance_to(pose.wrist))
				max_hand_step = maxf(max_hand_step, targets[arm].distance_to(prior[arm]))
			prior = targets
		print("METRIC ", id, " hand registration/reach/step: ", contact_error, " / ", max_reach, " / ", max_hand_step)
		check(contact_error < 0.001 and max_reach <= rig.ARM_LENGTH * 2 + 0.1 and max_hand_step < 6, str(id) + " rendered wrist and grip stay connected through stow and draw")
	lab.set_gait(&"slow_walk")
	actor.facing = -1
	await ticks(3)
	check(rig.scale.x == -1 and actor.scale.x == 1, "facing mirrors painted body without flipping collision")
	var natural_bend: bool = true
	for leg in range(2):
		var expected: Vector2 = rig._joint(rig.hip_socket(leg == 0), rig.feet[leg], rig.LEG_LENGTH, rig.LEG_LENGTH, -1)
		natural_bend = natural_bend and expected.distance_to(rig.knees[leg]) < 0.001
	check(natural_bend, "turning preserves anatomical knee bend instead of choosing the reverse IK branch")
	actor.respawn()
	await ticks(5)
	check(rig.gait == &"idle" and not rig.was_moving, "retry clears planted gait and animation state")
	var normal: SandboxPlayer = load("res://scenes/player/player.tscn").instantiate()
	root.add_child(normal)
	check(normal.movement.run_speed == 260 and normal.equipment == null, "lab speeds do not mutate shared player resource")
	normal.queue_free()
	actor.facing = 1
	actor.spawn_position = Vector2(628, 800)
	actor.respawn()
	await ticks(5)
	Input.action_press("grab")
	Input.action_press("climb_up")
	var saw_mantle: bool = false
	var max_arm_reach: float = 0
	for i in range(180):
		await ticks(1)
		if actor.traversal.mode in [TraversalMotor.Mode.HANG, TraversalMotor.Mode.MANTLE]:
			var hands: Array[Vector2] = rig.hand_targets()
			for arm in range(2):
				max_arm_reach = maxf(max_arm_reach, rig.shoulder_socket(arm == 1).distance_to(hands[arm]))
		saw_mantle = saw_mantle or actor.traversal.mode == TraversalMotor.Mode.MANTLE
	Input.action_release("grab")
	Input.action_release("climb_up")
	check(saw_mantle and max_arm_reach <= rig.ARM_LENGTH * 2 + 0.5, "ledge and mantle keep contacts within natural arm reach")
	lab.queue_free()
	await ticks()
	print("Failures: ", failures)
	quit(1 if failures else 0)
