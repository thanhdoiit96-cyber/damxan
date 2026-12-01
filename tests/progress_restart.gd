extends SceneTree
## Run twice with -- write / -- read to verify data survives process shutdown.
func _initialize() -> void:
	call_deferred("run")

func run() -> void:
	var session: Node = load("res://scripts/services/run_session.gd").new()
	session.file_path = "res://.godot/progress-restart.json"
	session.persistence_enabled = true
	var writing: bool = "write" in OS.get_cmdline_user_args()
	var ok: bool
	if writing:
		session.unlocked_scenes[&"boss"] = true
		session.unlocked_lab_sections[&"grove"] = true
		ok = session.persist() == OK
	else:
		ok = session.load_progress() == OK and session.unlocked_scenes.has(&"boss") and session.unlocked_lab_sections.has(&"grove")
		for suffix in ["", ".bak", ".tmp"]:
			if FileAccess.file_exists(session.file_path + suffix):
				DirAccess.remove_absolute(session.file_path + suffix)
	print(("PASS " if ok else "FAIL ") + ("write before shutdown" if writing else "load in new process"))
	session.free()
	quit(0 if ok else 1)
