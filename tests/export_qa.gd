extends Node
var failures: int = 0

func _ready() -> void:
	call_deferred("run")

func check(ok: bool, title: String) -> void:
	print(("PASS " if ok else "FAIL ") + title)
	if not ok:
		failures += 1

func ticks(count: int) -> void:
	for i in range(count):
		await get_tree().physics_frame
		await get_tree().process_frame

func run() -> void:
	var session: Node = get_node("/root/RunSession")
	var path: String = ""
	var screenshot: String = ""
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--qa-save="):
			path = arg.trim_prefix("--qa-save=")
		if arg.begins_with("--qa-screenshot="):
			screenshot = arg.trim_prefix("--qa-screenshot=")
	if path.is_empty() or not OS.has_feature("export_qa"):
		get_tree().quit(2)
		return
	session.file_path = path
	session.persistence_enabled = true
	var controls: Node = get_node("/root/InputBindings")
	controls.file_path = path + ".controls.cfg"
	var writing: bool = "--qa-write" in OS.get_cmdline_user_args()
	if not writing:
		check(session.load_progress() == OK, "export loads save from previous process")
		check(controls.load_bindings() == OK and controls.label(&"jump") == "H", "export loads custom keyboard binding")
	var level: Node2D = load("res://scenes/levels/tutorial/guided_tutorial.tscn").instantiate()
	get_tree().root.add_child(level)
	check(level.player != null and level.has_node("EditTerrain/Goals/move"), "export contains player and authored lesson goals")
	check(level.partner.get_node("Visuals").role == &"guard" and level.tutorial_boss.get_node("Visuals").role == &"boss", "export contains opponent visuals")
	if writing:
		level.progress.furthest_lesson_index = 5
		for i in range(5):
			level.progress.completed_ids.append(level.tutorial_flow.lessons[i].id)
		level.visit_unlocked_section(&"lesson/traversal")
		level.progress.record_event(&"swing_grip")
		level._activate_checkpoint(&"canopy_rest", Vector2(5100, 860))
		session.unlock_scene(&"laboratory")
		session.unlock_lab(&"grove")
		level.store_recovery_state()
		check(session.save_error == OK and FileAccess.file_exists(path), "export writes checkpoint save")
	else:
		check(level.progress.lesson_index == 5 and level.player.spawn_position == Vector2(5100, 860), "export resumes Grove checkpoint")
		check(level.progress.completed_ids.size() == 5 and session.unlocked_lab_sections.has(&"grove"), "export preserves completed lessons and unlocks")
	level.player.fail()
	await ticks(30)
	var menu: Node = level.get_node("FailureMenu")
	check(menu.opened and get_tree().paused, "export defeat opens recovery and pauses world")
	menu.retry_checkpoint()
	await ticks(2)
	check(level.player.health.current_health > 0 and not get_tree().paused, "export checkpoint retry restores player")
	var start_x: float = level.player.position.x
	Input.action_press("move_right")
	await ticks(6)
	Input.action_release("move_right")
	check(level.player.position.x > start_x + 1, "export accepts movement input")
	Input.action_press("jump")
	await ticks(1)
	Input.action_release("jump")
	await ticks(5)
	Input.action_press("jump")
	await ticks(1)
	Input.action_release("jump")
	check(level.player.air_jumps_left == 0 and level.player.velocity.y < 0, "export supports double jump")
	level.player.respawn()
	await ticks(2)
	check(controls.rebind(&"jump", 0, KEY_H) and controls.save_error == OK, "export saves keyboard binding")
	var settings: Node = level.get_node("SettingsMenu")
	settings.open_menu()
	settings._open_keys()
	check(settings.keys_open and settings.key_buttons.size() == controls.ACTIONS.size(), "export contains keyboard settings")
	settings.close_menu()
	if not screenshot.is_empty() and DisplayServer.get_name() != "headless":
		await RenderingServer.frame_post_draw
		check(get_viewport().get_texture().get_image().save_png(screenshot) == OK, "export renders screenshot")
	level.queue_free()
	await get_tree().process_frame
	var lab: Node2D = load("res://scenes/levels/sandbox/equipment_sandbox.tscn").instantiate()
	get_tree().root.add_child(lab)
	check(lab.player.equipment == lab.equipment, "export contains opt-in equipment attachment lab")
	lab.equipment.request_stow()
	await ticks(35)
	check(lab.equipment.hands_free(), "export lab secures equipment before traversal")
	lab.player.respawn()
	await ticks(3)
	check(lab.equipment.state == EquipmentTransition.State.READY, "export lab retry restores equipment")
	lab.queue_free()
	await get_tree().process_frame
	print("Export QA failures: ", failures)
	get_tree().quit(1 if failures else 0)
