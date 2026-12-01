extends SceneTree

func _initialize() -> void:
	call_deferred("_capture")

func _capture() -> void:
	var arena: Node2D = load("res://scenes/levels/sandbox/boss_sandbox.tscn").instantiate()
	root.add_child(arena)
	arena.start_fight()
	arena.player.position = Vector2(1160, 900)
	for tick in range(20):
		await physics_frame
	arena.boss._begin_telegraph()
	arena.boss._update_presentation()
	paused = true
	await process_frame
	await RenderingServer.frame_post_draw
	var result: Error = root.get_texture().get_image().save_png("res://docs/evidence/boss.png")
	print("Screenshot result: ", result)
	arena.tone.stop()
	arena.queue_free()
	await process_frame
	quit(0 if result == OK else 1)
