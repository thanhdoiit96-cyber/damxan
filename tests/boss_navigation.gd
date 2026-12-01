extends SceneTree
var failures: int = 0

func _initialize() -> void:
	call_deferred("_run")

func ticks(n: int) -> void:
	for i in range(n):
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
	change_scene_to_file("res://scenes/levels/sandbox/movement_sandbox.tscn")
	await ticks(3)
	current_scene._unhandled_input(action("boss_sandbox"))
	await ticks(3)
	check(current_scene.scene_file_path.ends_with("boss_sandbox.tscn"), "B enters boss arena")
	check(current_scene.boss.state == SandboxBoss.State.DORMANT, "arena arrival waits at checkpoint")
	current_scene._unhandled_input(action("interact"))
	check(current_scene.fight_started, "E starts fight through input handler")
	current_scene._unhandled_input(action("pause"))
	check(paused, "Esc pauses boss scene")
	current_scene._unhandled_input(action("boss_sandbox"))
	await ticks(2)
	check(current_scene.scene_file_path.ends_with("boss_sandbox.tscn"), "paused B cannot leave scene")
	current_scene._unhandled_input(action("pause"))
	check(not paused, "Esc resumes boss scene")
	current_scene._unhandled_input(action("restart"))
	check(current_scene.boss.phase_number == 1 and current_scene.player.health.current_health == 100, "R retries through input handler")
	current_scene._unhandled_input(action("boss_sandbox"))
	await ticks(3)
	check(current_scene.scene_file_path.ends_with("movement_sandbox.tscn"), "B returns to movement sandbox")
	print("Failures: ", failures)
	quit(1 if failures else 0)
