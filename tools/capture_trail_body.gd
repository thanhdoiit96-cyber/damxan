extends SceneTree
func _initialize() -> void:
	call_deferred("capture")
func capture() -> void:
	root.get_node("RunSession").persistence_enabled = false
	var lab: Node2D = load("res://scenes/levels/sandbox/equipment_sandbox.tscn").instantiate()
	root.add_child(lab)
	lab.set_gait(&"walk")
	lab.get_node("Camera").zoom = Vector2(3, 3)
	for i in range(5):
		await physics_frame
	Input.action_press("move_right")
	for i in range(20):
		await physics_frame
	for i in range(60):
		await physics_frame
		if lab.player.get_node("EquipmentPreview").cycle < 0.05:
			break
	await process_frame
	await RenderingServer.frame_post_draw
	print("Screenshot: ", root.get_texture().get_image().save_png("res://docs/evidence/trail-body-rig.png"))
	Input.action_release("move_right")
	lab.queue_free()
	await process_frame
	quit()
