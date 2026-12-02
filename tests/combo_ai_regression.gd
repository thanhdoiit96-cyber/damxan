extends SceneTree
var failures: int = 0
var sandbox: Node2D
var player: SandboxPlayer
var enemy: SandboxGuard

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

func event_for(health: HealthComponent, sequence: int, direction: float = -1.0) -> DamageEvent:
	var event := DamageEvent.new()
	event.source_id = 12345
	event.target_id = health.get_instance_id()
	event.attack_instance_id = sequence
	event.damage = 10.0
	event.direction = Vector2(direction, 0)
	return event

func _run() -> void:
	sandbox = load("res://scenes/levels/sandbox/movement_sandbox.tscn").instantiate()
	root.add_child(sandbox)
	player = sandbox.get_node("Player")
	enemy = sandbox.get_node("SandboxGuard")
	await ticks(60)
	player.position = Vector2(265, 900)
	await ticks(3)
	player.combat.request_attack(1)
	check(not player.combat.request_attack(1), "combo rejects early input")
	await ticks(14)
	check(player.combat.combo_hit_count == 1, "first confirmed strike counts once")
	check(player.combat.request_attack(1), "combo accepts declared window")
	await ticks(9)
	check(player.combat.combo_index == 1, "combo progresses to second attack")
	await ticks(13)
	check(player.combat.combo_hit_count == 2, "second confirmed strike extends the hit streak")
	check(player.combat.request_attack(1), "second combo window queues finisher")
	await ticks(10)
	check(player.combat.combo_index == 2, "combo progresses to finisher")
	await ticks(16)
	check(player.combat.combo_hit_count == 3, "finisher confirms the third consecutive hit")
	await ticks(32)
	check(player.combat.phase == MeleeCombat.Phase.IDLE and player.combat.combo_index == 0, "combo ends and resets")
	check(sandbox.get_node("TrainingDummy/Health").current_health == 5.0, "combo applies 25+30+40 damage once each")
	player.combat.request_attack(-1)
	await ticks(9)
	check(not player.combat.combo_window_open() and player.combat.can_queue_combo() and player.combat.request_attack(-1), "the chain cue and input accept the same early buffer")
	check(not player.combat.request_attack(-1), "repeat input cannot queue another follow-up")
	await ticks(42)
	check(player.combat.phase == MeleeCombat.Phase.IDLE and player.combat.combo_hit_count == 0, "missed strikes never count as hits")
	player.health.reset()
	player.health.guard_facing = 1
	player.health.parry_left = 0.12
	check(not player.health.receive(event_for(player.health, 1)) and player.health.current_health == 100, "front parry blocks damage")
	player.health.parry_left = 0.12
	check(player.health.receive(event_for(player.health, 2, 1)), "parry cannot block rear hit")
	player.health.reset()
	player.health.parry_left = 0.12
	await ticks(9)
	check(player.health.receive(event_for(player.health, 3)), "expired parry takes damage")
	player.respawn()
	await ticks(3)
	Input.action_press("parry")
	await ticks(1)
	Input.action_release("parry")
	check(player.health.parry_left > 0, "K input opens parry")
	await ticks(9)
	Input.action_press("parry")
	await ticks(1)
	Input.action_release("parry")
	check(player.health.parry_left == 0, "parry cooldown prevents spam")
	# Arena reset and actual enemy attack through the shared hitbox pipeline.
	player.respawn()
	player.position = Vector2(2930, 900)
	enemy.reset()
	enemy.facing = -1
	sandbox.get_node("CameraRig")._snap_to_target()
	await ticks(3)
	enemy.state = SandboxGuard.State.TELEGRAPH
	enemy.timer = 0.25
	await ticks(8)
	check(player.health.current_health == 100, "telegraph cannot damage player")
	await ticks(20)
	check(player.health.current_health == 85, "enemy active attack damages player once")
	player.health.reset()
	enemy.combat.cancel()
	enemy.state = SandboxGuard.State.TELEGRAPH
	enemy.timer = 0.01
	player.health.guard_facing = 1
	player.health.parry_left = 0.12
	await ticks(6)
	check(player.health.current_health == 100 and enemy.state == SandboxGuard.State.STAGGER, "successful parry staggers attacking enemy")
	# Damage interruption/death must cancel pending attacks.
	enemy.health.receive(event_for(enemy.health, 50))
	check(enemy.state == SandboxGuard.State.STAGGER and enemy.combat.phase == MeleeCombat.Phase.IDLE, "enemy hurt interrupts attack")
	var death_event: DamageEvent = event_for(enemy.health, 51)
	death_event.damage = 1000
	enemy.health.receive(death_event)
	var hp: float = player.health.current_health
	await ticks(30)
	check(enemy.state == SandboxGuard.State.DEAD and player.health.current_health == hp, "dead enemy causes no late damage")
	enemy.reset()
	player.position = Vector2(2400, 900)
	await ticks(2)
	check(enemy.state == SandboxGuard.State.RETURN or enemy.state == SandboxGuard.State.PATROL, "leash cancels pursuit")
	player.respawn()
	check(enemy.health.current_health == 100 and enemy.position == enemy.home, "retry resets enemy")
	var lethal: DamageEvent = event_for(player.health, 200)
	lethal.damage = 1000
	player.health.receive(lethal)
	check(player.state == SandboxPlayer.State.DEAD and player.combat.phase == MeleeCombat.Phase.IDLE, "player death cancels actions")
	player.respawn()
	check(player.health.current_health == 100 and player.state == SandboxPlayer.State.IDLE, "player retry restores health")
	# Pause freezes enemy telegraph and all timers.
	player.position = Vector2(2930, 900)
	enemy.reset()
	enemy.state = SandboxGuard.State.TELEGRAPH
	enemy.timer = 0.3
	sandbox.set_paused(true)
	await ticks(12)
	check(is_equal_approx(enemy.timer, 0.3) and player.health.current_health == 100, "pause freezes enemy telegraph")
	sandbox.set_paused(false)
	# Queue a combo, then interrupt it before the second attack.
	player.position = Vector2(265, 900)
	player.combat.request_attack(1)
	await ticks(14)
	player.combat.request_attack(1)
	sandbox.set_paused(true)
	check(not player.combat.queued and player.combat.phase == MeleeCombat.Phase.IDLE, "pause clears queued combo")
	sandbox.set_paused(false)
	# Enemy cannot perceive player through world geometry.
	player.position = Vector2(2010, 900)
	enemy.position = Vector2(2120, 900)
	check(not enemy._can_see_target(), "world wall blocks enemy perception")
	player.respawn()
	# Reset command covers player, dummy and AI without a scene reload.
	sandbox.get_node("TrainingDummy/Health").current_health = 5
	var restart := InputEventAction.new()
	restart.action = "restart"
	restart.pressed = true
	sandbox._unhandled_input(restart)
	check(sandbox.get_node("TrainingDummy/Health").current_health == 100 and enemy.health.current_health == 100, "R resets encounter")
	var travel := InputEventAction.new()
	travel.action = "interact"
	travel.pressed = true
	sandbox._unhandled_input(travel)
	check(player.position.x == 2710, "E enters arena")
	sandbox._unhandled_input(travel)
	check(player.position == player.spawn_position, "E returns to movement start")
	print("Failures: ", failures)
	sandbox.queue_free()
	quit(1 if failures else 0)
