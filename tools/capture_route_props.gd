extends SceneTree

func _initialize() -> void:
	call_deferred("capture")

func capture() -> void:
	var level: Node2D = load("res://scenes/levels/sandbox/movement_sandbox.tscn").instantiate()
	root.add_child(level)
	level.start_traversal()
	level.player.position = Vector2(5100, 580)
	level.player.spawn_position = Vector2(5100, 580)
	for i in range(5):
		await physics_frame
	level.get_node("CameraRig")._snap_to_target()
	await process_frame
	await RenderingServer.frame_post_draw
	print("Screenshot: ", root.get_texture().get_image().save_png("res://docs/evidence/route-props.png"))
	level.queue_free()
	await process_frame
	quit()
