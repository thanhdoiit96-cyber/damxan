extends SceneTree
var failures: int = 0

func _initialize() -> void:
	call_deferred("run")

func check(ok: bool, message: String) -> void:
	print(("PASS " if ok else "FAIL ") + message)
	if not ok:
		failures += 1

func run() -> void:
	for kind in ["guard", "brute", "boss"]:
		var path: String = "res://scenes/bosses/sandbox_boss.tscn" if kind == "boss" else "res://scenes/enemies/sandbox_%s.tscn" % kind
		var actor: CharacterBody2D = load(path).instantiate()
		root.add_child(actor)
		actor.set_physics_process(false)
		var visual: Node2D = actor.get_node("Visuals")
		check(visual.role == StringName(kind), kind + " has distinct visual role")
		check(not actor.get_node("Body").visible, kind + " replaces greybox body")
		var original_shape: Vector2 = actor.get_node("CollisionShape2D").shape.size
		var states: Dictionary = SandboxBoss.State if kind == "boss" else SandboxGuard.State
		for state_name in ["TELEGRAPH", "ATTACK", "STAGGER", "RECOVER", "DEAD"]:
			actor.state = states[state_name]
			actor.facing = -1
			visual.refresh()
			check(visual.pose == StringName(state_name) and visual.scale.x == -1, kind + " reads " + state_name + " and facing")
		check(actor.get_node("CollisionShape2D").shape.size == original_shape and actor.combat.phase == MeleeCombat.Phase.IDLE, kind + " presentation preserves collision and combat")
		actor.queue_free()
		await process_frame
	print("Failures: ", failures)
	quit(1 if failures else 0)
