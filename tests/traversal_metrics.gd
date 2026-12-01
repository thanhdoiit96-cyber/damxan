extends SceneTree

func _initialize() -> void:
	call_deferred("_run")

func ticks(count: int) -> void:
	for i in range(count):
		await physics_frame
		await process_frame

func _run() -> void:
	var world := Node2D.new()
	root.add_child(world)
	var floor_body := StaticBody2D.new()
	floor_body.position = Vector2(2500, 940)
	var shape := RectangleShape2D.new()
	shape.size = Vector2(5000, 80)
	var collider := CollisionShape2D.new()
	collider.shape = shape
	floor_body.add_child(collider)
	world.add_child(floor_body)
	var results: Dictionary = {}
	for extra in [false, true]:
		var player: SandboxPlayer = load("res://scenes/player/player.tscn").instantiate()
		player.position = Vector2(200, 900)
		world.add_child(player)
		await ticks(3)
		Input.action_press("move_right")
		await ticks(30)
		var start: Vector2 = player.position
		var peak: float = player.position.y
		var launched_extra: bool = false
		var released: bool = false
		Input.action_press("jump")
		await ticks(1)
		for tick in range(180):
			peak = minf(peak, player.position.y)
			if extra and not launched_extra and player.velocity.y >= 0:
				if not released:
					Input.action_release("jump")
					released = true
				else:
					Input.action_press("jump")
					launched_extra = true
			if player.is_on_floor():
				break
			await ticks(1)
		results["double" if extra else "single"] = {"height_px": snappedf(start.y - peak, 0.1), "range_px": snappedf(player.position.x - start.x, 0.1)}
		Input.action_release("move_right")
		Input.action_release("jump")
		player.queue_free()
		await process_frame
	print("TRAVERSAL_METRICS ", JSON.stringify(results))
	world.queue_free()
	await process_frame
	quit()
