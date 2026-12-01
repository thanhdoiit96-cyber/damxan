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

func check(ok: bool, label: String) -> void:
	print(("PASS " if ok else "FAIL ") + label)
	if not ok:
		failures += 1

func jump_across(start: Vector2, direction: float) -> bool:
	player.position = start
	player.clear_input_buffer()
	await ticks(3)
	Input.action_press("move_right" if direction > 0 else "move_left")
	Input.action_press("jump")
	await ticks(42)
	Input.action_release("jump")
	Input.action_release("move_right")
	Input.action_release("move_left")
	await ticks(4)
	return player.position.x > 2120 if direction > 0 else player.position.x < 2010

func _run() -> void:
	sandbox = load("res://scenes/levels/sandbox/movement_sandbox.tscn").instantiate()
	root.add_child(sandbox)
	player = sandbox.player
	await ticks(30)
	check(await jump_across(Vector2(1990, 900), 1), "column is jumpable left to right without dash")
	check(await jump_across(Vector2(2150, 900), -1), "column is jumpable right to left without dash")
	# Start from actual spawn. Traverse the route with move/jump input only.
	player.respawn()
	await ticks(3)
	var thresholds: Array[float] = [370, 510, 1010, 1990, 2160]
	var next_jump: int = 0
	var jump_hold: int = 0
	var crossed: bool = false
	Input.action_press("move_right")
	for tick in range(900):
		if jump_hold > 0:
			jump_hold -= 1
			if jump_hold == 0:
				Input.action_release("jump")
		if next_jump < thresholds.size() and player.position.x >= thresholds[next_jump] and player.is_on_floor() and jump_hold == 0:
			Input.action_press("jump")
			jump_hold = 22
			next_jump += 1
		await ticks(1)
		if player.position.x > 2370 and player.is_on_floor():
			crossed = true
			break
	Input.action_release("move_right")
	Input.action_release("jump")
	if not crossed:
		print("Route stopped at ", player.position, " next_jump=", next_jump)
	check(crossed, "spawn to arena route traversable without teleport or dash")
	check(next_jump == 5, "route covers raised platforms, both gaps and center column")
	var config: BossConfig = load("res://data/bosses/sandbox_boss.tres")
	check(config.encounter_role == &"tutorial" and config.display_name == "TUTORIAL BOSS", "current boss is explicitly a tutorial encounter")
	print("Failures: ", failures)
	sandbox.queue_free()
	quit(1 if failures else 0)
