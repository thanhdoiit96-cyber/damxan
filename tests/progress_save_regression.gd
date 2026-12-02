extends SceneTree
var failures: int = 0
const PATH := "res://.godot/progress-regression.json"

func _initialize() -> void:
	call_deferred("run")

func check(ok: bool, title: String) -> void:
	print(("PASS " if ok else "FAIL ") + title)
	if not ok:
		failures += 1

func write_raw(value: String, suffix: String = "") -> void:
	var file := FileAccess.open(PATH + suffix, FileAccess.WRITE)
	file.store_string(value)
	file.close()

func clear_files() -> void:
	for suffix in ["", ".bak", ".tmp"]:
		if FileAccess.file_exists(PATH + suffix):
			DirAccess.remove_absolute(PATH + suffix)

func run() -> void:
	clear_files()
	var session: Node = load("res://scripts/services/run_session.gd").new()
	session.file_path = PATH
	session.persistence_enabled = true
	root.add_child(session)
	check(session.load_progress() == ERR_FILE_NOT_FOUND, "missing save starts safely")
	var flow: Resource = load("res://data/tutorial/grove_tutorial.tres")
	var ids: Array = []
	for i in range(5):
		ids.append(flow.lessons[i].id)
	session.tutorial_state = {"flow_id": flow.id, "lesson": 5, "furthest": 5, "completed_ids": ids, "sections": {&"traversal": {"checkpoint": &"canopy_rest", "proofs": {&"mantle": true}}}}
	session.unlock_lab(&"grove")
	session.unlock_scene(&"laboratory")
	check(session.persist() == OK and FileAccess.file_exists(PATH), "save writes JSON successfully")
	var second: Node = load("res://scripts/services/run_session.gd").new()
	second.file_path = PATH
	check(second.load_progress() == OK, "fresh service loads saved progress")
	check(second.tutorial_state.lesson == 5 and second.tutorial_state.furthest == 5, "lesson and frontier round trip")
	check(second.tutorial_state.sections[&"traversal"].checkpoint == &"canopy_rest", "checkpoint ID round trip")
	check(second.tutorial_state.completed_ids.size() == 5, "completion history round trip")
	check(second.unlocked_scenes.has(&"laboratory") and second.unlocked_lab_sections.has(&"grove"), "visited scenes and lab unlocks round trip")
	var raw: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(PATH))
	raw.scenes.append("../../arbitrary.tscn")
	raw.lab.append("unknown")
	raw.tutorial.sections.traversal.checkpoint = "arbitrary"
	var clean: Dictionary = second.validate_save(raw)
	check(clean.scenes.size() == 2 and not clean.lab.has(&"unknown"), "unknown destinations filtered")
	check(clean.tutorial.sections.traversal.checkpoint == flow.lessons[5].checkpoint_id and clean.tutorial.sections.traversal.proofs.is_empty(), "unknown checkpoint clears proof and uses authored entry")
	raw.tutorial.lesson = "five"
	check(second.validate_save(raw).is_empty(), "wrong field types rejected")
	raw.tutorial.lesson = 5.5
	check(second.validate_save(raw).is_empty(), "fractional lesson rejected")
	raw.tutorial.lesson = 99
	check(second.validate_save(raw).is_empty(), "out of range lesson rejected")
	check(FileAccess.file_exists(PATH + ".bak"), "previous valid save retained as backup")
	write_raw("{broken")
	check(second.load_progress() == OK and not second.primary_valid, "corrupted primary recovers backup")
	write_raw("{broken", ".bak")
	var third: Node = load("res://scripts/services/run_session.gd").new()
	third.file_path = PATH
	check(third.load_progress() == ERR_INVALID_DATA and third.tutorial_state.is_empty(), "both files broken retain fresh safe state")
	write_raw('{"schema":2}')
	check(third.load_progress() == ERR_UNAVAILABLE and not third.writes_allowed, "future schema protected from overwrite")
	session.last_payload = ""
	session.file_path = "res://.godot/missing-progress-folder/file.json"
	check(session.persist() != OK and not session.tutorial_state.is_empty(), "write failure preserves session progress")
	session.file_path = PATH
	session.new_tutorial()
	check(session.tutorial_state.is_empty(), "new tutorial clears progress")
	var fourth: Node = load("res://scripts/services/run_session.gd").new()
	fourth.file_path = PATH
	check(fourth.load_progress() == OK and fourth.tutorial_state.is_empty(), "new tutorial reset persists")
	# Exercise actual level startup using data loaded from a separate service.
	var autoload: Node = root.get_node("RunSession")
	second.tutorial_state.sections[&"traversal"].checkpoint = &"canopy_rest"
	autoload.tutorial_state = second.tutorial_state.duplicate(true)
	var level: Node2D = load("res://scenes/levels/tutorial/guided_tutorial.tscn").instantiate()
	root.add_child(level)
	await process_frame
	check(level.progress.lesson_index == 5 and level.player.spawn_position == Vector2(4320, 900), "Grove save without swing proof resumes before a reachable swing point")
	level.queue_free()
	await process_frame
	autoload.tutorial_state.lesson = 6
	autoload.tutorial_state.furthest = 6
	autoload.tutorial_state.completed_ids.clear()
	for lesson in flow.lessons:
		autoload.tutorial_state.completed_ids.append(lesson.id)
	var finished: Node2D = load("res://scenes/levels/tutorial/guided_tutorial.tscn").instantiate()
	root.add_child(finished)
	check(finished.progress.completed and finished.completion_panel.visible, "completed course restores completion screen")
	finished.queue_free()
	session.queue_free()
	second.free()
	third.free()
	fourth.free()
	await process_frame
	clear_files()
	print("Failures: ", failures)
	quit(1 if failures else 0)
