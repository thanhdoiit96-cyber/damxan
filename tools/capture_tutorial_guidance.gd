extends SceneTree
func _initialize() -> void:
	call_deferred("capture")
func capture() -> void:
	var session: Node = root.get_node("RunSession")
	session.persistence_enabled = false
	session.new_tutorial()
	var level: Node2D = load("res://scenes/levels/tutorial/guided_tutorial.tscn").instantiate()
	root.add_child(level)
	level.progress.furthest_lesson_index = 5
	level.visit_unlocked_section(&"lesson/traversal")
	level._activate_checkpoint(&"canopy_rest", Vector2(5100, 580))
	level.player.respawn()
	root.get_node("GameSettings").set_option("text_scale", 1.5, false)
	for i in range(5):
		await physics_frame
		await process_frame
	await RenderingServer.frame_post_draw
	print("Screenshot: ", root.get_texture().get_image().save_png("res://docs/evidence/tutorial-guidance.png"))
	level.queue_free()
	await process_frame
	quit()
