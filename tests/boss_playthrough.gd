extends SceneTree

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	var arena: Node2D = load("res://scenes/levels/sandbox/boss_sandbox.tscn").instantiate()
	root.add_child(arena)
	arena.start_fight()
	var player: SandboxPlayer = arena.player
	var boss: SandboxBoss = arena.boss
	var used_ticks: int = 0
	var minimum_hp: float = 100.0
	# After entering the checkpoint fight, control only input actions.
	for tick in range(7200):
		for action in ["attack", "parry", "move_left", "move_right"]:
			Input.action_release(action)
		if boss.state == SandboxBoss.State.DEAD or player.health.current_health <= 0:
			break
		var gap: float = absf(boss.position.x - player.position.x)
		var direction: float = signf(boss.position.x - player.position.x)
		if gap > 55 or player.facing != direction:
			Input.action_press("move_right" if direction > 0 else "move_left")
		if boss.state == SandboxBoss.State.TELEGRAPH and boss.timer < 0.045 and player.combat.phase == MeleeCombat.Phase.IDLE:
			Input.action_press("parry")
		elif (boss.state == SandboxBoss.State.RECOVER or boss.state == SandboxBoss.State.STAGGER) and boss.timer > 0.42 and gap < 75 and player.combat.phase == MeleeCombat.Phase.IDLE:
			Input.action_press("attack")
		await physics_frame
		await process_frame
		used_ticks = tick + 1
		minimum_hp = minf(minimum_hp, player.health.current_health)
	for action in ["attack", "parry", "move_left", "move_right"]:
		Input.action_release(action)
	var success: bool = boss.state == SandboxBoss.State.DEAD and minimum_hp == 100.0 and boss.phase_transitions == 1
	print("PASS" if success else "FAIL", " input-only no-damage boss fight; ticks=", used_ticks, " min_hp=", minimum_hp, " boss_hp=", boss.health.current_health, " transitions=", boss.phase_transitions)
	arena.tone.stop()
	arena.queue_free()
	await process_frame
	quit(0 if success else 1)
