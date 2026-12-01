extends SceneTree

func _initialize() -> void:
	call_deferred("_capture")

func _capture() -> void:
	var sandbox: Node2D = load("res://scenes/levels/sandbox/movement_sandbox.tscn").instantiate()
	root.add_child(sandbox)
	sandbox.start_encounter()
	var player: SandboxPlayer = sandbox.get_node("Player")
	player.position = Vector2(2830, 900)
	sandbox.get_node("CameraRig")._snap_to_target()
	for i in range(15):
		await physics_frame
	sandbox.set_paused(true)
	var brute: SandboxGuard = sandbox.brute
	brute.state = SandboxGuard.State.TELEGRAPH
	brute.timer = 0.45
	# One presentation-only update for a paused evidence frame.
	brute.get_node("Telegraph").visible = true
	brute.get_node("Telegraph").value = 50
	brute.get_node("Label").text = "BRUTE\nTELEGRAPH\nHP 140"
	brute.queue_redraw()
	sandbox.get_node("HUD/PauseLabel").visible = false
	await process_frame
	await RenderingServer.frame_post_draw
	var result: Error = root.get_texture().get_image().save_png("res://docs/evidence/encounter.png")
	print("Screenshot result: ", result)
	sandbox.queue_free()
	quit(0 if result == OK else 1)
