extends SceneTree
func _initialize() -> void:
	call_deferred("capture")
func capture() -> void:
	root.get_node("RunSession").persistence_enabled = false
	var level: Node2D = load("res://scenes/levels/sandbox/equipment_sandbox.tscn").instantiate()
	root.add_child(level)
	level.equipment.select_loadout(&"spear")
	level.player.respawn()
	level.player.position = Vector2(628, 800)
	for i in range(5):
		await physics_frame
	Input.action_press("grab")
	Input.action_press("climb_up")
	for i in range(48):
		await physics_frame
	await process_frame
	await RenderingServer.frame_post_draw
	print("Screenshot: ", root.get_texture().get_image().save_png("res://docs/evidence/equipment-attachments.png"))
	Input.action_release("grab")
	Input.action_release("climb_up")
	level.queue_free()
	await process_frame
	quit()
