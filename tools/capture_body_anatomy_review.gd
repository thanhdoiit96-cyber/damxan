extends SceneTree
func _initialize() -> void:
	call_deferred("capture")
func capture() -> void:
	root.add_child(load("res://scenes/levels/sandbox/body_anatomy_review.tscn").instantiate())
	await process_frame
	await RenderingServer.frame_post_draw
	print("Anatomy comparison: ", root.get_texture().get_image().save_png("res://docs/evidence/trail-body-anatomy-recovery-v01.png"))
	quit()
