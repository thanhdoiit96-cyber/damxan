extends SceneTree

func _initialize() -> void:
	call_deferred("_capture")

func _capture() -> void:
	var settings: Node = root.get_node("GameSettings")
	settings.set_option("text_scale", 1.5, false)
	settings.set_option("reduced_flash", true, false)
	settings.set_option("reduced_shake", true, false)
	var arena: Node2D = load("res://scenes/levels/sandbox/boss_sandbox.tscn").instantiate()
	root.add_child(arena)
	for i in range(4):
		await process_frame
	arena.get_node("SettingsMenu").open_menu()
	for i in range(4):
		await process_frame
	await RenderingServer.frame_post_draw
	print("Settings screenshot: ", root.get_texture().get_image().save_png("res://docs/evidence/settings.png"))
	arena.get_node("SettingsMenu").close_menu()
	arena.start_fight()
	arena.player.position = Vector2(1160, 900)
	for i in range(12):
		await physics_frame
	arena.boss._begin_telegraph()
	arena.boss._update_presentation()
	var event := DamageEvent.new()
	event.target_id = arena.boss.health.get_instance_id()
	event.damage = 25
	arena.player.combat.hit_confirmed.emit(event)
	paused = true
	for i in range(3):
		await process_frame
	await RenderingServer.frame_post_draw
	print("HUD screenshot: ", root.get_texture().get_image().save_png("res://docs/evidence/feedback-hud.png"))
	arena.tone.stop()
	arena.get_node("Presentation").sound.stop()
	paused = false
	for i in range(15):
		await physics_frame
	arena.queue_free()
	await process_frame
	quit()
