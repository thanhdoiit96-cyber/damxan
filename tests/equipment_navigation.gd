extends SceneTree
var failures: int = 0
func _initialize() -> void:
	call_deferred("run")
func ticks(count: int = 3) -> void:
	for i in range(count):
		await physics_frame
		await process_frame
func check(ok: bool, title: String) -> void:
	print(("PASS " if ok else "FAIL ") + title)
	if not ok:
		failures += 1
func run() -> void:
	var course: Node2D = load("res://scenes/levels/tutorial/guided_tutorial.tscn").instantiate()
	root.add_child(course)
	if course.story.opened:
		course.story.skip_button.pressed.emit()
	current_scene = course
	course.progress.furthest_lesson_index = 5
	course.visit_unlocked_section(&"lesson/traversal")
	var menu: Node = course.get_node("SettingsMenu")
	menu.open_menu()
	check(menu.opened and not menu.has_method("_open_equipment_lab"), "settings has no laboratory shortcut")
	menu.close_menu()
	course.store_recovery_state()
	change_scene_to_file("res://scenes/levels/sandbox/equipment_sandbox.tscn")
	await ticks()
	check(current_scene.scene_file_path.ends_with("equipment_sandbox.tscn") and not paused, "attachment lab can be opened directly for development")
	check(root.get_node("RunSession").tutorial_state.lesson == 5, "lab entry preserves tutorial snapshot")
	var lab: Node2D = current_scene
	lab.player.fail()
	await ticks(30)
	check(lab.get_node("FailureMenu").opened and paused, "lab navigation includes shared failure recovery")
	lab.recover_to(&"lesson/traversal")
	await ticks()
	check(current_scene.scene_file_path.ends_with("guided_tutorial.tscn") and current_scene.progress.lesson_index == 5 and not paused, "recovery leaves lab for previously unlocked tutorial lesson")
	current_scene.queue_free()
	await ticks()
	print("Failures: ", failures)
	quit(1 if failures else 0)
