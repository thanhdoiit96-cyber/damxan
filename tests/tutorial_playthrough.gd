extends SceneTree

var course: Node2D
var player: SandboxPlayer
var jump_hold: int = 0
var stage_seen: int = -1
var travel_jump: int = 0
var swing_catches: int = 0
var wall_hang_ticks: int = 0

func _initialize() -> void:
	call_deferred("_run")

func _walk_toward(x: float, stop_distance: float = 2.0) -> void:
	if player.position.x < x - stop_distance:
		Input.action_press("move_right")
	elif player.position.x > x + stop_distance:
		Input.action_press("move_left")
	elif player.facing != signf(x - player.position.x) and absf(x - player.position.x) > 1:
		Input.action_press("move_right" if x > player.position.x else "move_left")

func _parry_actor(actor: SandboxGuard) -> void:
	_walk_toward(actor.position.x, 55)
	if actor.state == SandboxGuard.State.TELEGRAPH and actor.timer < 0.045 and player.combat.phase == MeleeCombat.Phase.IDLE:
		Input.action_press("parry")

func _run() -> void:
	var session := root.get_node("RunSession")
	session.persistence_enabled = false
	session.new_tutorial()
	course = load("res://scenes/levels/tutorial/guided_tutorial.tscn").instantiate()
	root.add_child(course)
	player = course.player
	for i in range(3):
		await physics_frame
		await process_frame
	assert(course.story.opened and paused)
	assert(course.story.title.text == "Buôn bên sườn đồi")
	course.story.advance_button.pressed.emit()
	assert(course.story.line_index == 1 and paused)
	course.story.skip_button.pressed.emit()
	assert(not course.story.opened and not paused)
	await physics_frame
	await process_frame
	var bridge_seen := false
	var ticks_used: int = 0
	var deaths: int = 0
	var boss_wait: int = 0
	for tick in range(18000):
		for action in ["move_right", "move_left", "attack", "parry", "grab", "climb_up", "climb_down"]:
			Input.action_release(action)
		if course.progress.completed:
			assert(course.story.opened and paused and not course.completion_panel.visible)
			course.story.skip_button.pressed.emit()
			assert(not paused and course.completion_panel.visible)
			break
		if course.story.opened:
			assert(paused and course.story.title.text == "Dấu bên bờ suối")
			bridge_seen = true
			Input.action_release("jump")
			course.story.skip_button.pressed.emit()
			await physics_frame
			await process_frame
		var stage: int = course.progress.lesson_index
		if stage != stage_seen:
			print("Reached lesson ", stage, " tick=", tick, " hp=", player.health.current_health, " checkpoint=", course.progress.checkpoint_id)
			stage_seen = stage
			Input.action_release("jump")
			jump_hold = 0
		if player.health.current_health <= 0:
			deaths += 1
			break
		if jump_hold > 0:
			jump_hold -= 1
			if jump_hold == 0:
				Input.action_release("jump")
		match stage:
			0:
				Input.action_press("move_right")
			1:
				if player.position.x < 265 or player.facing < 0:
					Input.action_press("move_right")
				if player.combat.phase == MeleeCombat.Phase.IDLE or (player.combat.combo_window_open() and not player.combat.queued):
					Input.action_press("attack")
			2:
				Input.action_press("move_right")
				if jump_hold == 0:
					if player.is_on_floor() and player.position.x >= 370:
						Input.action_press("jump")
						jump_hold = 24
					elif not player.is_on_floor() and player.velocity.y >= -10 and player.air_jumps_left > 0:
						Input.action_press("jump")
						jump_hold = 24
			3:
				if tick % 100 == 0:
					print(player.position, ' ', travel_jump, ' ', player.velocity)
				if player.position.x < 2860:
					Input.action_press("move_right")
					var launches: Array[float] = [1010, 1990, 2160]
					if travel_jump < launches.size() and player.position.x >= launches[travel_jump] and player.is_on_floor() and jump_hold == 0:
						Input.action_press("jump")
						jump_hold = 22
						travel_jump += 1
				else:
					_parry_actor(course.partner)
			4:
				var nearest: SandboxGuard
				var distance: float = INF
				var warning: SandboxGuard
				for actor in [course.partner, course.brute]:
					if actor.health.current_health <= 0:
						continue
					var gap: float = absf(actor.position.x - player.position.x)
					if gap < distance:
						distance = gap
						nearest = actor
					if actor.state == SandboxGuard.State.TELEGRAPH:
						warning = actor
				if nearest != null:
					_walk_toward(nearest.position.x, 55)
					if warning != null and warning.timer < 0.045 and player.combat.phase == MeleeCombat.Phase.IDLE:
						Input.action_press("parry")
					elif distance < 75 and (nearest.state == SandboxGuard.State.STAGGER or nearest.state == SandboxGuard.State.RECOVER) and nearest.timer > 0.42 and player.combat.phase == MeleeCombat.Phase.IDLE:
						Input.action_press("attack")
			5:
				Input.action_press("move_right")
				var x: float = player.position.x
				var at_gap: bool = (x >= 3730.0 and x < 4000.0) or (x >= 4590.0 and x < 4880.0)
				var at_wall_gap: bool = x >= 5440.0 and x < 5740.0
				if (at_gap or at_wall_gap) and not player.traversal.require_release and player.traversal.mode != TraversalMotor.Mode.HANG:
					Input.action_press("grab")
				if at_wall_gap:
					if jump_hold == 0 and player.is_on_floor() and x >= 5490.0 and x < 5530.0:
						Input.action_press("jump")
						jump_hold = 10
					elif player.traversal.mode == TraversalMotor.Mode.HANG:
						wall_hang_ticks += 1
						if jump_hold == 0 and wall_hang_ticks == 8:
							Input.action_press("jump")
							jump_hold = 24
				if jump_hold == 0 and at_gap:
					if player.is_on_floor() and (x >= 3775.0 and x < 3820.0 or x >= 4635.0 and x < 4680.0):
						Input.action_press("jump")
						jump_hold = 10
					elif player.traversal.mode == TraversalMotor.Mode.SWING and player.traversal.swing_angle >= 0.28:
						Input.action_press("jump")
						jump_hold = 24
						swing_catches += 1
			6:
				if not course.boss_fight_started:
					Input.action_release("jump")
					jump_hold = 0
					boss_wait += 1
					if boss_wait == 3:
						var start := InputEventAction.new()
						start.action = "interact"
						start.pressed = true
						Input.parse_input_event(start)
					await physics_frame
					await process_frame
					continue
				if player.input_locked:
					await physics_frame
					await process_frame
					continue
				var boss: SandboxBoss = course.tutorial_boss
				_walk_toward(boss.position.x, 55)
				if boss.state == SandboxBoss.State.TELEGRAPH and boss.timer < 0.045 and player.combat.phase == MeleeCombat.Phase.IDLE:
					Input.action_press("parry")
				elif (boss.state == SandboxBoss.State.RECOVER or boss.state == SandboxBoss.State.STAGGER) and boss.timer > 0.42 and absf(boss.position.x - player.position.x) < 75 and player.combat.phase == MeleeCombat.Phase.IDLE:
					Input.action_press("attack")
		await physics_frame
		await process_frame
		ticks_used = tick + 1
	for action in ["move_right", "move_left", "attack", "parry", "grab", "climb_up", "climb_down", "jump"]:
		Input.action_release(action)
	var success: bool = bridge_seen and course.progress.completed and course.progress.completed_ids.size() == 7 and course.tutorial_boss.phase_transitions == 1 and swing_catches == 2
	print("PASS" if success else "FAIL", " input-only tutorial; ticks=", ticks_used, " lesson=", course.progress.lesson_index, " position=", player.position, " hp=", player.health.current_health, " deaths=", deaths, " swings=", swing_catches, " completed=", course.progress.completed_ids, " proofs=", course.progress.proofs)
	if not success:
		quit(1)
		return
	current_scene = course
	course.stream_button.pressed.emit()
	await process_frame
	await process_frame
	var reached_stream := current_scene != null and current_scene.scene_file_path == "res://scenes/levels/campaign/stream_trail.tscn"
	print("PASS opens Màn 1 from Tutorial" if reached_stream else "FAIL opens Màn 1 from Tutorial")
	quit(0 if reached_stream else 1)
