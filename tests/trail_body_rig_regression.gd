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
	check(rig.parts.size() == 16 and rig.SOURCE.atlas != null, "painted rig loads sixteen shared source parts")
	check(actor.get_node("CollisionShape2D").shape.size == Vector2(32, 64) and actor.scale == Vector2.ONE, "painted body preserves physical collider and actor scale")
	check(rig.gait == &"idle", "stationary body selects idle breathing loop")
	check(not lab.set_gait(&"unknown"), "unknown gait rejected")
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
		var samples: int = 0
		for i in range(24):
			await ticks(1)
			for foot in range(2):
				if rig.planted[foot] and was_planted[foot]:
					max_slide = maxf(max_slide, previous[foot].distance_to(rig.foot_world(foot)))
					samples += 1
				previous[foot] = rig.foot_world(foot)
				was_planted[foot] = rig.planted[foot]
		check(samples > 8 and max_slide < 0.05, str(mode) + " stance foot remains planted in world space")
		var phase: float = rig.cycle
		var clock: float = rig.clock
		lab.set_paused(true)
		await ticks(5)
		check(rig.cycle == phase and rig.clock == clock, str(mode) + " pause freezes animation phase and breathing clock")
		Input.action_release("move_right")
		lab.set_paused(false)
		await ticks(12)
		check(rig.gait == &"idle", str(mode) + " stops back into idle")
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
	lab.set_gait(&"slow_walk")
	actor.facing = -1
	await ticks(3)
	check(rig.scale.x == -1 and actor.scale.x == 1, "facing mirrors painted body without flipping collision")
	actor.respawn()
	await ticks(5)
	check(rig.gait == &"idle" and not rig.was_moving, "retry clears planted gait and animation state")
	var normal: SandboxPlayer = load("res://scenes/player/player.tscn").instantiate()
	root.add_child(normal)
	check(normal.movement.run_speed == 260 and normal.equipment == null, "lab speeds do not mutate shared player resource")
	normal.queue_free()
	lab.queue_free()
	await ticks()
	print("Failures: ", failures)
	quit(1 if failures else 0)
