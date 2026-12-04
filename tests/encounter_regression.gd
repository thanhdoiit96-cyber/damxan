extends SceneTree
var failures: int = 0
var sandbox: Node2D
var player: SandboxPlayer
var guard: SandboxGuard
var brute: SandboxGuard

func _initialize() -> void:
	call_deferred("_run")

func ticks(n: int) -> void:
	for i in range(n):
		await physics_frame
		await process_frame

func check(ok: bool, title: String) -> void:
	print(("PASS " if ok else "FAIL ") + title)
	if not ok:
		failures += 1

func hit(target: HealthComponent, sequence: int, amount: float) -> void:
	var event := DamageEvent.new()
	event.source_id = 456
	event.target_id = target.get_instance_id()
	event.attack_instance_id = sequence
	event.damage = amount
	event.direction = Vector2.RIGHT
	target.receive(event)

func _run() -> void:
	sandbox = load("res://scenes/levels/sandbox/movement_sandbox.tscn").instantiate()
	root.add_child(sandbox)
	player = sandbox.get_node("Player")
	guard = sandbox.get_node("SandboxGuard")
	await ticks(30)
	check(not sandbox.has_node("SandboxBrute"), "mixed encounter remains opt-in")
	var walked_left := false
	var rested := false
	var walked_right := false
	for i in range(190):
		await ticks(1)
		walked_left = walked_left or guard.velocity.x < 0.0
		rested = rested or (walked_left and guard.velocity.x == 0.0 and guard.timer > 0.0)
		walked_right = walked_right or (rested and guard.velocity.x > 0.0)
	check(walked_left and rested and walked_right and guard.state == SandboxGuard.State.PATROL, "guard walks, rests and reverses while the player is far away")
	sandbox.start_encounter()
	brute = sandbox.brute
	check(brute.health.max_health == 140 and brute.combat.attack.damage == 25, "brute scene has distinct health and damage")
	check(brute.config.lunge_speed > 0 and brute.config.telegraph_s > guard.config.telegraph_s, "brute has slower telegraph and lunge")
	check(player.position == Vector2(2710, 900), "encounter checkpoint starts in arena")
	# Bring both actors into range. Only one may own telegraph/attack.
	player.position = Vector2(2870, 900)
	guard.position = Vector2(2930, 900)
	brute.position = Vector2(2960, 900)
	sandbox.get_node("CameraRig")._snap_to_target()
	var overlaps: int = 0
	var acquisitions: Dictionary = {}
	for i in range(240):
		await ticks(1)
		var a: bool = guard.state == SandboxGuard.State.TELEGRAPH or guard.state == SandboxGuard.State.ATTACK
		var b: bool = brute.state == SandboxGuard.State.TELEGRAPH or brute.state == SandboxGuard.State.ATTACK
		if a and b:
			overlaps += 1
		if sandbox.coordinator.holder != null:
			acquisitions[sandbox.coordinator.holder.get_instance_id()] = true
	check(overlaps == 0, "two enemies never overlap telegraph or attack")
	check(acquisitions.size() == 2, "both archetypes get an attack turn")
	check(player.health.current_health < 100, "mixed encounter deals damage through real hitboxes")
	# Isolate brute, verify actual lunge and parry interruption.
	sandbox.start_encounter()
	guard.process_mode = Node.PROCESS_MODE_DISABLED
	player.position = Vector2(3000, 900)
	brute.position = Vector2(3090, 900)
	brute.facing = -1
	sandbox.get_node("CameraRig")._snap_to_target()
	await ticks(3)
	brute.state = SandboxGuard.State.TELEGRAPH
	brute.timer = 0.01
	await ticks(8)
	check(brute.position.x < 3090, "heavy attack lunges during active window")
	check(player.health.current_health == 75, "heavy hit deals 25 once")
	await ticks(12)
	check(player.health.current_health == 75, "heavy overlap does not deal repeat damage")
	player.health.reset()
	brute.combat.cancel()
	brute.position = Vector2(3090, 900)
	brute.state = SandboxGuard.State.TELEGRAPH
	brute.timer = 0.01
	player.health.guard_facing = 1
	player.health.parry_left = 0.12
	await ticks(6)
	check(brute.state == SandboxGuard.State.STAGGER and player.health.current_health == 100, "heavy lunge can be parried")
	check(sandbox.coordinator.holder == null, "parry releases shared attack slot")
	# Pause freezes coordinator's inter-attack gap as well as AI.
	sandbox.coordinator.gap_left = 0.2
	sandbox.set_paused(true)
	var before: Vector2 = brute.position
	await ticks(12)
	check(brute.position == before and is_equal_approx(sandbox.coordinator.gap_left, 0.2), "pause freezes AI and coordinator gap")
	sandbox.set_paused(false)
	guard.process_mode = Node.PROCESS_MODE_PAUSABLE
	hit(guard.health, 1, 1000)
	hit(brute.health, 2, 1000)
	await ticks(1)
	check(sandbox.encounter_cleared, "defeating both enemies clears encounter")
	var restart := InputEventAction.new()
	restart.action = "restart"
	restart.pressed = true
	sandbox._unhandled_input(restart)
	check(player.position == Vector2(2710, 900) and player.health.current_health == 100, "R retries from arena checkpoint")
	check(brute.health.current_health == 140 and guard.health.current_health == 100 and not sandbox.encounter_cleared, "R restores both enemies and clear state")
	check(sandbox.coordinator.holder == null, "retry clears attack ownership")
	sandbox.start_encounter()
	check(sandbox.get_child_count() > 0 and sandbox.get_node("SandboxBrute") == brute, "restarting reuses existing enemies")
	sandbox.leave_encounter()
	check(player.position == Vector2(180, 850), "leave restores original movement spawn")
	check(not brute.visible and brute.get_node("Hurtbox").collision_layer == 0, "inactive brute is hidden and cannot be hit")
	check(guard.coordinator == null, "leave restores single-enemy mode")
	player.combat.request_attack(1)
	await ticks(14)
	check(player.combat.combo_window_open(), "combo window exposed to UI")
	await ticks(1)
	check(sandbox.get_node("HUD/CombatCue").text == "PRESS J NOW TO CHAIN", "UI identifies combo input window")
	print("Failures: ", failures)
	sandbox.queue_free()
	quit(1 if failures else 0)
