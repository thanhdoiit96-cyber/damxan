extends SceneTree
var failures: int = 0
var session: Node

func _initialize() -> void:
	call_deferred("_run")

func ticks(count: int) -> void:
	for i in range(count):
		await physics_frame
		await process_frame

func check(ok: bool, text: String) -> void:
	print(("PASS " if ok else "FAIL ") + text)
	if not ok:
		failures += 1

func key(code: Key) -> void:
	var event := InputEventKey.new()
	event.physical_keycode = code
	event.keycode = code
	event.pressed = true
	Input.parse_input_event(event)
	await ticks(1)
	event = InputEventKey.new()
	event.physical_keycode = code
	event.keycode = code
	event.pressed = false
	Input.parse_input_event(event)
	await ticks(1)

func _run() -> void:
	session = root.get_node("RunSession")
	session.new_tutorial()
	session.unlocked_scenes = {&"tutorial": true}
	session.unlocked_lab_sections = {&"entry": true}
	change_scene_to_file("res://scenes/levels/tutorial/guided_tutorial.tscn")
	await ticks(4)
	var course: Node2D = current_scene
	if course.story.opened:
		course.story.skip_button.pressed.emit()
	check(session.is_allowed(&"lesson/move") and not session.is_allowed(&"lesson/boss"), "only tutorial entry is unlocked initially")
	check(not session.open_destination(&"res://arbitrary.tscn"), "arbitrary scene paths are rejected")
	course.progress.furthest_lesson_index = 3
	course.progress.lesson_index = 3
	for index in range(3):
		course.progress.completed_ids.append(course.tutorial_flow.lessons[index].id)
	course._apply_lesson()
	course.player.spawn_position = Vector2(2710, 900)
	course.progress.capture_checkpoint(&"court_entry")
	course.player.position = Vector2(2900, 900)
	course.player.fail()
	await ticks(20)
	var menu: CanvasLayer = course.get_node("FailureMenu")
	check(menu.opened and paused, "defeat opens recovery modal and pauses world")
	check(root.gui_get_focus_owner() == menu.retry_button, "checkpoint retry receives keyboard focus")
	var before: Vector2 = course.partner.position
	await ticks(10)
	check(course.partner.position == before, "opponents freeze behind failure modal")
	course.set_paused(false)
	check(paused, "failure cannot be dismissed by unpause")
	course.get_node("SettingsMenu").open_menu()
	course.get_node("SettingsMenu").close_menu()
	check(paused and menu.opened, "closing nested settings preserves failure pause")
	await key(KEY_TAB)
	check(root.gui_get_focus_owner() == menu.choose_button, "Tab reaches unlocked-area choice")
	await key(KEY_ENTER)
	check(menu.choosing and menu.section_buttons[6].disabled, "locked boss is visible but disabled in section chooser")
	root.get_node("GameSettings").set_option("text_scale", 1.5, false)
	await ticks(2)
	check(menu.panel.position.y >= 0 and menu.panel.get_rect().end.y <= root.get_visible_rect().size.y, "area selector fits viewport at 150 percent text")
	root.get_node("GameSettings").set_option("text_scale", 1.0, false)
	menu.choose_destination(&"lesson/boss")
	check(menu.opened and course.progress.lesson_index == 3 and course.player.health.current_health == 0, "locked selection cannot recover or advance player")
	await key(KEY_ESCAPE)
	check(not menu.choosing and paused, "Esc returns to failure options without resuming")
	await key(KEY_R)
	check(not paused and not menu.opened and course.player.health.current_health == 100, "checkpoint retry restores health and resumes")
	check(course.player.position == Vector2(2710, 900) and course.progress.lesson_index == 3, "retry returns to latest checkpoint in current lesson")
	check(course.progress.completed_ids.size() == 3 and course.progress.furthest_lesson_index == 3, "retry preserves completed lessons and unlock frontier")
	course.player.fail()
	await ticks(20)
	menu.show_sections()
	menu.choose_destination(&"lesson/combo")
	check(course.progress.lesson_index == 1 and course.player.position == Vector2(260, 900), "choose unlocked area returns to safe lesson entry")
	check(course.progress.completed_ids.size() == 3 and course.progress.furthest_lesson_index == 3 and not paused, "revisit preserves later unlocked lessons")
	course.progress.record_event(&"combo_finisher")
	course.progress.evaluate({"alive": true, "grounded": true, "player_x": 300})
	check(course.progress.completed_ids.size() == 3 and course.progress.lesson_index == 2, "replaying a lesson does not duplicate completion records")
	check(course.visit_unlocked_section(&"lesson/parry") and course.player.position == Vector2(2710, 900), "can return to prior frontier using its checkpoint snapshot")
	check(not course.recover_to(&"lesson/boss"), "level backend also rejects locked tutorial section")
	course.progress.furthest_lesson_index = 5
	course.progress.lesson_index = 5
	course._apply_lesson()
	course.progress.record_event(&"swing_grip")
	course.progress.capture_checkpoint(&"canopy_rest")
	course.player.spawn_position = Vector2(5100, 860)
	course.store_recovery_state()
	course.visit_unlocked_section(&"lesson/combo")
	course.traversal_completed = true
	course.visit_unlocked_section(&"lesson/traversal")
	await ticks(2)
	check(course.progress.lesson_index == 5 and not course.traversal_completed, "revisit clears stale traversal completion instead of skipping area")
	check(course.player.spawn_position == Vector2(5100, 860) and course.progress.proofs.has(&"swing_grip"), "revisited Grove retains checkpoint proof and location")
	course.visit_unlocked_section(&"lesson/combo")
	course.section_saves[&"traversal"] = {"checkpoint": &"invalid_checkpoint", "proofs": {&"swing_grip": true}}
	course.visit_unlocked_section(&"lesson/traversal")
	check(course.player.spawn_position == Vector2(3350, 900) and course.progress.proofs.is_empty(), "unknown checkpoint falls back to authored entry and clears stale proof")
	course.visit_unlocked_section(&"lesson/parry")
	check(course.recovery_options().size() == course.tutorial_flow.lessons.size(), "tutorial recovery only lists lessons")
	course.store_recovery_state()
	change_scene_to_file("res://scenes/levels/sandbox/movement_sandbox.tscn")
	await ticks(5)
	check(current_scene.scene_file_path.ends_with("movement_sandbox.tscn") and session.is_allowed(&"lesson/parry"), "scene changes retain tutorial unlocks")
	var lab: Node2D = current_scene
	lab.player.fail()
	await ticks(20)
	lab.get_node("FailureMenu").show_sections()
	lab.get_node("FailureMenu").choose_destination(&"lesson/parry")
	await ticks(5)
	course = current_scene
	check(course.scene_file_path.ends_with("guided_tutorial.tscn") and course.progress.lesson_index == 3, "failure chooser can return from lab to unlocked tutorial area")
	check(course.progress.completed_ids.size() == 3 and course.player.position.x == 2710, "cross-scene resume preserves course history and safe location")
	course.store_recovery_state()
	change_scene_to_file("res://scenes/levels/sandbox/movement_sandbox.tscn")
	await ticks(5)
	lab = current_scene
	check(not session.is_allowed(&"lab/grove"), "unvisited lab area remains locked in recovery selector")
	lab.start_traversal()
	check(session.is_allowed(&"lab/grove"), "entering Grove unlocks its recovery destination")
	lab.player.fail()
	await ticks(20)
	lab.get_node("FailureMenu").choose_destination(&"lab/entry")
	check(not paused and lab.player.health.current_health == 100 and not lab.traversal_active, "lab recovery can choose entrance")
	lab.player.fail()
	await ticks(20)
	lab.get_node("FailureMenu").choose_destination(&"lab/grove")
	check(lab.traversal_active and lab.player.spawn_position == Vector2(3450, 900), "lab recovery can choose unlocked Grove")
	# Opening standalone boss is an explicit visit, not a recovery unlock bypass.
	paused = false
	change_scene_to_file("res://scenes/levels/sandbox/boss_sandbox.tscn")
	await ticks(5)
	var boss_scene: Node2D = current_scene
	check(session.is_allowed(&"scene/boss"), "visited boss scene becomes selectable")
	boss_scene.start_fight()
	boss_scene.player.fail()
	await ticks(20)
	check(boss_scene.get_node("FailureMenu").opened, "standalone boss has same failure options")
	boss_scene.get_node("FailureMenu").retry_checkpoint()
	check(not paused and boss_scene.player.health.current_health == 100 and boss_scene.boss.phase_number == 1, "boss retry resets player and phase")
	boss_scene.player.fail()
	await ticks(20)
	boss_scene.get_node("FailureMenu").choose_destination(&"lab/entry")
	await ticks(5)
	lab = current_scene
	check(lab.scene_file_path.ends_with("movement_sandbox.tscn") and not paused, "recovery supports actual scene transition back to lab")
	lab.player.position = Vector2(180, 1450)
	await ticks(20)
	check(lab.player.last_failure_reason == &"fall" and lab.get_node("FailureMenu").opened, "falling opens recovery instead of automatic teleport")
	lab.get_node("FailureMenu").retry_checkpoint()
	check(lab.player.health.current_health == 100 and lab.player.position.y < 1000 and not paused, "fall recovery returns to safe checkpoint")
	var snapshot: Dictionary = session.tutorial_state.duplicate(true)
	session.tutorial_state.flow_id = &"different_flow"
	check(not session.is_allowed(&"lesson/parry"), "incompatible flow cannot expose stale unlocks")
	session.tutorial_state = snapshot
	print("Failures: ", failures)
	quit(1 if failures else 0)

