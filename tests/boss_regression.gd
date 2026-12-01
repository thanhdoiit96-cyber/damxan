extends SceneTree
var failures: int = 0
var arena: Node2D
var boss: SandboxBoss
var player: SandboxPlayer
var phase_signals: int = 0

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

func hit(amount: float, sequence: int) -> bool:
	var event := DamageEvent.new()
	event.source_id = 999
	event.target_id = boss.health.get_instance_id()
	event.attack_instance_id = sequence
	event.damage = amount
	event.direction = Vector2.RIGHT
	return boss.health.receive(event)

func _run() -> void:
	arena = load("res://scenes/levels/sandbox/boss_sandbox.tscn").instantiate()
	root.add_child(arena)
	boss = arena.boss
	player = arena.player
	boss.phase_changed.connect(func(_phase: int) -> void: phase_signals += 1)
	await ticks(20)
	check(boss.state == SandboxBoss.State.DORMANT, "boss waits for checkpoint start")
	check(not hit(25, 1), "dormant boss cannot be damaged")
	arena.start_fight()
	check(boss.state == SandboxBoss.State.CHASE, "E start enables boss")
	check(hit(150, 2), "threshold hit accepted")
	check(boss.phase_number == 2 and boss.phase_transitions == 1 and phase_signals == 1, "50 percent transitions exactly once")
	check(boss.state == SandboxBoss.State.TRANSITION and boss.combat.phase == MeleeCombat.Phase.IDLE, "transition cancels attack")
	check(not hit(10, 3), "transition rejects damage")
	arena.set_paused(true)
	var timer: float = boss.timer
	await ticks(12)
	check(boss.timer == timer, "pause freezes transition")
	arena.set_paused(false)
	await ticks(65)
	check(boss.state != SandboxBoss.State.TRANSITION, "transition exits without softlock")
	hit(10, 4)
	check(boss.phase_transitions == 1 and phase_signals == 1, "later damage does not repeat phase transition")
	boss.combat.cancel()
	boss.pattern_index = 0
	boss._begin_telegraph()
	var first: String = boss.pattern.label
	boss.combat.cancel()
	boss._begin_telegraph()
	check(first == "FAST_SWEEP" and boss.pattern.label == "LUNGE", "phase two patterns alternate deterministically")
	arena.retry()
	check(boss.phase_number == 1 and boss.phase_transitions == 0 and boss.health.current_health == 300, "retry resets phase health and counters")
	check(player.position == player.spawn_position and player.health.current_health == 100, "retry restores safe checkpoint")
	# Retry during transition must discard the old phase timer.
	hit(175, 5)
	check(boss.state == SandboxBoss.State.TRANSITION, "large nonlethal hit enters phase two")
	arena.retry()
	await ticks(65)
	check(boss.phase_number == 1 and boss.phase_transitions == 0, "retry during transition leaves no delayed phase change")
	# Death outranks a phase trigger for lethal threshold crossing.
	hit(1000, 6)
	check(boss.state == SandboxBoss.State.DEAD and boss.phase_transitions == 0, "lethal threshold crossing goes directly to death")
	var hp: float = player.health.current_health
	await ticks(50)
	check(player.health.current_health == hp and boss.combat.phase == MeleeCombat.Phase.IDLE, "dead boss cannot deal late damage")
	arena.retry()
	player.position = Vector2(1200, 900)
	boss.facing = -1
	boss._begin_telegraph()
	var initial_hp: float = player.health.current_health
	await ticks(15)
	check(player.health.current_health == initial_hp, "telegraph deals no damage")
	check(arena.tone.stream != null and arena.tone.bus == "SFX", "procedural cue configured on SFX bus")
	arena.set_paused(true)
	check(boss.combat.phase == MeleeCombat.Phase.IDLE and boss.state == SandboxBoss.State.RECOVER, "pause interrupts pending boss strike safely")
	arena.set_paused(false)
	# Actual parry signal cancels an active boss attack.
	boss.combat.cancel()
	boss.state = SandboxBoss.State.ATTACK
	boss.pattern = boss.config.phase_one[0]
	boss.combat.attack = boss.pattern.attack
	boss.combat.begin(-1)
	player.health.reset()
	player.health.guard_facing = 1
	player.health.parry_left = 0.12
	await ticks(6)
	check(player.health.current_health == 100 and boss.state == SandboxBoss.State.STAGGER, "parry prevents boss damage and staggers")
	arena.retry()
	boss.position.x = 1900
	await ticks(1)
	check(boss.position.x <= boss.config.arena_right, "boss stays inside arena bounds")
	print("Failures: ", failures)
	arena.tone.stop()
	arena.queue_free()
	await process_frame
	quit(1 if failures else 0)
