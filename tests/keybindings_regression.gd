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

func key(code: int) -> void:
	var event := InputEventKey.new()
	event.physical_keycode = code
	event.keycode = code
	event.pressed = true
	Input.parse_input_event(event)
	await ticks(1)
	event = event.duplicate()
	event.pressed = false
	Input.parse_input_event(event)
	await ticks(1)

func run() -> void:
	var bindings: Node = root.get_node("InputBindings")
	bindings.file_path = "res://.godot/test-controls.cfg"
	check(bindings.label(&"jump") == "Space", "default jump binding")
	check(bindings.bindings[&"move_left"][1] == KEY_LEFT and bindings.bindings[&"move_right"][1] == KEY_RIGHT, "default arrow keys match movement direction")
	check(bindings.rebind(&"jump", 0, KEY_H), "remap primary key")
	check(InputMap.action_get_events("jump")[0].physical_keycode == KEY_H, "InputMap receives custom key")
	check(not bindings.rebind(&"attack", 0, KEY_H), "duplicate key rejected")
	check(not bindings.rebind(&"jump", 0, KEY_P), "settings key reserved")
	check(not bindings.rebind(&"jump", 0, KEY_ESCAPE), "escape reserved")
	check(not bindings.rebind(&"jump", 0, 0), "primary key cannot be cleared")
	check(bindings.rebind(&"jump", 1, KEY_G) and bindings.rebind(&"jump", 1, 0), "alternate key assign and clear")
	check(bindings.hint("Space: jump | J: attack | R: retry") == "H: jump | J: attack | R: retry", "hint follows remapping")
	bindings.reset_defaults(false)
	check(bindings.load_bindings() == OK and bindings.label(&"jump") == "H", "custom binding survives file reload")
	var config := ConfigFile.new()
	config.load(bindings.file_path)
	config.set_value("controls", "attack", [KEY_H, 0])
	config.save("res://.godot/invalid-controls.cfg")
	bindings.file_path = "res://.godot/invalid-controls.cfg"
	check(bindings.load_bindings() == ERR_INVALID_DATA and bindings.label(&"attack") == "J", "invalid file rejected without partial apply")
	bindings.file_path = "res://.godot/missing-controls-dir/controls.cfg"
	check(bindings.rebind(&"jump", 0, KEY_U) and bindings.save_error != OK and bindings.label(&"jump") == "U", "failed save retains session binding")
	bindings.file_path = "res://.godot/test-controls.cfg"
	bindings.reset_defaults()
	var level: Node2D = load("res://scenes/levels/tutorial/guided_tutorial.tscn").instantiate()
	root.add_child(level)
	if level.story.opened:
		level.story.skip_button.pressed.emit()
	await ticks()
	var menu: Node = level.get_node("SettingsMenu")
	menu.open_menu()
	menu._open_keys()
	check(paused and menu.keys_open, "keyboard settings pause world")
	menu._capture(&"jump", 0)
	await key(KEY_J)
	check(menu.capture_action == &"jump" and menu.key_status.text.contains("đã được gán"), "capture explains conflict without changing key")
	await key(KEY_ESCAPE)
	check(menu.capture_action == &"" and menu.keys_open and paused, "escape cancels capture without leaving menu")
	menu._capture(&"jump", 0)
	await key(KEY_H)
	check(menu.capture_action == &"" and bindings.label(&"jump") == "H" and paused, "real key input remaps while paused")
	var entry_lesson: int = level.progress.lesson_index
	level.progress.lesson_index = 2
	await ticks()
	check(level.get_node("HUD/Guidance").context.text == "H → thả → H", "compact tutorial hint shows remapped jump")
	level.progress.lesson_index = entry_lesson
	root.get_node("GameSettings").set_option("text_scale", 1.5, false)
	await ticks(3)
	check(menu.panel.position.x >= 0 and menu.panel.position.y >= 0 and menu.panel.get_end().y <= root.get_visible_rect().size.y, "keyboard panel fits at 150 percent text")
	await key(KEY_ESCAPE)
	check(not menu.keys_open and menu.opened and paused, "escape returns to settings")
	menu.close_menu()
	await ticks()
	await key(KEY_H)
	check(level.player.velocity.y < 0, "remapped key triggers actual player jump")
	bindings.reset_defaults()
	check(bindings.label(&"jump") == "Space" and InputMap.action_get_events("move_left").size() == 2, "reset restores primary and alternate defaults")
	root.get_node("GameSettings").set_option("text_scale", 1.0, false)
	level.queue_free()
	await ticks()
	for path in ["res://.godot/test-controls.cfg", "res://.godot/invalid-controls.cfg"]:
		DirAccess.remove_absolute(path)
	print("Failures: ", failures)
	quit(1 if failures else 0)
