extends SceneTree

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	var scene: PackedScene = load("res://scenes/levels/sandbox/movement_sandbox.tscn")
	var sandbox: Node2D = scene.instantiate()
	root.add_child(sandbox)
	var player: SandboxPlayer = sandbox.get_node("Player")
	for tick in range(60):
		await physics_frame
	assert(player.is_on_floor(), "Player must land on initial platform")
	var start_x: float = player.position.x
	Input.action_press("move_right")
	for tick in range(20):
		await physics_frame
	Input.action_release("move_right")
	assert(player.position.x > start_x + 20.0, "Movement must advance player")
	Input.action_press("jump")
	for tick in range(5):
		await physics_frame
	Input.action_release("jump")
	assert(player.velocity.y < 0.0, "Jump must move upward")
	player.respawn()
	assert(player.global_position == player.spawn_position, "Respawn position")
	assert(player.velocity == Vector2.ZERO and player.buffer_left == 0.0, "Respawn clears movement")
	print("PASS: landing, horizontal movement, jump, respawn")
	sandbox.queue_free()
	quit()
