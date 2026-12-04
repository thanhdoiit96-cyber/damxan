extends SceneTree
var failures: int = 0
var arena: Node2D
var progress: TutorialProgress

func _initialize() -> void:
	call_deferred("_run")

func ticks(count: int) -> void:
	for i in range(count):
		await physics_frame
		await process_frame

func check(ok: bool, label: String) -> void:
	print(("PASS " if ok else "FAIL ") + label)
	if not ok:
		failures += 1

func full_context() -> Dictionary:
	return {"alive": true, "grounded": true, "player_x": 9999, "enemies_defeated": true, "traversal_complete": true, "boss_defeated": true}

func fixture_lesson(index: int) -> void:
	progress.lesson_index = index
	progress.proofs.clear()
	progress.completed = false
	arena._apply_lesson()

func action(name: String) -> InputEventAction:
	var event := InputEventAction.new()
	event.action = name
	event.pressed = true
	return event

func _run() -> void:
	var director := TutorialProgress.new()
	director.flow = load("res://data/tutorial/grove_tutorial.tres")
	root.add_child(director)
	check(director.flow.lessons.size() == 7, "seven data-driven tutorial lessons")
	director.record_event(&"combo_finisher")
	check(not director.evaluate({"alive": true, "grounded": false, "player_x": 300}), "position goal requires standing on ground")
	check(not director.evaluate({"alive": false, "grounded": true, "player_x": 300}), "dead player cannot advance")
	check(director.evaluate(full_context()) and director.lesson_index == 1, "move lesson advances exactly once")
	check(not director.proofs.has(&"combo_finisher"), "earlier events cannot skip later lessons")
	check(not director.evaluate(full_context()), "combo lesson requires finisher proof")
	paused = true
	director.record_event(&"combo_finisher")
	check(not director.proofs.has(&"combo_finisher") and not director.evaluate(full_context()), "paused tutorial neither records nor advances")
	paused = false
	director.record_event(&"combo_finisher")
	director.evaluate(full_context())
	check(director.completed_ids.size() == 2 and director.lesson().id == &"double_jump", "completed lessons retain stable IDs")
	director.record_event(&"air_jump")
	director.capture_checkpoint(&"saved_section")
	director.proofs.clear()
	director.retry_current()
	check(director.proofs.has(&"air_jump"), "checkpoint snapshot restores current lesson proof")
	director.evaluate(full_context())
	director.retry_current()
	check(not director.proofs.has(&"air_jump") and director.lesson().id == &"parry", "retry cannot restore proof from a prior lesson")
	for i in range(4):
		for event in director.lesson().required_events:
			director.record_event(event)
		director.evaluate(full_context())
	check(director.completed and director.completed_ids.size() == 7, "all required lessons complete the tutorial")
	check(not director.evaluate(full_context()) and director.completed_ids.size() == 7, "completion is idempotent")
	director.queue_free()
	arena = load("res://scenes/levels/tutorial/guided_tutorial.tscn").instantiate()
	root.add_child(arena)
	if arena.story.opened:
		arena.story.skip_button.pressed.emit()
	progress = arena.progress
	await ticks(30)
	check(not arena.partner.visible and not arena.brute.visible and not arena.tutorial_boss.visible, "later encounters stay inactive during movement lesson")
	check(not arena.gates[0].opened and not arena.gates[0].is_in_group("climbable"), "lesson gate is solid and non-climbable")
	check(arena.gates[1].opened and not arena.get_node("TrainingDummy").visible, "future gates and lesson targets do not clutter the introduction")
	var origin: Vector2 = arena.player.position
	arena._unhandled_input(action("traversal_demo"))
	arena._unhandled_input(action("encounter"))
	arena._unhandled_input(action("boss_sandbox"))
	arena._unhandled_input(action("interact"))
	check(arena.player.position == origin and progress.lesson_index == 0, "lab shortcuts cannot skip guided lessons")
	arena.player.position = Vector2(265, 900)
	await ticks(4)
	check(progress.lesson_index == 1 and arena.gates[0].opened, "walking to marker opens first gate")
	check(arena.gates[0].collider.disabled, "opened gate disables collider")
	check(arena.player.spawn_position == Vector2(260, 900), "checkpoint activates after player reaches it")
	var fake := DamageEvent.new()
	fake.target_id = arena.get_node("TrainingDummy/Health").get_instance_id()
	var practice_health: HealthComponent = arena.get_node("TrainingDummy/Health")
	fake.damage = practice_health.max_health
	fake.source_id = arena.player.combat.get_instance_id()
	fake.attack_instance_id = 1
	check(practice_health.receive(fake) and practice_health.current_health == 1.0, "incomplete combo cannot destroy the tutorial target")
	fake.tags = [&"melee", &"combo_1"]
	arena._combat_proof(fake)
	check(not progress.proofs.has(&"combo_finisher"), "light hit alone does not satisfy combo objective")
	fake.tags = [&"melee", &"combo_3"]
	arena._combat_proof(fake)
	check(not progress.proofs.has(&"combo_finisher"), "third strike alone does not satisfy combo objective")
	arena.player.combat.combo_hit_count = 3
	arena._combat_proof(fake)
	await ticks(32)
	check(progress.lesson().id == &"double_jump", "three confirmed strikes satisfy combo objective")
	fixture_lesson(3)
	await ticks(1)
	var attack := DamageEvent.new()
	attack.source_id = 987
	attack.target_id = arena.partner.health.get_instance_id()
	attack.attack_instance_id = 1
	attack.damage = 999
	check(not arena.partner.health.receive(attack) and arena.partner.health.current_health == 100, "parry partner cannot be killed before lesson proof")
	check(arena.partner.visible and not arena.brute.visible, "parry lesson exposes only one partner")
	var parry_section: TutorialLesson = progress.lesson()
	check(arena.partner.home.x > parry_section.checkpoint_position.x and arena.partner.home.x < parry_section.gate_x, "parry partner spawns between the checkpoint and the locked gate")
	var parry := DamageEvent.new()
	parry.source_id = arena.partner.combat.get_instance_id()
	arena._parry_proof(parry)
	await ticks(1)
	check(progress.lesson().id == &"encounter" and arena.brute.visible, "parry success unlocks mixed encounter")
	check(arena.brute == arena.get_node("SandboxGuard2") and arena.brute.home.x > parry_section.gate_x and arena.brute.home.x < progress.lesson().gate_x, "authored boar spawns inside the mixed encounter")
	check(arena.partner.health.invulnerability_left == 0 and arena.partner.coordinator == arena.coordinator, "mixed encounter restores damage and attack coordination")
	fixture_lesson(5)
	arena._movement_proof(&"mantle")
	check(not progress.proofs.has(&"swing_grip"), "old mantle input does not prove a swing")
	arena._movement_proof(&"swing_grip")
	arena.player.spawn_position = Vector2(5100, 860)
	arena._activate_checkpoint(&"canopy_rest", Vector2(5100, 860))
	arena.player.respawn()
	check(progress.proofs.has(&"swing_grip") and progress.lesson_index == 5, "retry retains demonstrated swing at a later checkpoint")
	check(arena.player.position == Vector2(5100, 860), "retry uses current section without returning to entry")
	arena.player.health.current_health = 40
	arena._activate_checkpoint(&"canopy_rest", Vector2(5100, 860))
	check(arena.player.health.current_health == 40, "standing at an activated checkpoint does not refill health repeatedly")
	fixture_lesson(6)
	check(arena.tutorial_boss.state == SandboxBoss.State.DORMANT and not arena.boss_fight_started, "boss lesson waits for E before attacking")
	arena.start_boss()
	check(progress.proofs.has(&"boss_started"), "boss start is recorded in checkpoint proof")
	arena.player.spawn_position = Vector2(6000, 860)
	arena.tutorial_boss.health.invulnerability_left = 0
	var threshold := DamageEvent.new()
	threshold.source_id = 986
	threshold.target_id = arena.tutorial_boss.health.get_instance_id()
	threshold.attack_instance_id = 1
	threshold.damage = 160
	arena.tutorial_boss.health.receive(threshold)
	check(arena.tutorial_boss.phase_number == 2, "integrated boss retains two-phase logic")
	arena.player.respawn()
	check(progress.lesson_index == 6 and arena.tutorial_boss.phase_number == 1 and arena.player.position == Vector2(6000, 860), "boss retry restores boss while retaining lesson")
	threshold.attack_instance_id = 2
	threshold.damage = 1000
	arena.tutorial_boss.health.receive(threshold)
	await ticks(46)
	if arena.story.opened:
		arena.story.skip_button.pressed.emit()
	check(progress.completed and arena.completion_panel.visible, "boss defeat opens completion panel")
	check(arena.player.process_mode == Node.PROCESS_MODE_DISABLED, "completion freezes player gameplay")
	check(root.gui_get_focus_owner() == arena.stream_button, "completion and chapter transition are keyboard accessible")
	print("Failures: ", failures)
	arena.queue_free()
	await process_frame
	quit(1 if failures else 0)
