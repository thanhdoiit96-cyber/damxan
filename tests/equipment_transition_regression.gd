extends SceneTree
var failures: int = 0
func _initialize() -> void:
	call_deferred("run")
func check(ok: bool, label: String) -> void:
	print(("PASS " if ok else "FAIL ") + label)
	if not ok:
		failures += 1
func ticks(count: int = 2) -> void:
	for i in range(count):
		await physics_frame
		await process_frame
func run() -> void:
	var level: Node2D = load("res://scenes/levels/sandbox/equipment_sandbox.tscn").instantiate()
	root.add_child(level)
	await ticks(6)
	var actor: SandboxPlayer = level.player
	var gear: EquipmentTransition = level.equipment
	check(actor.equipment == gear and gear.state == EquipmentTransition.State.READY, "opt-in equipment component starts ready")
	check(not gear.select_loadout(&"unknown"), "unknown loadout rejected")
	for id in EquipmentTransition.LOADOUTS:
		gear.select_loadout(id)
		actor.respawn()
		await ticks(4)
		gear.request_stow()
		await ticks(12)
		check(gear.state == EquipmentTransition.State.STOWING and gear.storage_weight() > 0 and gear.storage_weight() < 1 and not gear.hands_free(), str(id) + " moves continuously toward storage before freeing hands")
		await ticks(20)
		check(gear.state == EquipmentTransition.State.SECURED and gear.hands_free(), str(id) + " secures all visible items")
		check(gear.item_ids().size() == (2 if id == &"dao_shield" else 1), str(id) + " has one representation per item")
		gear.request_draw()
		await ticks(5)
		check(gear.state == EquipmentTransition.State.DRAWING and gear.storage_weight() < 1, str(id) + " draws with transition instead of teleporting")
		await ticks(28)
		check(gear.state == EquipmentTransition.State.READY and gear.displayed_loadout == id, str(id) + " restores requested ready loadout")
	gear.request_stow()
	await ticks(10)
	var elapsed: float = gear.elapsed
	level.set_paused(true)
	await ticks(10)
	check(gear.elapsed == elapsed, "pause freezes equipment transfer")
	level.set_paused(false)
	await ticks(3)
	check(gear.elapsed > elapsed, "resume continues same transfer")
	actor.hurt_left = 0.2
	var weight: float = gear.storage_weight()
	await ticks(3)
	check(is_equal_approx(gear.storage_weight(), weight), "hurt suspends transfer without duplicating item")
	actor.fail()
	await ticks(3)
	check(is_equal_approx(gear.storage_weight(), weight), "death does not continue equipment animation")
	gear.select_loadout(&"spear")
	actor.respawn()
	await ticks(5)
	check(gear.state == EquipmentTransition.State.READY and gear.displayed_loadout == &"spear", "retry restores safe requested profile")
	actor.position = Vector2(628, 800)
	await ticks(4)
	Input.action_press("grab")
	Input.action_press("climb_up")
	await ticks(10)
	check(actor.traversal.mode == TraversalMotor.Mode.FREE and not gear.hands_free(), "cannot start climbing before stow completes")
	var saw_traversal: bool = false
	var unsafe: bool = false
	var saw_mantle: bool = false
	for i in range(180):
		await ticks(1)
		if actor.traversal.mode != TraversalMotor.Mode.FREE:
			saw_traversal = true
			unsafe = unsafe or not gear.hands_free()
		if actor.traversal.mode == TraversalMotor.Mode.MANTLE:
			saw_mantle = true
	Input.action_release("grab")
	Input.action_release("climb_up")
	await ticks(35)
	check(saw_traversal and not unsafe, "real wall/ledge traversal always has secured equipment")
	check(saw_mantle and actor.position.y < 650, "equipment integration permits real mantle completion")
	check(gear.state == EquipmentTransition.State.READY and gear.displayed_loadout == &"spear", "mantle exit restores weapon without repeated stow loop")
	gear.request_stow()
	await ticks(30)
	gear.select_loadout(&"crossbow")
	check(gear.displayed_loadout == &"spear", "selection while secured retains old visible item until restore")
	gear.request_draw()
	await ticks(30)
	check(gear.state == EquipmentTransition.State.READY and gear.displayed_loadout == &"crossbow", "restore uses latest requested profile")
	Input.action_press("attack")
	Input.action_press("parry")
	await ticks(2)
	check(actor.combat.phase == MeleeCombat.Phase.IDLE and actor.health.parry_left == 0, "attachment lab does not pretend crossbow is generic melee combat")
	Input.action_release("attack")
	Input.action_release("parry")
	gear.request_stow()
	await ticks(30)
	gear.request_draw()
	await ticks(8)
	var before_reverse: float = gear.storage_weight()
	gear.request_stow()
	gear.advance(0)
	check(is_equal_approx(before_reverse, gear.storage_weight()), "new stow request reverses draw without attachment jump")
	actor.fail()
	await ticks(30)
	check(level.get_node("FailureMenu").opened and paused, "lab defeat uses shared recovery menu")
	level.get_node("FailureMenu").retry_checkpoint()
	await ticks(3)
	check(not paused and gear.state == EquipmentTransition.State.READY and actor.health.current_health > 0, "recovery restores equipment and unpauses")
	level.queue_free()
	await ticks()
	var normal: SandboxPlayer = load("res://scenes/player/player.tscn").instantiate()
	root.add_child(normal)
	check(normal.equipment == null, "normal player has no equipment-demo behavior enabled")
	normal.queue_free()
	await ticks()
	print("Failures: ", failures)
	quit(1 if failures else 0)
