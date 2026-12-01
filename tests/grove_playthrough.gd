extends SceneTree

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	var sandbox: Node2D = load("res://scenes/levels/sandbox/movement_sandbox.tscn").instantiate()
	root.add_child(sandbox)
	sandbox.start_traversal()
	for i in range(3):
		await physics_frame
		await process_frame
	var player: SandboxPlayer = sandbox.player
	var goals: Array[Vector2] = [Vector2(3980, 740), Vector2(4320, 650), Vector2(4720, 420), Vector2(5100, 580), Vector2(5580, 700), Vector2(6440, 860)]
	var launches: Array[float] = [3760, 4008, 4400, 4780, 5180, 5620]
	var goal: int = 0
	var jump_hold: int = 0
	var used_ticks: int = 0
	var events: Dictionary = {}
	player.movement_event.connect(func(kind: StringName) -> void: events[kind] = int(events.get(kind, 0)) + 1)
	# Only input from entry checkpoint; no transform, state or jump-budget edits.
	for tick in range(7200):
		if sandbox.traversal_completed:
			break
		if goal < goals.size() and player.is_on_floor() and player.position.x >= goals[goal].x - 12 and absf(player.position.y - goals[goal].y) < 4:
			goal += 1
		Input.action_press("move_right")
		if player.traversal.require_release:
			Input.action_release("grab")
		else:
			Input.action_press("grab")
		Input.action_press("climb_up")
		if jump_hold > 0:
			jump_hold -= 1
			if jump_hold == 0:
				Input.action_release("jump")
		elif goal < goals.size() and player.traversal.mode == TraversalMotor.Mode.FREE and not player.is_on_wall():
			if player.is_on_floor() and player.position.x >= launches[goal]:
				Input.action_press("jump")
				jump_hold = 24
			elif not player.is_on_floor() and player.velocity.y >= -10 and player.air_jumps_left > 0:
				Input.action_press("jump")
				jump_hold = 24
		await physics_frame
		await process_frame
		used_ticks = tick + 1
	for action in ["move_right", "grab", "climb_up", "jump"]:
		Input.action_release(action)
	var success: bool = sandbox.traversal_completed and int(events.get(&"air_jump", 0)) > 0 and int(events.get(&"mantle", 0)) > 0 and int(events.get(&"wall_grip", 0)) > 0 and sandbox.traversal_checkpoint == &"canopy_rest"
	print("PASS" if success else "FAIL", " input-only grove; ticks=", used_ticks, " goal=", goal, " position=", player.position, " checkpoint=", sandbox.traversal_checkpoint, " events=", events)
	sandbox.queue_free()
	await process_frame
	quit(0 if success else 1)
