extends SceneTree

var failures: int = 0
var sandbox: Node2D
var player: SandboxPlayer

func _initialize() -> void:
	call_deferred("_run")

func ticks(count: int) -> void:
	for i in range(count):
		await physics_frame
		await process_frame

func check(ok: bool, title: String) -> void:
	print(("PASS " if ok else "FAIL ") + title)
	if not ok:
		failures += 1

func reset_at(at: Vector2) -> void:
	for action in ["move_left", "move_right", "jump", "dash"]:
		Input.action_release(action)
	player.global_position = at
	player.clear_input_buffer()
	player.cooldown_left = 0.0
	await ticks(2)

func _run() -> void:
	sandbox = load("res://scenes/levels/sandbox/movement_sandbox.tscn").instantiate()
	root.add_child(sandbox)
	player = sandbox.get_node("Player")
	player.movement = player.movement.duplicate()
	player.movement.extra_jumps = 0
	player.traversal.config = player.movement
	player.air_jumps_left = 0
	await ticks(60)
	check(player.is_on_floor(), "initial landing")
	# Leave the real gap edge, then jump inside the coyote window.
	await reset_at(Vector2(1050, 900))
	Input.action_press("move_right")
	var guard: int = 0
	while player.is_on_floor() and guard < 60:
		await ticks(1)
		guard += 1
	await ticks(3)
	Input.action_press("jump")
	await ticks(1)
	check(player.velocity.y < -300.0, "MOV01 coyote jump after leaving edge")
	Input.action_release("jump")
	Input.action_release("move_right")
	# Falling 16px takes less than the configured 120ms buffer.
	await reset_at(Vector2(180, 884))
	Input.action_press("jump")
	await ticks(8)
	check(player.velocity.y < 0.0, "MOV02 buffered landing jump")
	Input.action_release("jump")
	await ticks(3)
	Input.action_press("jump")
	await ticks(1)
	check(player.velocity.y > -300.0, "single-jump profile rejects extra jump")
	Input.action_release("jump")
	# Expired coyote window must not grant an air jump.
	await reset_at(Vector2(1100, 930))
	await ticks(8)
	Input.action_press("jump")
	await ticks(1)
	check(player.velocity.y >= 0.0, "expired coyote rejects jump")
	Input.action_release("jump")
	await reset_at(Vector2(2010, 900))
	player.facing = 1.0
	Input.action_press("dash")
	await ticks(12)
	check(player.position.x <= 2034.1, "MOV03 dash cannot cross wall")
	check(player.dash_left == 0.0, "wall terminates dash")
	Input.action_release("dash")
	Input.action_press("dash")
	await ticks(1)
	check(player.dash_left == 0.0, "dash cooldown rejects repeat")
	Input.action_release("dash")
	await reset_at(Vector2(180, 900))
	Input.action_press("move_right")
	Input.action_press("jump")
	sandbox.set_paused(true)
	var before: Vector2 = player.position
	await ticks(5)
	check(player.position == before, "MOV04 pause freezes simulation")
	sandbox.set_paused(false)
	await ticks(4)
	check(absf(player.position.x - before.x) < 0.01 and player.buffer_left == 0.0, "MOV04 held input blocked on resume")
	Input.action_release("move_right")
	Input.action_release("jump")
	await ticks(2)
	Input.action_press("move_right")
	await ticks(10)
	check(player.position.x > before.x + 5.0, "fresh input works after resume")
	Input.action_release("move_right")
	player.respawn()
	check(player.global_position == player.spawn_position and player.velocity == Vector2.ZERO, "respawn resets transform and velocity")
	await reset_at(Vector2(180, 1450))
	check(player.health.current_health == 0 and player.state == SandboxPlayer.State.DEAD, "fall triggers recoverable defeat")
	player.respawn()
	# Walk up the actual slope.
	await reset_at(Vector2(1660, 900))
	Input.action_press("move_right")
	await ticks(95)
	check(player.position.x > 1780.0 and player.position.y < 880.0, "slope traversal")
	Input.action_release("move_right")
	var platform: AnimatableBody2D = sandbox.get_node("MovingPlatform")
	await reset_at(platform.position + Vector2(0, -12))
	await ticks(6)
	var relative_x: float = player.position.x - platform.position.x
	await ticks(20)
	check(player.is_on_floor() and absf(player.position.x - platform.position.x - relative_x) < 5.0, "moving platform carries player")
	await reset_at(Vector2(180, 900))
	Input.action_press("jump")
	await ticks(3)
	var rising_speed: float = absf(player.velocity.y)
	Input.action_release("jump")
	await ticks(1)
	check(absf(player.velocity.y) < rising_speed * 0.6, "jump cut reduces upward speed")
	await reset_at(Vector2(1350, 900))
	Input.action_press("jump")
	await ticks(10)
	check(player.position.y >= 877.9, "low ceiling blocks upward passage")
	Input.action_release("jump")
	print("Failures: ", failures)
	sandbox.queue_free()
	quit(1 if failures > 0 else 0)
