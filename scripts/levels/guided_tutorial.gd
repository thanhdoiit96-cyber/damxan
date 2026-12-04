extends "res://scripts/levels/movement_sandbox.gd"

const UI := preload("res://scripts/ui/dam_san_theme.gd")
const MENU_CORNERS := preload("res://scripts/ui/menu_corners.gd")
const WOVEN_RULE := preload("res://scripts/ui/woven_rule.gd")
const GOAL_MARKER := preload("res://scripts/levels/trail_goal_marker.gd")
const STORY := preload("res://scripts/ui/story_sequence.gd")
const VILLAGE := preload("res://assets/ui/dam-san-longhouse-village.png")
const SHIELD := preload("res://data/enemies/trail_shield.tres")
const ARCHER := preload("res://data/enemies/trail_archer.tres")
const OPENING := [
	["Người kể", "Sáng ấy, dưới hiên nhà dài, người đan gùi, người sửa soạn ra rẫy. Đăm Săn còn nghe tiếng gọi từ đầu cầu thang."],
	["Hơ Bhị", "Đăm Săn, qua bãi tập rồi ra đường rẫy nhé. Hơ Nhị còn ở đầu buôn."],
	["Đăm Săn", "Tôi đi một lát rồi về."],
]
const TO_THE_GROVE := [
	["Người đưa tin", "Mtao Grư đã đưa Hơ Nhị đi. Người trong buôn thấy họ rẽ xuống suối."],
	["Hơ Bhị", "Chỗ bờ đất có dấu Hơ Nhị để lại. Nhìn lên vách, sẽ thấy lối qua."],
]
const ENDING := [
	["Người kể", "Bên kia vách, dấu chỉ đường vẫn còn. Đường xuống suối đã mở."],
	["Đăm Săn", "Từ đây, tôi sẽ lần theo dấu đến buôn Mtao Grư."],
]

@export var tutorial_flow: TutorialFlow
var trail_platforms: Array[Rect2] = []
@export var course_boss_config: BossConfig
var section_saves: Dictionary = {}
var boss_fight_started: bool = false
var progress: TutorialProgress
var gates: Array[StaticBody2D] = []
var partner: SandboxGuard
var tutorial_boss: SandboxBoss
var lesson_checkpoints: Dictionary = {}
var boss_cue: AudioStreamPlayer
var boss_bar: ProgressBar
var completion_panel: PanelContainer
var replay_button: Button
var course_background: ColorRect
var lesson_hint: Label
var story: STORY
var stream_button: Button

func _ready() -> void:
	var returning: bool = not get_node("/root/RunSession").tutorial_state.is_empty()
	_read_editable_traversal()
	trail_platforms = $EditTerrain.collect_banks(&"Lessons", self, traversal_layout)
	for goal in $EditTerrain/Goals.get_children():
		if goal is GOAL_MARKER:
			goal.hide()
	tutorial_flow = tutorial_flow.duplicate()
	var lessons: Array[TutorialLesson] = []
	for source in tutorial_flow.lessons:
		var lesson := source.duplicate() as TutorialLesson
		lesson.checkpoint_position = traversal_layout.checkpoints.get(lesson.checkpoint_id, lesson.checkpoint_position)
		var gate := $EditTerrain/Gates.get_node_or_null(NodePath(lesson.id))
		if gate != null:
			lesson.gate_x = gate.position.x
			lesson.floor_y = gate.position.y
		else:
			lesson.gate_x = -1.0
		var goal := $EditTerrain/Goals.get_node_or_null(NodePath(lesson.id)) as GOAL_MARKER
		if goal != null:
			lesson.reach_x = to_local(goal.global_position).x
		lessons.append(lesson)
	tutorial_flow.lessons = lessons
	$CameraRig.fall_stop_y = traversal_layout.fall_stop_y
	$CameraRig.limit_left = traversal_layout.left_limit
	super._ready()
	if swing_tether != null:
		swing_tether.default_color = Color("65704b")
	$HUD/Instructions.text = "GUIDED TUTORIAL | NON-CANON PROTOTYPE"
	$HUD/Controls.text = "A/D: move | Space: jump | C: swing grip | J: combo | K: parry/guard | P: settings | R: checkpoint | N: restart"
	$HUD/CombatCue.add_theme_font_size_override("font_size", 23)
	$HUD/CombatCue.offset_right = 1880
	$HUD/CombatCue.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	$TrainingDummy/Label.position = Vector2(-48, -150)
	$TrainingDummy.use_tutorial_art()
	$TrainingDummy.health.minimum_combat_health = 1.0
	partner = $SandboxGuard
	partner.get_node("Visuals").use_tutorial_art(1, true)
	player.respawned.connect(partner.reset)
	coordinator = AttackCoordinator.new()
	coordinator.process_mode = Node.PROCESS_MODE_PAUSABLE
	add_child(coordinator)
	brute = $SandboxGuard2
	brute.coordinator = coordinator
	for actor in find_children("*", "CharacterBody2D", true, false):
		if actor is SandboxGuard:
			actor.patrol_enabled = false
			actor.get_node("Label").hide()
	player.respawned.connect(brute.reset)
	tutorial_boss = preload("res://scenes/bosses/sandbox_boss.tscn").instantiate()
	tutorial_boss.name = "TutorialBoss"
	tutorial_boss.position = $EditTerrain.point(^"Actors/TrailBoss", self)
	tutorial_boss.target = player
	tutorial_boss.config = (course_boss_config if course_boss_config != null else tutorial_boss.config).duplicate()
	tutorial_boss.config.arena_left = 5920
	tutorial_boss.config.arena_right = 6740
	add_child(tutorial_boss)
	if tutorial_boss.config.encounter_role == &"trail_beast":
		tutorial_boss.get_node("Visuals").use_tutorial_art(3)
		tutorial_boss.get_node("Label").hide()
	player.respawned.connect(tutorial_boss.reset)
	boss_cue = AudioStreamPlayer.new()
	boss_cue.bus = "SFX"
	boss_cue.volume_db = -12
	var data := PackedByteArray()
	data.resize(4410)
	for sample in range(2205):
		data.encode_s16(sample * 2, int(3000 * sin(PI * sample / 2205.0) * sin(TAU * 660 * sample / 22050.0)))
	var wave := AudioStreamWAV.new()
	wave.format = AudioStreamWAV.FORMAT_16_BITS
	wave.mix_rate = 22050
	wave.data = data
	boss_cue.stream = wave
	add_child(boss_cue)
	tutorial_boss.telegraph_started.connect(func(_name: String) -> void:
		if DisplayServer.get_name() != "headless":
			boss_cue.play())
	progress = TutorialProgress.new()
	progress.flow = tutorial_flow
	add_child(progress)
	progress.lesson_changed.connect(_lesson_changed)
	progress.tutorial_completed.connect(_completed)
	player.movement_event.connect(_movement_proof)
	player.combat.hit_confirmed.connect(_combat_proof)
	player.health.parried.connect(_parry_proof)
	player.respawned.connect(_retry_lesson)
	for lesson in tutorial_flow.lessons:
		var gate: StaticBody2D = preload("res://scripts/levels/lesson_gate.gd").new()
		gate.position.x = lesson.gate_x
		gate.floor_y = lesson.floor_y
		add_child(gate)
		gates.append(gate)
		if lesson.gate_x < 0:
			gate.set_open(true)
	_build_course_hud()
	progress.capture_checkpoint(&"entry")
	lesson_checkpoints[&"entry"] = true
	player.spawn_position = tutorial_flow.lessons[0].checkpoint_position
	player.position = player.spawn_position
	$CameraRig._snap_to_target()
	_apply_lesson()
	var session: Node = get_node("/root/RunSession")
	if not session.tutorial_state.is_empty():
		_restore_recovery_state(session.tutorial_state)
	if str(session.pending_destination).begins_with("lesson/"):
		var destination: StringName = session.pending_destination
		session.pending_destination = &""
		visit_unlocked_section(destination)
	store_recovery_state()
	var guidance: PanelContainer = preload("res://scripts/ui/tutorial_guidance.gd").new()
	guidance.name = "Guidance"
	$HUD.add_child(guidance)
	course_background.hide()
	for item in [$HUD/Instructions, $HUD/Controls, $HUD/Status, $HUD/CombatCue, lesson_hint]:
		item.hide()

	_build_story_flow(returning)

func _build_story_flow(returning: bool) -> void:
	story = STORY.new()
	story.name = "StorySequence"
	add_child(story)
	story.finished.connect(_resume_after_story)
	stream_button = Button.new()
	stream_button.text = "Tiếp tục · Theo dấu bên suối"
	stream_button.pressed.connect(_open_stream)
	var actions := replay_button.get_parent()
	actions.add_child(stream_button)
	actions.move_child(stream_button, replay_button.get_index())
	UI.primary(stream_button)
	UI.hover_feedback(stream_button)
	if progress.completed:
		stream_button.grab_focus()
	if not returning:
		_show_story("Buôn bên sườn đồi", OPENING, VILLAGE)

func _build_training_terrain() -> void:
	var scenery := $TutorialScenery
	scenery.rings = traversal_layout.swing_points
	scenery.banks.assign(trail_platforms + traversal_layout.platforms)
	$LandscapeTrim.set_banks(scenery.banks, traversal_layout)
	scenery.queue_redraw()
	$ForegroundScenery.banks.assign(scenery.banks)
	$ForegroundScenery.layout = traversal_layout
	$ForegroundScenery.tree_feet = scenery.tree_footprints()
	$ForegroundScenery.queue_redraw()

func _build_backdrop() -> void:
	# The three decorative layers are authored in GuidedTutorial.
	pass

func _terrain_parent() -> Node2D:
	return $GameplayTerrain

func _build_course_hud() -> void:
	course_background = ColorRect.new()
	course_background.color = Color(0.035, 0.075, 0.11, 0.94)
	course_background.mouse_filter = Control.MOUSE_FILTER_IGNORE
	course_background.size = Vector2(1920, 270)
	$HUD.add_child(course_background)
	$HUD.move_child(course_background, 0)
	lesson_hint = Label.new()
	lesson_hint.position = Vector2(32, 222)
	lesson_hint.add_theme_font_size_override("font_size", 20)
	$HUD.add_child(lesson_hint)
	boss_bar = ProgressBar.new()
	boss_bar.position = Vector2(32, 328)
	boss_bar.size = Vector2(1450, 22)
	boss_bar.show_percentage = false
	boss_bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	UI.meter(boss_bar, UI.TERRACOTTA)
	$HUD.add_child(boss_bar)
	completion_panel = PanelContainer.new()
	$HUD.add_child(completion_panel)
	completion_panel.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	completion_panel.grow_horizontal = Control.GROW_DIRECTION_BOTH
	completion_panel.grow_vertical = Control.GROW_DIRECTION_BOTH
	var margin := MarginContainer.new()
	for side in ["left", "right", "top", "bottom"]:
		margin.add_theme_constant_override("margin_" + side, 32)
	completion_panel.add_child(margin)
	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 22)
	margin.add_child(column)
	var heading := Label.new()
	heading.text = "Đã hoàn thành màn hướng dẫn"
	UI.display_title(heading)
	heading.add_theme_font_size_override("font_size", 44)
	column.add_child(heading)
	column.add_child(WOVEN_RULE.new())
	var description := Label.new()
	description.text = "Bạn đã vượt qua các bài di chuyển, thử thách chiến đấu và trận đấu trùm."
	description.custom_minimum_size.x = 660
	description.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	column.add_child(description)
	replay_button = Button.new()
	replay_button.text = "Chơi lại tutorial (N)"
	replay_button.pressed.connect(_restart_course)
	column.add_child(replay_button)
	UI.hover_feedback(replay_button)
	UI.primary(replay_button)
	completion_panel.add_theme_stylebox_override("panel", UI.menu_panel())
	var hub_button := Button.new()
	hub_button.text = "Về sảnh"
	hub_button.pressed.connect(pause_menu.return_to_hub)
	column.add_child(hub_button)
	UI.hover_feedback(hub_button)
	completion_panel.add_child(MENU_CORNERS.new())
	get_node("/root/GameSettings").changed.connect(_style_completion)
	_style_completion()
	completion_panel.hide()

func _style_completion() -> void:
	completion_panel.theme = UI.build(get_node("/root/GameSettings").values.text_scale)

func _movement_proof(kind: StringName) -> void:
	if player.health.current_health > 0:
		progress.record_event(kind)

func _combat_proof(event: DamageEvent) -> void:
	if progress.lesson().id == &"combo" and event.target_id == $TrainingDummy/Health.get_instance_id() and event.tags.has(&"combo_3") and player.combat.combo_hit_count == 3:
		progress.record_event(&"combo_finisher")
		if progress.proofs.has(&"combo_finisher"):
			$TrainingDummy.health.defeat()

func _parry_proof(event: DamageEvent) -> void:
	if event.source_id == partner.combat.get_instance_id():
		progress.record_event(&"partner_parry")

func _set_actor_active(actor: Node2D, active: bool) -> void:
	if not active and actor is SandboxGuard:
		actor.clear_projectile()
	actor.process_mode = Node.PROCESS_MODE_PAUSABLE if active else Node.PROCESS_MODE_DISABLED
	actor.visible = active
	actor.get_node("Hurtbox").set_deferred("collision_layer", 64 if active else 0)
	if not active:
		actor.get_node("Combat").cancel()

func _apply_lesson() -> void:
	var id: StringName = progress.lesson().id
	var parry_lesson: bool = id == &"parry"
	var mixed: bool = id == &"encounter"
	partner.config = ARCHER if mixed else SHIELD
	partner.coordinator = coordinator if mixed else null
	$TrainingDummy.visible = id == &"combo"
	$TrainingDummy/Hurtbox.set_deferred("collision_layer", 64 if id == &"combo" else 0)
	_set_actor_active(partner, parry_lesson or mixed)
	_set_actor_active(brute, mixed)
	var trail_boar := get_node_or_null(^"SandboxGuard3") as SandboxGuard
	if trail_boar != null:
		_set_actor_active(trail_boar, id == &"traversal")
	partner.health.invulnerability_left = INF if parry_lesson else 0.0
	_set_actor_active(tutorial_boss, id == &"boss")
	if id == &"boss" and boss_fight_started:
		tutorial_boss.start()
	traversal_active = id == &"traversal"
	player.traversal.assisted_swing = traversal_active
	for index in range(gates.size()):
		gates[index].set_open(index != progress.lesson_index or tutorial_flow.lessons[index].gate_x < 0)

func _lesson_changed(_index: int) -> void:
	call_deferred("store_recovery_state")
	if progress.lesson().id == &"boss":
		boss_fight_started = false
	_apply_lesson()
	if progress.lesson().id == &"boss" and player.position.x >= 5880 and player.is_on_floor():
		var checkpoint: TutorialLesson = progress.lesson()
		_activate_checkpoint(checkpoint.checkpoint_id, checkpoint.checkpoint_position)

func _retry_lesson() -> void:
	if progress == null or progress.completed:
		return
	progress.retry_current()
	if progress.lesson().id == &"boss":
		boss_fight_started = progress.proofs.has(&"boss_started")
	$TrainingDummy.reset()
	coordinator.reset()
	boss_cue.stop()
	_apply_lesson()
	$CameraRig._snap_to_target()

func start_boss() -> void:
	if progress.lesson().id != &"boss" or boss_fight_started or progress.completed or get_tree().paused or player.health.current_health <= 0:
		return
	boss_fight_started = true
	player.clear_input_buffer()
	progress.record_event(&"boss_started")
	progress.capture_checkpoint(progress.checkpoint_id)
	tutorial_boss.start()

func _completed() -> void:
	call_deferred("store_recovery_state")
	for gate in gates:
		gate.set_open(true)
	player.clear_input_buffer()
	player.process_mode = Node.PROCESS_MODE_DISABLED
	boss_cue.stop()
	completion_panel.show()
	$HUD/Controls.text = "N: chơi lại | P: cài đặt"
	if story != null:
		completion_panel.hide()
		_show_story("Đường tới buôn Mtao Grư", ENDING, null, "Xem kết quả")
	else:
		replay_button.grab_focus()

func _activate_checkpoint(id: StringName, at: Vector2) -> void:
	if progress.checkpoint_id == id:
		return
	player.spawn_position = at
	progress.capture_checkpoint(id)
	call_deferred("store_recovery_state")
	if not lesson_checkpoints.has(id):
		lesson_checkpoints[id] = true
		player.health.reset()

func _defeat_shown(actor: CharacterBody2D) -> bool:
	return actor.health.current_health <= 0.0 and actor.get_node("Visuals").defeat_pose_settled()

func _physics_process(delta: float) -> void:
	if progress == null or get_tree().paused or progress.completed or player.health.current_health <= 0:
		return
	super._physics_process(delta)
	var lesson: TutorialLesson = progress.lesson()
	if lesson.id == &"combo" and $TrainingDummy.health.current_health <= 0.0:
		if not progress.proofs.has(&"combo_finisher"):
			$TrainingDummy.reset()
		elif not $TrainingDummy.defeat_pose_settled():
			return
	if lesson.id == &"parry" and partner.get_node("Visuals").showing_parry_recoil():
		return
	if player.is_on_floor() and absf(player.position.x - lesson.checkpoint_position.x) < 80 and absf(player.position.y - lesson.checkpoint_position.y) < 4:
		_activate_checkpoint(lesson.checkpoint_id, lesson.checkpoint_position)
	if lesson.id == &"traversal":
		for id in tutorial_flow.extra_checkpoint_titles:
			var at: Vector2 = traversal_layout.checkpoints[id]
			if id == &"canopy_rest" and not progress.proofs.has(&"swing_grip"):
				continue
			if player.is_on_floor() and absf(player.position.x - at.x) < 120 and absf(player.position.y - at.y) < 4:
				_activate_checkpoint(id, at)
		# Rest before boss is reached on foot, before the boss activates.
		var boss_checkpoint: TutorialLesson = tutorial_flow.lessons[-1]
		if progress.proofs.has(&"swing_mantle_completed") and player.is_on_floor() and absf(player.position.x - boss_checkpoint.checkpoint_position.x) < 80 and absf(player.position.y - boss_checkpoint.checkpoint_position.y) < 4:
			_activate_checkpoint(boss_checkpoint.checkpoint_id, boss_checkpoint.checkpoint_position)
	progress.evaluate({
		"alive": true, "player_x": player.position.x, "grounded": player.is_on_floor(),
		"enemies_defeated": _defeat_shown(partner) and _defeat_shown(brute),
		"traversal_complete": traversal_completed, "boss_defeated": _defeat_shown(tutorial_boss),
	})
	if lesson.id == &"encounter" and progress.lesson().id == &"traversal":
		_show_story("Dấu bên bờ suối", TO_THE_GROVE)

func checkpoint_title() -> String:
	for lesson in tutorial_flow.lessons:
		if lesson.checkpoint_id == progress.checkpoint_id:
			return lesson.checkpoint_title
	return str(tutorial_flow.extra_checkpoint_titles.get(progress.checkpoint_id, "Rest point"))

func _process(delta: float) -> void:
	super._process(delta)
	if progress == null:
		return
	course_background.size.x = get_viewport().get_visible_rect().size.x
	var lesson: TutorialLesson = progress.lesson()
	$HUD/Status.text = "%s %d / %d | %s" % ["REPLAY" if progress.completed_ids.has(lesson.id) else "LESSON", progress.lesson_index + 1, tutorial_flow.lessons.size(), lesson.title]
	$HUD/CombatCue.text = "ALL LESSONS COMPLETE | N: replayoratory" if progress.completed else lesson.hint
	lesson_hint.text = "Checkpoint: %s | Unlocked: %d / %d | Completed once: %d" % [checkpoint_title(), progress.furthest_lesson_index + 1, tutorial_flow.lessons.size(), progress.completed_ids.size()]
	var boss_health_at: Vector2 = tutorial_boss.get_node("Visuals").health_bar_screen_position()
	var boss_health_in_view := get_viewport().get_visible_rect().grow(-32.0).has_point(boss_health_at)
	boss_bar.visible = lesson.id == &"boss" and boss_fight_started and not progress.completed and not boss_health_in_view
	if boss_bar.visible:
		boss_bar.max_value = tutorial_boss.health.max_health
		boss_bar.value = tutorial_boss.health.current_health
		lesson_hint.text += " | Boss phase %d, HP %d" % [tutorial_boss.phase_number, tutorial_boss.health.current_health]
	if lesson.id == &"boss" and not boss_fight_started:
		$HUD/CombatCue.text = "REST CHECKPOINT | E: begin tutorial boss when ready | R: return to entry"
	if progress.completed:
		$HUD/Status.text = "COURSE COMPLETE | %d / %d lessons" % [progress.completed_ids.size(), tutorial_flow.lessons.size()]
		lesson_hint.text = "All objectives complete. Replay the course or return to the hub."
	if player.health.current_health <= 0:
		$HUD/CombatCue.text = "DEFEATED | R: retry checkpoint; completed lessons are kept"
	$HUD/CombatCue.text = get_node("/root/InputBindings").hint($HUD/CombatCue.text)
	$HUD/Controls.text = get_node("/root/InputBindings").hint("A/D: move | Space: jump | C: swing grip | J: combo | K: parry/guard | P: settings | R: checkpoint | N: restart")

func set_paused(value: bool) -> void:
	super.set_paused(value)
	if value and tutorial_boss != null:
		tutorial_boss.interrupt_for_pause()
		boss_cue.stop()

func _restart_course() -> void:
	get_node("/root/RunSession").new_tutorial()
	get_tree().paused = false
	get_tree().reload_current_scene()

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.echo:
		return
	if event.is_action_pressed("pause") and not progress.completed:
		pause_menu.open_menu()
	elif not get_tree().paused:
		if event.is_action_pressed("tutorial"):
			_restart_course()
		elif event.is_action_pressed("interact"):
			start_boss()
		elif event.is_action_pressed("restart") and not progress.completed:
			player.respawn()

func recovery_scene_id() -> StringName:
	return &"tutorial"

func _allowed_checkpoint_positions() -> Dictionary:
	var positions: Dictionary = {}
	for index in range(progress.furthest_lesson_index + 1):
		var lesson: TutorialLesson = tutorial_flow.lessons[index]
		positions[lesson.checkpoint_id] = lesson.checkpoint_position
	if progress.furthest_lesson_index >= 5:
		positions.merge(traversal_layout.checkpoints)
	return positions

func _remember_section() -> void:
	if progress == null:
		return
	section_saves[progress.lesson().id] = {"checkpoint": progress.checkpoint_id, "proofs": progress.checkpoint_proofs.duplicate()}

func store_recovery_state() -> void:
	if progress == null or not is_inside_tree():
		return
	_remember_section()
	get_node("/root/RunSession").tutorial_state = {"flow_id": tutorial_flow.id, "lesson": progress.lesson_index, "furthest": progress.furthest_lesson_index, "completed_ids": progress.completed_ids.duplicate(), "sections": section_saves.duplicate(true)}
	get_node("/root/RunSession").persist()

func _restore_recovery_state(snapshot: Dictionary) -> void:
	if snapshot.get("flow_id", &"") != tutorial_flow.id:
		return
	progress.furthest_lesson_index = clampi(int(snapshot.get("furthest", 0)), 0, tutorial_flow.lessons.size() - 1)
	progress.completed_ids.clear()
	for index in range(progress.furthest_lesson_index + 1):
		var id: StringName = tutorial_flow.lessons[index].id
		if snapshot.get("completed_ids", []).has(id):
			progress.completed_ids.append(id)
	section_saves = snapshot.get("sections", {}).duplicate(true)
	var index: int = clampi(int(snapshot.get("lesson", 0)), 0, progress.furthest_lesson_index)
	visit_unlocked_section(StringName("lesson/" + str(tutorial_flow.lessons[index].id)), false)
	if progress.completed_ids.size() == tutorial_flow.lessons.size():
		progress.completed = true
		_completed()

func visit_unlocked_section(destination: StringName, remember: bool = true) -> bool:
	var index: int = -1
	for candidate in range(tutorial_flow.lessons.size()):
		if destination == StringName("lesson/" + str(tutorial_flow.lessons[candidate].id)):
			index = candidate
			break
	if not progress.can_visit(index):
		return false
	if remember:
		_remember_section()
	var lesson: TutorialLesson = tutorial_flow.lessons[index]
	var saved: Dictionary = section_saves.get(lesson.id, {})
	var checkpoint: StringName = saved.get("checkpoint", lesson.checkpoint_id)
	var positions: Dictionary = _allowed_checkpoint_positions()
	if not positions.has(checkpoint):
		checkpoint = lesson.checkpoint_id
		saved = {}
	elif lesson.id == &"traversal" and checkpoint in [&"canopy_rest", &"boss_rest"] and saved.get("proofs", {}).get(&"swing_grip", false) != true:
		checkpoint = &"grove_rest"
	elif lesson.id == &"traversal" and checkpoint == &"boss_rest" and saved.get("proofs", {}).get(&"swing_mantle_completed", false) != true:
		checkpoint = &"canopy_rest"
	player.spawn_position = positions[checkpoint]
	player.process_mode = Node.PROCESS_MODE_PAUSABLE
	completion_panel.hide()
	$HUD/Controls.text = "A/D: move | Space: jump | C: swing grip | J: combo | K: parry/guard | P: settings | R: checkpoint | N: restart"
	traversal_completed = false
	progress.visit(index)
	progress.proofs.clear()
	for event in lesson.required_events:
		if event != &"boss_started" and saved.get("proofs", {}).get(event, false) == true:
			progress.proofs[event] = true
	progress.capture_checkpoint(checkpoint)
	boss_fight_started = false
	player.respawn()
	store_recovery_state()
	return true

func retry_from_failure() -> void:
	player.respawn()
	store_recovery_state()

func recovery_options() -> Array[Dictionary]:
	store_recovery_state()
	var choices: Array[Dictionary] = get_node("/root/RunSession").options()
	return choices.filter(func(entry: Dictionary) -> bool: return str(entry.id).begins_with("lesson/"))

func recover_to(destination: StringName) -> bool:
	store_recovery_state()
	return visit_unlocked_section(destination)

func _show_story(caption: String, dialogue: Array, art: Texture2D = null, final_action: String = "Vào màn chơi") -> void:
	set_paused(true)
	story.play(caption, dialogue, art, final_action)

func _resume_after_story() -> void:
	set_paused(false)
	if progress.completed:
		completion_panel.show()
		stream_button.grab_focus()

func _open_stream() -> void:
	store_recovery_state()
	if not get_node("/root/RunSession").open_stream():
		stream_button.text = "Thử mở lại đường xuống suối"
