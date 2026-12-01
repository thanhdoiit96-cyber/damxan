extends SceneTree

func _initialize() -> void:
	call_deferred("capture")

func capture() -> void:
	root.size = Vector2i(1280, 720)
	root.content_scale_size = Vector2i(1280, 720)
	var background := ColorRect.new()
	background.color = Color("14262f")
	background.size = Vector2(1280, 720)
	root.add_child(background)
	for index in range(3):
		var kind: String = ["guard", "brute", "boss"][index]
		var title := Label.new()
		title.text = kind.to_upper() + " / TELEGRAPH"
		title.position = Vector2(80 + index * 410, 120)
		title.add_theme_font_size_override("font_size", 24)
		root.add_child(title)
		var path: String = "res://scenes/bosses/sandbox_boss.tscn" if kind == "boss" else "res://scenes/enemies/sandbox_%s.tscn" % kind
		var actor: CharacterBody2D = load(path).instantiate()
		root.add_child(actor)
		actor.position = Vector2(220 + index * 410, 500)
		actor.scale = Vector2(3, 3)
		actor.set_physics_process(false)
		actor.state = SandboxBoss.State.TELEGRAPH if kind == "boss" else SandboxGuard.State.TELEGRAPH
		actor.get_node("Label").hide()
		actor.get_node("Visuals").refresh()
	await process_frame
	await RenderingServer.frame_post_draw
	var result: Error = root.get_texture().get_image().save_png("res://docs/evidence/opponents.png")
	print("Screenshot: ", result)
	quit(result)
