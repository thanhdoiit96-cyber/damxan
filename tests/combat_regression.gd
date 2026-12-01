extends SceneTree

var failures: int = 0
var dummy: Node2D
var player: SandboxPlayer
var sandbox: Node2D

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

func swing() -> void:
	Input.action_press("attack")
	await ticks(1)
	Input.action_release("attack")
	await ticks(24)

func _run() -> void:
	sandbox = load("res://scenes/levels/sandbox/movement_sandbox.tscn").instantiate()
	root.add_child(sandbox)
	player = sandbox.get_node("Player")
	dummy = sandbox.get_node("TrainingDummy")
	await ticks(60)
	player.position = Vector2(265, 900)
	player.facing = 1.0
	await ticks(3)
	Input.action_press("attack")
	await ticks(3)
	check(dummy.health.current_health == 100.0, "startup has no damage")
	check(not player.combat.begin(1.0), "reject attack during startup")
	Input.action_release("attack")
	await ticks(8)
	check(dummy.health.current_health == 75.0, "active overlap deals exactly one hit")
	check(not player.combat.begin(1.0), "recovery rejects attack cancel")
	Input.action_press("dash")
	await ticks(1)
	Input.action_release("dash")
	check(player.dash_left == 0.0, "dash cannot cancel recovery")
	await ticks(14)
	await swing()
	check(dummy.health.current_health == 50.0, "new attack can damage same target")
	player.facing = -1.0
	await swing()
	check(dummy.health.current_health == 50.0, "attack facing away misses")
	player.facing = 1.0
	await swing()
	await swing()
	check(dummy.health.current_health == 0.0, "four hits defeat dummy")
	await swing()
	check(dummy.health.current_health == 0.0, "dead target ignores further damage")
	dummy.reset()
	check(dummy.health.current_health == 100.0, "dummy reset restores health")
	Input.action_press("attack")
	await ticks(2)
	sandbox.set_paused(true)
	await ticks(15)
	check(dummy.health.current_health == 100.0 and player.combat.phase == MeleeCombat.Phase.IDLE, "pause interrupts startup without late damage")
	sandbox.set_paused(false)
	await ticks(15)
	check(dummy.health.current_health == 100.0, "held attack does not retrigger after resume")
	Input.action_release("attack")
	await ticks(2)
	await swing()
	check(dummy.health.current_health == 75.0, "fresh attack after resume works")
	Input.action_press("attack")
	await ticks(2)
	player.respawn()
	Input.action_release("attack")
	await ticks(20)
	check(dummy.health.current_health == 75.0 and player.combat.phase == MeleeCombat.Phase.IDLE, "respawn cancels attack without late damage")
	# Direct receiver dedup and i-frame contract.
	dummy.reset()
	var event := DamageEvent.new()
	event.source_id = 42
	event.target_id = dummy.health.get_instance_id()
	event.attack_instance_id = 1
	event.damage = 10.0
	check(dummy.health.receive(event) and not dummy.health.receive(event), "health rejects duplicate event")
	dummy.health.invulnerability_s = 0.1
	event.attack_instance_id = 2
	check(dummy.health.receive(event), "new event accepted")
	event.attack_instance_id = 3
	check(not dummy.health.receive(event), "i-frame rejects damage")
	await ticks(8)
	check(dummy.health.receive(event), "i-frame expires in physics time")
	var camera: Camera2D = sandbox.get_node("CameraRig")
	player.respawn()
	check(camera.global_position == player.global_position + Vector2(0, -150), "camera snaps to respawn")
	print("Failures: ", failures)
	sandbox.queue_free()
	quit(1 if failures > 0 else 0)
