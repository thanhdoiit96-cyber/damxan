extends SceneTree

func _initialize() -> void:
	call_deferred("_capture")

func save_frame(path: String) -> void:
	for i in range(3):
		await process_frame
	await RenderingServer.frame_post_draw
	print("Screenshot ", path, ": ", root.get_texture().get_image().save_png(path))

func _capture() -> void:
	var course: Node2D = load("res://scenes/levels/tutorial/guided_tutorial.tscn").instantiate()
	root.add_child(course)
	for i in range(20):
		await physics_frame
	await save_frame("res://docs/evidence/tutorial-entry.png")
	course.progress.lesson_index = 3
	for index in range(3):
		course.progress.completed_ids.append(course.tutorial_flow.lessons[index].id)
	course.player.position = Vector2(2870, 900)
	course._apply_lesson()
	course.get_node("CameraRig")._snap_to_target()
	for i in range(12):
		await physics_frame
	await save_frame("res://docs/evidence/tutorial-parry.png")
	course.progress.lesson_index = 6
	course.progress.completed_ids.clear()
	for index in range(6):
		course.progress.completed_ids.append(course.tutorial_flow.lessons[index].id)
	course.progress.proofs.clear()
	course.boss_fight_started = false
	course.player.position = Vector2(6060, 860)
	course._apply_lesson()
	course.get_node("CameraRig")._snap_to_target()
	for i in range(4):
		await physics_frame
	await save_frame("res://docs/evidence/tutorial-boss-rest.png")
	course.start_boss()
	var ending := DamageEvent.new()
	ending.source_id = 1234
	ending.target_id = course.tutorial_boss.health.get_instance_id()
	ending.attack_instance_id = 1
	ending.damage = 160
	course.tutorial_boss.health.receive(ending)
	for i in range(65):
		await physics_frame
	ending.attack_instance_id = 2
	ending.damage = 1000
	course.tutorial_boss.health.receive(ending)
	for i in range(3):
		await physics_frame
	await save_frame("res://docs/evidence/tutorial-complete.png")
	course.boss_cue.stop()
	course.get_node("Presentation").sound.stop()
	for i in range(12):
		await physics_frame
	course.queue_free()
	await process_frame
	quit()
