extends SceneTree

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	var sandbox: Node2D = load("res://scenes/levels/sandbox/movement_sandbox.tscn").instantiate()
	root.add_child(sandbox)
	sandbox.start_encounter()
	var player: SandboxPlayer = sandbox.player
	var enemies: Array[SandboxGuard] = [sandbox.get_node("SandboxGuard"), sandbox.brute]
	var used_ticks: int = 0
	# Only input actions control the player. No forced damage, health, AI state or transforms.
	for tick in range(1800):
		for action in ["attack", "parry", "move_left", "move_right"]:
			Input.action_release(action)
		if sandbox.encounter_cleared or player.health.current_health <= 0.0:
			break
		var nearest: SandboxGuard
		var distance: float = INF
		var warning: SandboxGuard
		for enemy in enemies:
			if enemy.health.current_health <= 0.0:
				continue
			var gap: float = absf(enemy.position.x - player.position.x)
			if gap < distance:
				distance = gap
				nearest = enemy
			if enemy.state == SandboxGuard.State.TELEGRAPH:
				warning = enemy
		if nearest != null:
			var direction: float = signf(nearest.position.x - player.position.x)
			if distance > 55.0 or player.facing != direction:
				Input.action_press("move_right" if direction > 0 else "move_left")
			if warning != null and warning.timer < 0.045 and player.combat.phase == MeleeCombat.Phase.IDLE:
				Input.action_press("parry")
			elif distance < 75.0 and (warning == null or player.combat.combo_window_open()):
				if player.combat.phase == MeleeCombat.Phase.IDLE or (player.combat.combo_window_open() and not player.combat.queued):
					Input.action_press("attack")
		await physics_frame
		await process_frame
		used_ticks = tick + 1
	for action in ["attack", "parry", "move_left", "move_right"]:
		Input.action_release(action)
	var success: bool = sandbox.encounter_cleared and player.health.current_health > 0.0
	print("PASS" if success else "FAIL", " input-only mixed encounter; ticks=", used_ticks, " player_hp=", player.health.current_health, " guard_hp=", enemies[0].health.current_health, " brute_hp=", enemies[1].health.current_health)
	sandbox.queue_free()
	quit(0 if success else 1)
