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

func release_all() -> void:
	for action in ["move_left", "move_right", "jump", "grab", "climb_up", "climb_down", "attack", "dash"]:
		Input.action_release(action)

func reset_at(at: Vector2, facing: float = 1.0) -> void:
	release_all()
	player.clear_input_buffer()
	player.global_position = at
	player.facing = facing
	player.air_jumps_left = player.movement.extra_jumps
	player.health.reset()
	player.hurt_left = 0
	player.state = SandboxPlayer.State.AIR
	await ticks(3)

func fixture(rect: Rect2, grippable: bool = false) -> StaticBody2D:
	var body := StaticBody2D.new()
	body.position = rect.position
	body.collision_layer = 1
	if grippable:
		body.add_to_group("climbable")
	var shape := RectangleShape2D.new()
	shape.size = rect.size
	var collider := CollisionShape2D.new()
	collider.shape = shape
	collider.position = rect.size / 2
	body.add_child(collider)
	sandbox.add_child(body)
	return body

func _run() -> void:
	sandbox = load("res://scenes/levels/sandbox/movement_sandbox.tscn").instantiate()
	root.add_child(sandbox)
	player = sandbox.player
	await ticks(30)
	await reset_at(Vector2(180, 900))
	Input.action_press("jump")
	await ticks(23)
	check(player.air_jumps_left == 1, "ground jump preserves one extra jump")
	var first_height: float = 900 - player.position.y
	Input.action_release("jump")
	await ticks(1)
	Input.action_press("jump")
	await ticks(2)
	check(player.velocity.y < -400 and player.air_jumps_left == 0, "second Space performs one air jump")
	Input.action_release("jump")
	await ticks(1)
	var before: float = player.velocity.y
	Input.action_press("jump")
	await ticks(1)
	check(player.velocity.y > before and player.air_jumps_left == 0, "third jump is rejected")
	Input.action_release("jump")
	await ticks(80)
	check(player.is_on_floor() and player.air_jumps_left == 1, "landing refreshes extra jump")
	print("Measured first-jump height near apex: ", first_height)
	await reset_at(Vector2(3882, 940))
	Input.action_press("grab")
	await ticks(5)
	check(player.traversal.mode == TraversalMotor.Mode.WALL, "C grips tagged static cliff")
	var held_y: float = player.position.y
	await ticks(12)
	check(absf(player.position.y - held_y) < 0.1, "wall grip suspends falling")
	Input.action_press("climb_up")
	await ticks(15)
	check(player.position.y < held_y - 20 and player.state == SandboxPlayer.State.WALL_CLIMB, "W climbs held wall")
	Input.action_release("climb_up")
	Input.action_press("climb_down")
	var above: float = player.position.y
	await ticks(10)
	check(player.position.y > above + 10, "S descends held wall")
	Input.action_release("climb_down")
	Input.action_press("jump")
	await ticks(1)
	check(player.velocity.x < -200 and player.velocity.y < -400, "Space jumps away from wall")
	check(player.traversal.mode == TraversalMotor.Mode.FREE, "wall jump detaches traversal")
	Input.action_release("jump")
	Input.action_release("grab")
	await reset_at(Vector2(3882, 820))
	Input.action_press("grab")
	await ticks(2)
	check(player.traversal.mode == TraversalMotor.Mode.HANG, "ledge probe acquires top edge")
	check(absf(player.position.y - 792) < 0.1, "hang hands align to terrain top")
	check(player.get_node("Visuals/Sprite").animation == &"ledge_hang_right", "hang state selects the matching direction atlas")
	var ceiling: StaticBody2D = fixture(Rect2(3890, 650, 150, 60))
	await ticks(2)
	Input.action_press("climb_up")
	await ticks(4)
	check(player.traversal.mode == TraversalMotor.Mode.HANG and sandbox.get_node("Presentation").message.text == "Phía trên mép không đủ chỗ trèo", "blocked headroom rejects mantle and explains why")
	ceiling.queue_free()
	await ticks(2)
	await ticks(32)
	Input.action_release("climb_up")
	Input.action_release("grab")
	await ticks(5)
	check(player.position.x > 3900 and player.position.y <= 740.1 and player.is_on_floor(), "clear mantle places player safely on top")
	check(player.air_jumps_left == 1, "completed mantle refreshes extra jump")
	await reset_at(Vector2(3882, 820))
	Input.action_press("grab")
	await ticks(2)
	Input.action_release("grab")
	await ticks(5)
	check(player.traversal.mode == TraversalMotor.Mode.FREE and player.velocity.y > 0, "releasing C drops from ledge")
	var smooth: StaticBody2D = fixture(Rect2(3600, 700, 80, 200))
	await reset_at(Vector2(3582, 850))
	Input.action_press("grab")
	await ticks(4)
	check(player.traversal.mode == TraversalMotor.Mode.FREE, "untagged terrain cannot be gripped")
	smooth.queue_free()
	await reset_at(Vector2(3882, 920))
	Input.action_press("grab")
	await ticks(2)
	sandbox.set_paused(true)
	var paused_at: Vector2 = player.position
	await ticks(5)
	check(player.position == paused_at, "pause freezes traversal position")
	sandbox.set_paused(false)
	await ticks(3)
	check(player.traversal.mode == TraversalMotor.Mode.FREE and player.input_locked, "held grab cannot reattach after resume")
	release_all()
	await ticks(2)
	Input.action_press("grab")
	await ticks(3)
	check(player.traversal.mode == TraversalMotor.Mode.WALL, "fresh grab works after resume")
	var damage := DamageEvent.new()
	damage.source_id = 42
	damage.target_id = player.health.get_instance_id()
	damage.attack_instance_id = 1
	damage.damage = 10
	damage.direction = Vector2.LEFT
	player.health.receive(damage)
	check(player.traversal.mode == TraversalMotor.Mode.FREE and player.state == SandboxPlayer.State.HURT, "damage interrupts wall grip")
	await reset_at(Vector2(4058, 820), -1)
	Input.action_press("grab")
	await ticks(2)
	check(player.traversal.mode == TraversalMotor.Mode.HANG and player.traversal.direction == -1, "ledge hang works facing left")
	Input.action_press("climb_up")
	await ticks(32)
	release_all()
	await ticks(4)
	check(player.position.x < 4040 and player.is_on_floor(), "left-facing mantle clears edge")
	await reset_at(Vector2(3882, 820))
	Input.action_press("grab")
	await ticks(2)
	Input.action_press("climb_up")
	await ticks(4)
	var obstacle: StaticBody2D = fixture(Rect2(3860, 640, 70, 70))
	await ticks(14)
	check(player.traversal.mode == TraversalMotor.Mode.FREE and player.position.y > 740, "new obstacle interrupts mantle without teleporting through ceiling")
	obstacle.queue_free()
	await reset_at(Vector2(3882, 940))
	Input.action_press("grab")
	await ticks(2)
	var budget: int = player.air_jumps_left
	await ticks(10)
	check(player.air_jumps_left == budget, "gripping wall does not refresh air jump budget")
	await reset_at(Vector2(3882, 1140))
	Input.action_press("grab")
	Input.action_press("climb_up")
	await ticks(15)
	Input.action_release("grab")
	Input.action_release("climb_up")
	await ticks(1)
	Input.action_press("jump")
	await ticks(1)
	check(player.air_jumps_left == 0 and player.coyote_left == 0, "long wall climb does not preserve a stale ground coyote jump")
	var temporary: StaticBody2D = fixture(Rect2(3600, 600, 80, 300), true)
	await reset_at(Vector2(3582, 780))
	Input.action_press("grab")
	await ticks(2)
	temporary.queue_free()
	await ticks(2)
	check(player.traversal.mode == TraversalMotor.Mode.FREE, "destroyed grip surface detaches safely")
	var moving := AnimatableBody2D.new()
	moving.position = Vector2(3600, 600)
	moving.collision_layer = 1
	moving.add_to_group("climbable")
	var moving_shape := RectangleShape2D.new()
	moving_shape.size = Vector2(80, 300)
	var moving_collision := CollisionShape2D.new()
	moving_collision.position = Vector2(40, 150)
	moving_collision.shape = moving_shape
	moving.add_child(moving_collision)
	sandbox.add_child(moving)
	await reset_at(Vector2(3582, 780))
	Input.action_press("grab")
	await ticks(2)
	check(player.traversal.mode == TraversalMotor.Mode.FREE, "moving surfaces are excluded from static grip contract")
	moving.queue_free()
	sandbox.start_traversal()
	check(player.spawn_position == Vector2(3450, 900), "T entry has safe traversal checkpoint")
	await reset_at(Vector2(4320, 650))
	await ticks(4)
	check(sandbox.traversal_checkpoint == &"grove_rest", "rest ledge activates checkpoint")
	player.respawn()
	check(player.position == Vector2(4320, 650) and player.air_jumps_left == 1, "retry restores new checkpoint and jump budget")
	var frames: SpriteFrames = player.get_node("Visuals/Sprite").sprite_frames
	check(frames.get_frame_count(&"wall_climb_right") == 2 and frames.get_frame_count(&"wall_climb_left") == 2 and frames.get_frame_count(&"mantle_right") == 4, "wall climbing and mantle have authored directional frames")
	var count_before: int = player.get_node("Visuals").effects.size()
	player.movement_event.emit(&"air_jump")
	check(player.get_node("Visuals").effects.size() > count_before, "air jump event spawns original traversal VFX")
	var game_settings: Node = root.get_node("GameSettings")
	game_settings.set_option("reduced_flash", true, false)
	check(player.get_node("Visuals").effects[-1].reduced, "reduced flash updates traversal effects already alive")
	await ticks(30)
	player.respawn()
	check(player.get_node("Visuals").effects.is_empty(), "respawn clears traversal VFX")
	sandbox.leave_traversal()
	check(player.spawn_position == sandbox.start_position and not sandbox.traversal_active, "E leave restores original sandbox checkpoint")
	release_all()
	print("Failures: ", failures)
	sandbox.queue_free()
	await process_frame
	quit(1 if failures else 0)
