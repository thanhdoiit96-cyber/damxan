extends PanelContainer
const UI := preload("res://scripts/ui/dam_san_theme.gd")
const GOAL_MARKER := preload("res://scripts/levels/trail_goal_marker.gd")
var level: Node
var heading: Label
var details: Button
var checklist: VBoxContainer
var objective_labels: Array[Label] = []
var context: Label
var checkpoint: Label
var toast: Label
var checkpoint_seen: StringName = &""
var toast_left: float = 0.0
var goal_marker: Node2D

func _ready() -> void:
	level = get_parent().get_parent()
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	var style := UI.surface(Color("191923b5"), Color("8c6556a8"), 1, 8)
	style.border_width_right = 2
	add_theme_stylebox_override("panel", style)
	var column := VBoxContainer.new()
	column.mouse_filter = Control.MOUSE_FILTER_IGNORE
	column.add_theme_constant_override("separation", 3)
	add_child(column)
	var header := HBoxContainer.new()
	header.mouse_filter = Control.MOUSE_FILTER_IGNORE
	column.add_child(header)
	heading = _label(header)
	heading.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	heading.modulate = UI.MUTED
	details = Button.new()
	details.toggle_mode = true
	details.text = "Chi tiết"
	details.tooltip_text = "Hiện các bước và hướng dẫn thao tác"
	details.toggled.connect(func(expanded: bool) -> void:
		details.text = "Thu gọn" if expanded else "Chi tiết"
		details.release_focus()
	)
	header.add_child(details)
	UI.hover_feedback(details)
	checklist = VBoxContainer.new()
	checklist.mouse_filter = Control.MOUSE_FILTER_IGNORE
	checklist.add_theme_constant_override("separation", 2)
	column.add_child(checklist)
	context = _label(column)
	context.modulate = UI.COPPER
	checkpoint = _label(column)
	checkpoint.modulate = UI.MUTED
	toast = _label(column)
	toast.modulate = UI.JADE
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
	theme = UI.build(factor)
	heading.add_theme_font_size_override("font_size", roundi(17 * factor))
	details.add_theme_font_size_override("font_size", roundi(16 * factor))
	for state in ["normal", "hover", "pressed"]:
		details.add_theme_stylebox_override(state, UI.surface(Color("312a36"), Color("806057"), 1, 4))
	context.add_theme_font_size_override("font_size", roundi(17 * factor))
	checkpoint.add_theme_font_size_override("font_size", roundi(16 * factor))

func objective_rows() -> Array[Dictionary]:
	var rows: Array[Dictionary] = []
	var progress: TutorialProgress = level.progress
	var lesson: TutorialLesson = progress.lesson()
	var names: Dictionary = {&"combo_finisher": "Đánh trúng đòn thứ ba trong combo", &"air_jump": "Thực hiện nhảy đôi", &"partner_parry": "Gạt đòn của bạn tập", &"swing_grip": "Bám vào một điểm đu", &"swing_mantle_completed": "Bám mép vách và trèo lên", &"boss_started": "Bắt đầu trận đấu trùm"}
	for event in lesson.required_events:
		rows.append({"text": names.get(event, str(event)), "done": progress.proofs.has(event)})
	if lesson.reach_x >= 0:
		rows.append({"text": "Đến cột mốc trên đường", "done": level.player.position.x >= lesson.reach_x and level.player.is_on_floor()})
	match lesson.condition_key:
		&"enemies_defeated":
			rows.append({"text": "Hạ %s" % level.partner.config.display_name, "done": level.partner.health.current_health <= 0})
			rows.append({"text": "Hạ %s" % level.brute.config.display_name, "done": level.brute.health.current_health <= 0})
		&"traversal_complete":
			rows.append({"text": "Đến lối ra khỏi rừng", "done": level.traversal_completed})
		&"boss_defeated":
			rows.append({"text": "Hạ %s" % level.tutorial_boss.config.display_name, "done": level.tutorial_boss.health.current_health <= 0})
	var waiting_for_current := false
	for row in rows:
		row.active = not row.done and not waiting_for_current
		if row.active and lesson.condition_key != &"enemies_defeated":
			waiting_for_current = true
	return rows

func _update_checklist() -> void:
	var rows := objective_rows()
	while objective_labels.size() < rows.size():
		objective_labels.append(_label(checklist))
	for i in objective_labels.size():
		var label := objective_labels[i]
		label.visible = i < rows.size() and (details.button_pressed or rows[i].active)
		if not label.visible:
			continue
		var row := rows[i]
		var symbol := "✓" if row.done else ("◆" if row.active else "□")
		label.text = "%s  %s" % [symbol, row.text]
		var color := UI.PARCHMENT if row.active else (Color("91a39a") if row.done else Color("a79ca9"))
		label.add_theme_color_override("font_color", color)

func contextual_hint() -> String:
	if level.progress.completed or level.player.health.current_health <= 0:
		return ""
	var actor: SandboxPlayer = level.player
	var lesson: TutorialLesson = level.progress.lesson()
	if lesson.id == &"boss" and not level.boss_fight_started:
		return "E: bắt đầu khi sẵn sàng. R: trở về điểm nghỉ."
	if actor.traversal.mode == TraversalMotor.Mode.SWING:
		if actor.traversal.swing_has_exit():
			if actor.traversal.assisted_swing:
				return "D: đu về mỏm đá phủ rêu. Nhân vật tự bám khi tới tầm."
			return "Giữ C và dùng D để đu về mỏm đá phủ rêu. Nhân vật tự bám khi tới tầm."
		if actor.traversal.assisted_swing:
			return "A/D: đu. Space: bật nhảy. S: thả tay."
		return "Giữ C và dùng A/D để đu. Nhấn Space để bật nhảy, hoặc thả C để rơi."
	if actor.traversal.mode == TraversalMotor.Mode.HANG:
		return "Đã bám mép. Space: trèo lên. S: thả tay."
	if actor.combat.queued:
		return "Đã nhận lệnh ra đòn tiếp theo."
	if actor.combat.can_queue_combo():
		return "J: nối đòn tiếp theo."
	if lesson.id == &"parry" and actor.position.x < 2500:
		return "Đi tiếp về bên phải để đến sân tập."
	if lesson.id == &"traversal":
		if actor.position.x >= 5740:
			return "Theo đường bên phải đến lối ra và kiểm tra các mục tiêu còn lại."
		if actor.equipment.state == EquipmentTransition.State.STOWING:
			return "Nhảy và nhấn C để bám dây leo. Vũ khí tự cất khi bám."
		return lesson.hint
	return lesson.hint

func _process(delta: float) -> void:
	if level.progress == null:
		return
	var progress: TutorialProgress = level.progress
	var bindings: Node = get_node("/root/InputBindings")
	var viewport_width := get_viewport_rect().size.x
	var expanded := details.button_pressed
	custom_minimum_size.x = minf(540.0 if expanded else 352.0, viewport_width * 0.40)
	heading.text = "%d / %d  %s" % [progress.lesson_index + 1, level.tutorial_flow.lessons.size(), progress.lesson().title] if expanded else "Bài %d / %d" % [progress.lesson_index + 1, level.tutorial_flow.lessons.size()]
	_update_checklist()
	context.text = bindings.hint(contextual_hint() if expanded else _compact_hint())
	context.visible = not context.text.is_empty()
	checkpoint.text = "Điểm lưu · %s" % level.checkpoint_title()
	checkpoint.visible = expanded
	if progress.lesson().id == &"boss" and level.boss_fight_started:
		checkpoint.text += "\n%s · Giai đoạn %d · Sinh lực %d / %d" % [level.tutorial_boss.config.display_name, level.tutorial_boss.phase_number, level.tutorial_boss.health.current_health, level.tutorial_boss.health.max_health]
	if progress.checkpoint_id != checkpoint_seen:
		if checkpoint_seen != &"":
			toast_left = 3.0
		checkpoint_seen = progress.checkpoint_id
	if not get_tree().paused:
		toast_left = maxf(0, toast_left - delta)
	toast.text = "Đã tới điểm lưu · " + level.checkpoint_title()
	toast.visible = expanded and toast_left > 0 and level.player.health.current_health > 0 and not progress.completed
	visible = level.player.health.current_health > 0 and not progress.completed
	var next_goal := level.get_node("EditTerrain/Goals").get_node_or_null(NodePath(progress.lesson().id)) as GOAL_MARKER
	if goal_marker != next_goal:
		if goal_marker != null:
			goal_marker.hide()
		goal_marker = next_goal
	if goal_marker != null:
		goal_marker.visible = visible and goal_marker.show_in_game
	reset_size()
	position = Vector2(viewport_width - size.x - 24, 24)
	level.boss_bar.position = Vector2(position.x, position.y + size.y + 12)
	level.boss_bar.size.x = size.x

func _compact_hint() -> String:
	var actor: SandboxPlayer = level.player
	var lesson_id: StringName = level.progress.lesson().id
	var mode: TraversalMotor.Mode = actor.traversal.mode
	if mode == TraversalMotor.Mode.HANG:
		return "Space: trèo · S: thả"
	if mode == TraversalMotor.Mode.SWING:
		return "Giữ C + D: tới mép vách" if actor.traversal.swing_has_exit() else "A/D: đu · Space: bật nhảy"
	if actor.combat.can_queue_combo() and not actor.combat.queued:
		return "J: nối đòn"
	match lesson_id:
		&"move": return "A/D: di chuyển"
		&"combo": return "J: đánh"
		&"double_jump": return "Space → thả → Space"
		&"parry": return "K: gạt sát nhịp đòn"
		&"traversal": return "Đi tiếp tới lối ra" if actor.position.x >= 5740 else "Nhảy và nhấn C để bám dây leo"
		&"boss": return "E: bắt đầu" if not level.boss_fight_started else ""
	return ""
