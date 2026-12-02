extends PanelContainer
## DRAFT presentation only. Simulation owns proofs, gates and checkpoints.
var level: Node
var heading: Label
var objectives: Label
var context: Label
var checkpoint: Label
var toast: Label
var checkpoint_seen: StringName = &""
var toast_left: float = 0.0
var goal_marker: Node2D

func _ready() -> void:
	level = get_parent().get_parent()
	goal_marker = preload("res://scripts/levels/trail_goal_marker.gd").new()
	goal_marker.name = "TrailGoalMarker"
	level.add_child(goal_marker)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.035, 0.075, 0.11, 0.9)
	style.border_color = Color("729b94")
	style.border_width_left = 4
	style.content_margin_left = 20
	style.content_margin_right = 20
	style.content_margin_top = 14
	style.content_margin_bottom = 14
	add_theme_stylebox_override("panel", style)
	var column := VBoxContainer.new()
	column.mouse_filter = Control.MOUSE_FILTER_IGNORE
	column.add_theme_constant_override("separation", 8)
	add_child(column)
	var draft := Label.new()
	draft.text = "GUIDED TRAIL / DRAFT - UNAPPROVED"
	draft.modulate = Color("a2bbb8")
	column.add_child(draft)
	heading = _label(column)
	objectives = _label(column)
	context = _label(column)
	context.modulate = Color("e6d5a4")
	checkpoint = _label(column)
	checkpoint.modulate = Color("a2bbb8")
	toast = _label(column)
	toast.modulate = Color("b5ecd7")
	get_node("/root/GameSettings").changed.connect(_scale_text)
	_scale_text()

func _label(parent: Node) -> Label:
	var label := Label.new()
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(label)
	return label

func _scale_text() -> void:
	var factor: float = get_node("/root/GameSettings").values.text_scale
	var font := Theme.new()
	font.default_font_size = roundi(19 * factor)
	theme = font
	heading.add_theme_font_size_override("font_size", roundi(24 * factor))
	checkpoint.add_theme_font_size_override("font_size", roundi(16 * factor))

func objective_rows() -> Array[Dictionary]:
	var rows: Array[Dictionary] = []
	var progress: TutorialProgress = level.progress
	var lesson: TutorialLesson = progress.lesson()
	var names: Dictionary = {&"combo_finisher": "Land the third combo hit", &"air_jump": "Perform a double jump", &"partner_parry": "Parry the training partner", &"swing_grip": "Catch a swing point", &"swing_mantle_completed": "Pull up from the wall swing", &"boss_started": "Start the boss when ready"}
	for event in lesson.required_events:
		rows.append({"text": names.get(event, str(event)), "done": progress.proofs.has(event)})
	if lesson.reach_x >= 0:
		rows.append({"text": "Reach the trail marker", "done": level.player.position.x >= lesson.reach_x and level.player.is_on_floor()})
	match lesson.condition_key:
		&"enemies_defeated":
			rows.append({"text": "Defeat Guard", "done": level.partner.health.current_health <= 0})
			rows.append({"text": "Defeat Brute", "done": level.brute.health.current_health <= 0})
		&"traversal_complete":
			rows.append({"text": "Reach the Grove exit", "done": level.traversal_completed})
		&"boss_defeated":
			rows.append({"text": "Defeat the tutorial boss", "done": level.tutorial_boss.health.current_health <= 0})
	return rows

func contextual_hint() -> String:
	if level.progress.completed or level.player.health.current_health <= 0:
		return ""
	var actor: SandboxPlayer = level.player
	var lesson: TutorialLesson = level.progress.lesson()
	if lesson.id == &"boss" and not level.boss_fight_started:
		return "E: begin when ready. R: return to the rest checkpoint."
	if actor.traversal.mode == TraversalMotor.Mode.SWING:
		if actor.traversal.swing_has_exit():
			return "Hold C and swing toward the green lip with D. Grab is automatic when the lip is in reach."
		return "Hold C and use A/D to swing. Press Space to leap, or release C to drop."
	if actor.traversal.mode == TraversalMotor.Mode.HANG:
		return "Lip caught. Space: pull up. S: drop."
	if actor.combat.queued:
		return "Next strike queued."
	if actor.combat.can_queue_combo():
		return "J: chain the next hit now."
	if lesson.id == &"parry" and actor.position.x < 2500:
		return "Continue right to the training court."
	if lesson.id == &"traversal":
		if actor.position.x >= 5740:
			return "Follow the path right to the exit. Check any unfinished objective above."
		if actor.equipment.state == EquipmentTransition.State.STOWING:
			return "Stowing gear. Jump and hold C to catch the ring."
		return lesson.hint
	return lesson.hint

func _process(delta: float) -> void:
	if level.progress == null:
		return
	var progress: TutorialProgress = level.progress
	var bindings: Node = get_node("/root/InputBindings")
	position = Vector2(24, 24)
	custom_minimum_size.x = minf(860, get_viewport_rect().size.x - 48)
	size.x = custom_minimum_size.x
	heading.text = "%d / %d  %s" % [progress.lesson_index + 1, level.tutorial_flow.lessons.size(), progress.lesson().title]
	var lines: PackedStringArray = []
	for row in objective_rows():
		lines.append(("[done] " if row.done else "[ ] ") + row.text)
	objectives.text = "\n".join(lines)
	context.text = bindings.hint(contextual_hint())
	context.visible = not context.text.is_empty()
	checkpoint.text = "Checkpoint: %s  |  P: settings / keys" % level.checkpoint_title()
	if progress.lesson().id == &"boss" and level.boss_fight_started:
		checkpoint.text += "\nBoss phase %d | HP %d / %d" % [level.tutorial_boss.phase_number, level.tutorial_boss.health.current_health, level.tutorial_boss.health.max_health]
	if progress.checkpoint_id != checkpoint_seen:
		if checkpoint_seen != &"":
			toast_left = 3.0
		checkpoint_seen = progress.checkpoint_id
	if not get_tree().paused:
		toast_left = maxf(0, toast_left - delta)
	toast.text = "CHECKPOINT REACHED - " + level.checkpoint_title()
	toast.visible = toast_left > 0 and level.player.health.current_health > 0 and not progress.completed
	visible = level.player.health.current_health > 0 and not progress.completed
	goal_marker.visible = visible and progress.lesson().reach_x >= 0
	goal_marker.position = Vector2(progress.lesson().reach_x, progress.lesson().floor_y)
	level.boss_bar.position = Vector2(24, position.y + size.y + 12)
	level.boss_bar.size.x = size.x
