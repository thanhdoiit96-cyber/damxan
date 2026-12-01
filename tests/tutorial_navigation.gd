extends SceneTree
var failures: int = 0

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

func action(name: String) -> InputEventAction:
	var event := InputEventAction.new()
	event.action = name
	event.pressed = true
	return event

func _run() -> void:
	check(ProjectSettings.get_setting("application/run/main_scene") == "res://scenes/levels/tutorial/guided_tutorial.tscn", "F5 defaults to guided tutorial")
	change_scene_to_file("res://scenes/levels/tutorial/guided_tutorial.tscn")
	await ticks(5)
	current_scene.player.position = Vector2(265, 900)
	await ticks(4)
	check(current_scene.progress.lesson_index == 1, "course is playable after scene load")
	current_scene._unhandled_input(action("tutorial"))
	await ticks(4)
	check(current_scene.progress.lesson_index == 0 and current_scene.progress.completed_ids.is_empty(), "N restarts complete course")
	current_scene.get_node("SettingsMenu").open_menu()
	current_scene._unhandled_input(action("laboratory"))
	await ticks(2)
	check(current_scene.scene_file_path.ends_with("guided_tutorial.tscn"), "settings pause prevents scene exit")
	current_scene.get_node("SettingsMenu").close_menu()
	current_scene._unhandled_input(action("laboratory"))
	await ticks(4)
	check(current_scene.scene_file_path.ends_with("movement_sandbox.tscn"), "L opens laboratory")
	current_scene.start_traversal()
	check(current_scene.traversal_active, "laboratory retains independent traversal tests")
	current_scene._unhandled_input(action("tutorial"))
	await ticks(4)
	check(current_scene.scene_file_path.ends_with("guided_tutorial.tscn") and current_scene.progress.lesson_index == 0, "N returns from lab to fresh tutorial")
	check(not paused, "scene navigation leaves game unpaused")
	print("Failures: ", failures)
	quit(1 if failures else 0)
