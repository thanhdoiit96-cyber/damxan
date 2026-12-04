extends "res://scripts/levels/movement_sandbox.gd"

const UI := preload("res://scripts/ui/dam_san_theme.gd")
const STORY := preload("res://scripts/ui/story_sequence.gd")
const GUARD := preload("res://scenes/enemies/sandbox_guard.tscn")
const SHIELD := preload("res://data/enemies/trail_shield.tres")
const ARCHER := preload("res://data/enemies/trail_archer.tres")
const CHECKPOINT_NAMES := {&"entry": "Cổng đá", &"watch": "Bờ trên", &"ledge": "Gốc cây bên vách", &"outlook": "Sống đá"}

var checkpoint: StringName = &"entry"
var guards: Array[SandboxGuard] = []
var watch_gate: StaticBody2D
var watch_clear := false
var mantle_done := false
var complete := false
var clue_seen := false
var story: STORY
var objective_panel: PanelContainer
var objective: Label
var session: Node
var clue_trigger_x: float

func _ready() -> void:
	_read_editable_traversal()
	clue_trigger_x = $EditTerrain.point(^"Gates/ClueTrigger", self).x
	var finish := $EditTerrain/Gates/Finish
	traversal_layout.finish_region = Rect2(to_local(finish.global_position), finish.area_size)
	session = get_node("/root/RunSession")
	var continuing: bool = not session.stream_state.is_empty()
	checkpoint = session.stream_state.get("checkpoint", &"entry")
	complete = checkpoint == &"outlook"
	watch_clear = checkpoint in [&"ledge", &"outlook"]
	mantle_done = complete
	clue_seen = checkpoint != &"entry"
	start_position = traversal_layout.entry_position
	$CameraRig.limit_right = traversal_layout.right_limit
	$CameraRig.limit_left = traversal_layout.left_limit
	$CameraRig.limit_bottom = traversal_layout.bottom_limit
	$CameraRig.fall_stop_y = traversal_layout.fall_stop_y
	player.traversal.assisted_swing = true
	_add_boundary(traversal_layout.left_limit - 40)
	_add_boundary(traversal_layout.right_limit)
	_add_traversal_grove()
	$StreamScenery.rings = traversal_layout.swing_points
	$StreamScenery.build_trees(traversal_layout)
	$LandscapeTrim.set_banks(traversal_layout.platforms, traversal_layout)
	$StreamScenery.process_mode = Node.PROCESS_MODE_PAUSABLE
	_build_near_layers()
	watch_gate = preload("res://scripts/levels/lesson_gate.gd").new()
	var gate_point: Vector2 = $EditTerrain.point(^"Gates/WatchGate", self)
	watch_gate.position.x = gate_point.x
	watch_gate.floor_y = gate_point.y
	add_child(watch_gate)
	coordinator = AttackCoordinator.new()
	coordinator.process_mode = Node.PROCESS_MODE_PAUSABLE
	add_child(coordinator)
	_add_guard(SHIELD, $EditTerrain.point(^"Actors/ShieldGuard", self), 0)
	_add_guard(ARCHER, $EditTerrain.point(^"Actors/Archer", self), 1)
	player.respawned.connect(_reset_watch)
	player.movement_event.connect(_on_movement)
	$FailureMenu.allow_choose_area = false
	pause_menu = preload("res://scripts/ui/pause_menu.gd").new()
	pause_menu.name = "PauseMenu"
	add_child(pause_menu)
	_build_objective()
	story = STORY.new()
	add_child(story)
	story.finished.connect(func() -> void: set_paused(false))
	player.spawn_position = traversal_layout.checkpoints.get(checkpoint, start_position)
	player.respawn()
	if not continuing:
		_show_story("Theo dấu bên suối", [
			["Người kể", "Qua cổng đá, lối mòn hạ dần về phía tiếng nước."],
			["Đăm Săn", "Hơ Nhị đã để dấu bên suối. Ta xuống bờ, lần theo từng dấu một."],
		])
	store_recovery_state()

func _add_guard(config: EnemyConfig, at: Vector2, slot: int) -> void:
	var actor: SandboxGuard = GUARD.instantiate()
	actor.config = config.duplicate()
	actor.config.leash_radius = 520.0 if slot == 0 else 265.0
	actor.position = at
	actor.target = player
	actor.coordinator = coordinator
	add_child(actor)
	guards.append(actor)

func _reset_watch() -> void:
	watch_clear = checkpoint in [&"ledge", &"outlook"]
	mantle_done = complete
	coordinator.reset()
	for actor in guards:
		actor.reset()
		actor.visible = not watch_clear
		actor.process_mode = Node.PROCESS_MODE_PAUSABLE if not watch_clear else Node.PROCESS_MODE_DISABLED
		actor.get_node("Hurtbox").set_deferred("collision_layer", 0 if watch_clear else 64)
	watch_gate.set_open(watch_clear)

func _build_near_layers() -> void:
	$GroundFlora.banks.assign(traversal_layout.platforms)
	$GroundFlora.layout = traversal_layout
	$GroundFlora.queue_redraw()

func _terrain_parent() -> Node2D:
	return $Terrain

func _build_objective() -> void:
	for item in $HUD.get_children():
		item.hide()
	objective_panel = PanelContainer.new()
	objective_panel.add_theme_stylebox_override("panel", UI.surface(Color("191923cc"), Color("a08260a0"), 1, 6))
	objective_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	$HUD.add_child(objective_panel)
	var content := VBoxContainer.new()
	objective_panel.add_child(content)
	var title := Label.new()
	title.text = "THEO DẤU BÊN SUỐI"
	title.modulate = Color("d7b58b")
	content.add_child(title)
	objective = Label.new()
	content.add_child(objective)
	get_node("/root/GameSettings").changed.connect(_style_objective)
	_style_objective()

func _style_objective() -> void:
	objective_panel.theme = UI.build(get_node("/root/GameSettings").values.text_scale)

func _physics_process(_delta: float) -> void:
	if complete or watch_gate == null or get_tree().paused or player.health.current_health <= 0.0:
		return
	if player.is_on_floor() and not clue_seen and player.position.x >= clue_trigger_x:
		clue_seen = true
		_show_story("Dấu của Hơ Nhị", [["Đăm Săn", "Mảnh vải này của Hơ Nhị. Dấu chân đi tiếp qua cầu, lên bờ cao."]], "Qua cầu")
		return
	if not watch_clear and guards.all(func(actor: SandboxGuard) -> bool: return actor.health.current_health <= 0.0 and actor.get_node("Visuals").defeat_pose_settled()):
		watch_clear = true
		watch_gate.set_open(true)
	if not player.is_on_floor():
		return
	var watch_x: float = traversal_layout.checkpoints[&"watch"].x
	var ledge_x: float = traversal_layout.checkpoints[&"ledge"].x
	if checkpoint == &"entry" and player.position.x >= watch_x - 10 and player.position.x < watch_x + 400:
		_checkpoint(&"watch")
	if watch_clear and checkpoint != &"ledge" and player.position.x >= ledge_x - 60:
		_checkpoint(&"ledge")
	if watch_clear and mantle_done and traversal_layout.finish_region.has_point(player.position):
		complete = true
		checkpoint = &"outlook"
		player.spawn_position = traversal_layout.checkpoints[&"outlook"]
		store_recovery_state()
		_show_story("Buôn bên kia thung lũng", [
			["Người kể", "Qua vòm lá cuối cùng, những mái nhà dài hiện ra bên kia thung lũng."],
			["Đăm Săn", "Dấu vải dẫn tới đó. Ta sẽ men sườn đồi tìm đường vào buôn."],
		], "Kết thúc màn")

func _checkpoint(id: StringName) -> void:
	checkpoint = id
	player.spawn_position = traversal_layout.checkpoints[id]
	player.health.reset()
	store_recovery_state()

func _on_movement(kind: StringName) -> void:
	if kind == &"swing_mantle_completed":
		mantle_done = true

func _process(_delta: float) -> void:
	if objective == null:
		return
	if complete:
		objective.text = "Đã tìm thấy buôn Mtao Grư"
	elif not clue_seen:
		objective.text = "Lần theo dấu Hơ Nhị"
	elif not watch_clear and player.position.x > 2320:
		objective.text = "Vượt qua hai lính canh"
	elif not watch_clear:
		objective.text = "Qua cầu tre và lên bờ cao"
	elif not mantle_done and player.position.x < 4430:
		objective.text = "Men theo bờ suối tới dây leo"
	elif not mantle_done and player.position.x > 4900:
		objective.text = get_node("/root/InputBindings").hint("Cần bám mép đá · R về điểm lưu")
	elif not mantle_done:
		var instruction := "Space nhảy · C bắt dây"
		if player.traversal.mode == TraversalMotor.Mode.SWING:
			instruction = "D đu về phía vách"
		elif player.traversal.mode == TraversalMotor.Mode.HANG:
			instruction = "Space lên mép đá · S thả tay"
		objective.text = get_node("/root/InputBindings").hint(instruction)
	else:
		objective.text = "Lên sống đá nhìn về phía buôn"
	objective_panel.reset_size()
	objective_panel.position = Vector2(get_viewport_rect().size.x - objective_panel.size.x - 24.0, 24.0)
	if swing_tether != null:
		swing_tether.visible = player.traversal.mode == TraversalMotor.Mode.SWING
		if swing_tether.visible:
			swing_tether.points = PackedVector2Array([to_local(player.traversal.swing_anchor), to_local(player.traversal.swing_hand_position())])

func _show_story(caption: String, lines: Array, action: String = "Đi tiếp") -> void:
	set_paused(true)
	story.play(caption, lines, null, action)

func _unhandled_input(event: InputEvent) -> void:
	if event.is_echo() or get_tree().paused:
		return
	if event.is_action_pressed("pause"):
		pause_menu.open_menu()
	elif event.is_action_pressed("restart"):
		player.respawn()

func store_recovery_state() -> void:
	if session != null:
		session.store_stream_checkpoint(checkpoint)

func checkpoint_title() -> String:
	return CHECKPOINT_NAMES[checkpoint]
