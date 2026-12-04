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
	var session := root.get_node("RunSession")
	session.persistence_enabled = false
	session.new_tutorial()
	var hub := "res://scenes/ui/main_hub.tscn"
	var tutorial := "res://scenes/levels/tutorial/guided_tutorial.tscn"
	check(ProjectSettings.get_setting("application/run/main_scene") == hub, "F5 starts at the hub")
	change_scene_to_file(hub)
	await ticks(4)
	current_scene._open_scene(true)
	await ticks(4)
	check(current_scene.scene_file_path == tutorial and current_scene.story.opened, "the hub opens the single Tutorial scene")
	current_scene.story.skip_button.pressed.emit()
	current_scene.player.position = Vector2(265, 900)
	await ticks(4)
	check(current_scene.progress.lesson_index == 1, "course is playable after the opening")
	current_scene._unhandled_input(action("tutorial"))
	await ticks(4)
	check(current_scene.scene_file_path == tutorial and current_scene.progress.completed_ids.is_empty(), "N restarts the same Tutorial")
	check(current_scene.story.opened, "restarting the course reopens the introduction")
	current_scene.story.skip_button.pressed.emit()
	current_scene.get_node("SettingsMenu").open_menu()
	check(paused, "settings pause the tutorial")
	current_scene.get_node("SettingsMenu").close_menu()
	check(not paused, "closing settings resumes the tutorial")
	print("Failures: ", failures)
	quit(1 if failures else 0)
