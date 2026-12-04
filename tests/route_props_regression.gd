extends SceneTree
var failures: int = 0

func _initialize() -> void:
	call_deferred("run")

func check(ok: bool, message: String) -> void:
	print(("PASS " if ok else "FAIL ") + message)
	if not ok:
		failures += 1

func run() -> void:
	var level: Node2D = load("res://scenes/levels/sandbox/movement_sandbox.tscn").instantiate()
	root.add_child(level)
	var props: Node2D = level.get_node("LabLayout/RouteProps")
	check(props.z_index < 0, "props render behind gameplay actors")
	check(props.get_child_count() == 0 and not props is CollisionObject2D, "props create no collisions or triggers")
	check(props.signs.size() == props.sign_titles.size(), "all route signs have titles")
	for at in level.traversal_layout.checkpoints.values():
		check(props.rest_points.has(at), "rest prop matches authored checkpoint " + str(at))
	level.player.spawn_position = Vector2(4320, 650)
	props._process(0)
	check(props.active_rest == props.rest_points.find(Vector2(4320, 650)), "rest state reads latest checkpoint")
	level.player.spawn_position = Vector2(5100, 580)
	props._process(0)
	check(props.active_rest == props.rest_points.find(Vector2(5100, 580)), "old rest clears when checkpoint changes")
	level.queue_free()
	await process_frame
	var tutorial: Node2D = load("res://scenes/levels/tutorial/guided_tutorial.tscn").instantiate()
	root.add_child(tutorial)
	check(not tutorial.has_node("RouteProps"), "Tutorial does not spawn the legacy signs")
	check(not tutorial.get_node("LabLayout/RouteProps").is_visible_in_tree(), "Tutorial hides the inherited laboratory signs")
	tutorial.queue_free()
	await process_frame
	print("Failures: ", failures)
	quit(1 if failures else 0)
