extends SceneTree
var failures: int = 0
func _initialize() -> void:
	call_deferred("run")
func check(ok: bool, title: String) -> void:
	print(("PASS " if ok else "FAIL ") + title)
	if not ok:
		failures += 1
func ticks(count: int = 2) -> void:
	for i in range(count):
		await physics_frame
		await process_frame
func run() -> void:
	var level: Node2D = load("res://scenes/levels/tutorial/guided_tutorial.tscn").instantiate()
	var unrelated_prop := Node2D.new()
	level.get_node("EditTerrain/Goals").add_child(unrelated_prop)
	root.add_child(level)
	if level.story.opened:
		level.story.skip_button.pressed.emit()
	level.set_physics_process(false)
	await ticks()
	var card: PanelContainer = level.get_node("HUD/Guidance")
	check(card.visible and not level.course_background.visible, "compact guidance replaces full width debug header")
	check(card.objective_rows().size() == 1 and card.goal_marker.visible and card.goal_marker.position.x == 260, "move lesson exposes goal marker without new trigger")
	check(card.goal_marker.get_child_count() == 0 and not card.goal_marker is CollisionObject2D, "goal marker has no collision or trigger")
	check(unrelated_prop.visible, "goal setup only hides lesson markers")
	level.progress.furthest_lesson_index = 6
	level.visit_unlocked_section(&"lesson/traversal")
	await ticks()
	var slab := level.get_node("EditTerrain/Props/MossySteppingSlab") as StaticBody2D
	check(slab.is_visible_in_tree() and not slab.get_node("Collision").disabled, "the stepping slab stays visible and solid")
	check(card.objective_rows().size() == 3 and not card.objective_rows()[0].done, "Grove shows catch, wall transfer and exit as separate objectives")
	check(card.objective_rows()[0].active and not card.objective_rows()[1].active and not card.objective_rows()[2].active, "only the current traversal step is emphasized")
	check(card.objective_labels[0].visible and not card.objective_labels[1].visible and not card.checkpoint.visible, "compact checklist hides inactive steps and checkpoint details")
	var compact_area: float = card.size.x * card.size.y
	card.details.button_pressed = true
	await ticks(4)
	check(card.objective_labels[1].visible and card.checkpoint.visible and card.size.x * card.size.y > compact_area, "detail toggle expands the checklist and restores hints")
	card.details.button_pressed = false
	level.progress.record_event(&"swing_grip")
	check(card.objective_rows()[0].done and not card.objective_rows()[1].done and not card.objective_rows()[2].done, "swing proof does not falsely complete wall transfer or exit")
	check(not card.objective_rows()[0].active and card.objective_rows()[1].active and not card.objective_rows()[2].active, "emphasis advances when the current step completes")
	level.player.traversal.mode = TraversalMotor.Mode.SWING
	check(card.contextual_hint().contains("bật nhảy") and card.contextual_hint().contains("thả tay"), "swing guidance explains both exits")
	level.player.traversal.cancel(false)
	level._activate_checkpoint(&"grove_rest", level.traversal_layout.checkpoints[&"grove_rest"])
	await ticks()
	check(not card.toast.visible and card.toast_left > 0, "compact HUD keeps a checkpoint update unobtrusive")
	card.details.button_pressed = true
	await ticks()
	check(card.toast.visible and card.toast.text.contains("Điểm nghỉ trong rừng"), "expanded HUD shows checkpoint arrival")
	card.details.button_pressed = false
	var timer_before: float = card.toast_left
	level.set_paused(true)
	await ticks(10)
	check(is_equal_approx(card.toast_left, timer_before), "pause preserves checkpoint notice duration")
	level.set_paused(false)
	level.visit_unlocked_section(&"lesson/encounter")
	check(card.objective_rows()[0].active and card.objective_rows()[1].active, "both available encounter objectives are emphasized")
	level.partner.health.current_health = 0
	var rows: Array = card.objective_rows()
	check(rows[0].done and not rows[1].done, "encounter tracks Guard and Brute independently")
	level.visit_unlocked_section(&"lesson/boss")
	check(card.contextual_hint().contains("bắt đầu khi sẵn sàng"), "boss guidance waits for deliberate start")
	var bindings: Node = root.get_node("InputBindings")
	bindings.rebind(&"interact", 0, KEY_H, false)
	await ticks()
	check(card.context.text.begins_with("H:"), "context hint follows custom key")
	root.get_node("GameSettings").set_option("text_scale", 1.5, false)
	await ticks(4)
	check(card.position.x >= 0 and card.get_end().x <= root.get_visible_rect().size.x and card.get_end().y < root.get_visible_rect().size.y - 100, "guidance fits viewport at 150 percent text")
	var vitals: PanelContainer = level.get_node("Presentation").hud
	check(vitals.position == Vector2(24, 24) and card.position.y == 24 and is_equal_approx(card.get_end().x, root.get_visible_rect().size.x - 24) and vitals.get_end().x < card.position.x, "health and checklist occupy opposite top corners")
	check(level.boss_bar.position.y > card.get_end().y, "boss health stays below objective panel")
	level.player.fail()
	await ticks(2)
	check(not card.visible, "defeat hides gameplay guidance behind recovery")
	check(level.progress.lesson_index == 6 and not level.progress.completed, "guidance never advances or completes lessons")
	bindings.reset_defaults(false)
	root.get_node("GameSettings").set_option("text_scale", 1.0, false)
	level.queue_free()
	await ticks()
	quit(1 if failures else 0)
