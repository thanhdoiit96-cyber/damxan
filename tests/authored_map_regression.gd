extends SceneTree

const TUTORIAL := preload("res://scenes/levels/tutorial/guided_tutorial.tscn")
const STREAM := preload("res://scenes/levels/campaign/stream_trail.tscn")

func _initialize() -> void:
	call_deferred("run")

func run() -> void:
	root.get_node("RunSession").persistence_enabled = false
	change_scene_to_file("res://scenes/ui/main_hub.tscn")
	await process_frame
	await process_frame
	current_scene._open_scene(true)
	await process_frame
	await process_frame
	if current_scene.scene_file_path != TUTORIAL.resource_path or not current_scene.story.opened:
		push_error("The main hub must open the editable Tutorial with its opening story.")
		quit(1)
		return
	current_scene.story.skip_button.pressed.emit()
	current_scene.queue_free()
	await process_frame
	for scene: PackedScene in [TUTORIAL, STREAM]:
		var level := scene.instantiate()
		var bank := level.get_node("EditTerrain/Banks/MantleCliff") as StaticBody2D
		var collision := bank.get_node("Collision") as CollisionPolygon2D
		bank.position += Vector2(14, -8)
		bank.size.x += 22
		bank.surface_points = PackedVector2Array([Vector2(100, -24)])
		var expected := bank.position
		var authored_waterfall := level.get_node_or_null("Waterfall") as Sprite2D
		var water_transform := Transform2D.IDENTITY
		if authored_waterfall != null:
			authored_waterfall.position += Vector2(61, -31)
			authored_waterfall.scale *= Vector2(0.8, 1.1)
			water_transform = authored_waterfall.transform
		root.add_child(level)
		if level.get("story") != null and level.story.opened:
			level.story.skip_button.pressed.emit()
		await physics_frame
		await process_frame
		var authored_exit: bool = bank in level.player.traversal.swing_exits.values()
		var retained_shape := Vector2(100, -24) in collision.polygon
		var matching_node := bank.position == expected and bank.is_visible_in_tree()
		var retained_waterfall := authored_waterfall == null or authored_waterfall.transform == water_transform
		if not (authored_exit and retained_shape and matching_node and retained_waterfall):
			push_error("The game must use the edited bank, collision and waterfall nodes in " + level.scene_file_path)
			quit(1)
			return
		print("PASS native scene nodes retain their edited placement in ", level.scene_file_path)
		level.queue_free()
		await process_frame
	quit()
