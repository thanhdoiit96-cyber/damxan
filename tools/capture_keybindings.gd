extends SceneTree
func _initialize() -> void:
	call_deferred("capture")
func capture() -> void:
	root.get_node("RunSession").persistence_enabled = false
	root.get_node("RunSession").new_tutorial()
	root.get_node("InputBindings").reset_defaults(false)
	var level: Node2D = load("res://scenes/levels/tutorial/guided_tutorial.tscn").instantiate()
	root.add_child(level)
	root.get_node("GameSettings").set_option("text_scale", 1.5, false)
	var menu: Node = level.get_node("SettingsMenu")
	menu.open_menu()
	menu._open_keys()
	await process_frame
	await process_frame
	await RenderingServer.frame_post_draw
	print("Screenshot: ", root.get_texture().get_image().save_png("res://docs/evidence/keybindings.png"))
	menu.close_menu()
	level.queue_free()
	await process_frame
	quit()
