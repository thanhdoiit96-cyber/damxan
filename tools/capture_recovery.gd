extends SceneTree

func _initialize() -> void:
	call_deferred("_capture")

func capture(path: String) -> void:
	for i in range(3):
		await process_frame
	await RenderingServer.frame_post_draw
	print("Screenshot ", path, ": ", root.get_texture().get_image().save_png(path))

func _capture() -> void:
	var course: Node2D = load("res://scenes/levels/tutorial/guided_tutorial.tscn").instantiate()
	root.add_child(course)
	course.progress.furthest_lesson_index = 5
	course.progress.lesson_index = 5
	for index in range(5):
		course.progress.completed_ids.append(course.tutorial_flow.lessons[index].id)
	course._apply_lesson()
	course.progress.record_event(&"mantle_completed")
	course.progress.capture_checkpoint(&"canopy_rest")
	course.player.spawn_position = Vector2(5100, 580)
	course.player.position = Vector2(5160, 580)
	course.get_node("CameraRig")._snap_to_target()
	for i in range(5):
		await physics_frame
	course.player.fail()
	for i in range(20):
		await physics_frame
	await capture("res://docs/evidence/failure-recovery.png")
	course.get_node("FailureMenu").show_sections()
	await capture("res://docs/evidence/unlocked-areas.png")
	course.boss_cue.stop()
	course.queue_free()
	await process_frame
	paused = false
	quit()
