extends SceneTree
## Render actual sampled locomotion poses; no raster modification or export.
func _initialize() -> void:
	call_deferred("capture")
func tick(count: int) -> void:
	for i in range(count):
		await physics_frame
		await process_frame
func capture() -> void:
	root.get_node("RunSession").persistence_enabled = false
	var mesh_review: bool = "--mesh-review" in OS.get_cmdline_user_args()
	var scene_path: String = "res://scenes/levels/sandbox/body_mesh_review.tscn" if mesh_review else "res://scenes/levels/sandbox/equipment_sandbox.tscn"
	var lab: Node2D = load(scene_path).instantiate()
	root.add_child(lab)
	await tick(6)
	var clones: Array[Node2D] = []
	var secured: bool = "--secured" in OS.get_cmdline_user_args()
	var modes: Array[StringName] = [&"slow_walk", &"walk", &"run"]
	for row in range(3):
		lab.set_gait(modes[row])
		lab.player.spawn_position = Vector2(220, 800)
		lab.player.respawn()
		await tick(5)
		if secured:
			lab.equipment.request_stow()
			await tick(30)
		Input.action_press("move_right")
		await tick(25)
		var rig: Node2D = lab.player.get_node("EquipmentPreview")
		var start: float = rig.travel_phase
		for col in range(8):
			while rig.travel_phase < start + float(col) / 8:
				await tick(1)
			var values: Dictionary = {}
			for key in ["cycle", "gait", "motion_weight", "body_offset", "feet", "knees", "elbows", "joints_initialized", "clock"]:
				var value: Variant = rig.get(key)
				values[key] = value.duplicate() if value is Array else value
			var clone: Node2D = lab.player.duplicate()
			clone.process_mode = Node.PROCESS_MODE_DISABLED
			root.add_child(clone)
			clone.get_node("Equipment").state = lab.equipment.state
			clone.get_node("Equipment").manual_stow = secured
			clone.position = Vector2(120 + col * 240, 320 + row * 330)
			var visual: Node2D = clone.get_node("EquipmentPreview")
			for key in values:
				visual.set(key, values[key])
			visual.scale = Vector2(3, 3)
			visual.queue_redraw()
			clones.append(clone)
		Input.action_release("move_right")
		await tick(15)
	lab.get_node("Camera").enabled = false
	lab.hide()
	lab.get_node("HUD").hide()
	for row in range(3):
		var label := Label.new()
		label.text = str(modes[row]) + " | 8 consecutive samples / one stride | " + ("secured" if secured else "dao ready") + " | v03"
		label.position = Vector2(20, 10 + row * 330)
		label.add_theme_font_size_override("font_size", 24)
		root.add_child(label)
	await process_frame
	await RenderingServer.frame_post_draw
	var target: String = "res://docs/evidence/trail-body-cycle-secured-v03.png" if secured else "res://docs/evidence/trail-body-cycle-v03.png"
	if mesh_review:
		target = "res://docs/evidence/trail-body-mesh-secured-v04.png" if secured else "res://docs/evidence/trail-body-mesh-v04.png"
	print("Cycle sheet: ", root.get_texture().get_image().save_png(target))
	quit()
