extends SceneTree

func _initialize() -> void:
	call_deferred("_capture")

func frame_to(path: String) -> void:
	await process_frame
	await RenderingServer.frame_post_draw
	print("Screenshot ", path, ": ", root.get_texture().get_image().save_png(path))

func _capture() -> void:
	var sandbox: Node2D = load("res://scenes/levels/sandbox/movement_sandbox.tscn").instantiate()
	root.add_child(sandbox)
	sandbox.start_traversal()
	for i in range(4):
		await physics_frame
	sandbox.player.position = Vector2(4320, 650)
	sandbox.get_node("CameraRig")._snap_to_target()
	for i in range(4):
		await physics_frame
	await frame_to("res://docs/evidence/grove-overview.png")
	sandbox.player.clear_input_buffer()
	sandbox.player.position = Vector2(4622, 650)
	sandbox.player.facing = 1
	for i in range(2):
		await physics_frame
	Input.action_press("grab")
	Input.action_press("climb_up")
	for i in range(10):
		await physics_frame
	sandbox.get_node("CameraRig")._snap_to_target()
	await frame_to("res://docs/evidence/wall-climb.png")
	Input.action_release("grab")
	Input.action_release("climb_up")
	sandbox.player.clear_input_buffer()
	sandbox.player.position = Vector2(4622, 500)
	for i in range(2):
		await physics_frame
	Input.action_press("grab")
	for i in range(3):
		await physics_frame
	sandbox.get_node("CameraRig")._snap_to_target()
	await frame_to("res://docs/evidence/ledge-hang.png")
	Input.action_press("climb_up")
	for i in range(12):
		await physics_frame
	await frame_to("res://docs/evidence/mantle.png")
	Input.action_release("grab")
	Input.action_release("climb_up")
	sandbox.player.clear_input_buffer()
	sandbox.player.position = Vector2(4320, 650)
	for i in range(4):
		await physics_frame
	Input.action_press("jump")
	for i in range(24):
		await physics_frame
	Input.action_release("jump")
	await physics_frame
	Input.action_press("jump")
	for i in range(5):
		await physics_frame
	sandbox.get_node("CameraRig")._snap_to_target()
	await frame_to("res://docs/evidence/air-jump.png")
	Input.action_release("jump")
	sandbox.queue_free()
	await process_frame
	quit()
