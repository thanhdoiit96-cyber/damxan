extends Node2D

const SWING_EXIT_COLOR := Color("8bd9c8")

var traversal_active: bool = false
var traversal_completed: bool = false
var traversal_checkpoint: StringName = &"grove_entry"
var checkpoint_markers: Dictionary = {}
var swing_tether: Line2D
var pause_menu: CanvasLayer
@export var traversal_layout: TraversalLayout
@export var show_world_checkpoints := true
@export var natural_traversal_art := false
var encounter_active: bool = false
var encounter_cleared: bool = false
var start_position: Vector2
var coordinator: AttackCoordinator
var brute: SandboxGuard
@onready var player: SandboxPlayer = $Player
@onready var pause_label: Label = $HUD/PauseLabel

func _ready() -> void:
	if recovery_scene_id() == &"laboratory":
		_read_editable_traversal("LabLayout")
	pause_menu = preload("res://scripts/ui/pause_menu.gd").new()
	pause_menu.name = "PauseMenu"
	add_child(pause_menu)
	start_position = player.spawn_position
	$CameraRig.limit_right = traversal_layout.right_limit
	$CameraRig.limit_bottom = traversal_layout.bottom_limit
	_build_training_terrain()
	_add_boundary($CameraRig.limit_left - 40)
	_add_boundary(traversal_layout.right_limit)
	var map_layout := get_node("LabLayout" if recovery_scene_id() == &"laboratory" else "EditTerrain")
	var dummy: Node2D = preload("res://scenes/enemies/training_dummy.tscn").instantiate()
	dummy.name = "TrainingDummy"
	dummy.position = map_layout.point(^"Actors/TrainingDummy", self)
	add_child(dummy)
	_add_traversal_grove()
	if recovery_scene_id() == &"laboratory":
		var guard: SandboxGuard = preload("res://scenes/enemies/sandbox_guard.tscn").instantiate()
		guard.name = "SandboxGuard"
		guard.position = map_layout.point(^"Actors/TrailGuard", self)
		guard.target = player
		add_child(guard)
		player.respawned.connect(guard.reset)
		_setup_lab_instructions()
	_build_backdrop()
	get_node("/root/RunSession").unlock_scene(recovery_scene_id())
	if recovery_scene_id() == &"laboratory":
		call_deferred("_apply_pending_lab_recovery")

func _build_training_terrain() -> void:
	for bank in $LabLayout/Lessons.get_children():
		_add_platform(bank.level_rect(self), bank.name != &"LowCeiling")
	_add_moving_platform()

func _read_editable_traversal(path: NodePath = ^"EditTerrain") -> void:
	var authoring := get_node(path)
	traversal_layout = authoring.compose(self, authoring.layout_settings if authoring.layout_settings != null else traversal_layout)

func _build_backdrop() -> void:
	var backdrop: Node2D = preload("res://scripts/levels/forest_backdrop.gd").new()
	add_child(backdrop)

func _terrain_parent() -> Node2D:
	return self

func _add_boundary(x: float) -> void:
	var boundary := _add_platform(Rect2(x, -1000, 40, 2600), false)
	boundary.hide()

func start_encounter() -> void:
	get_node("/root/RunSession").unlock_lab(&"encounter")
	traversal_active = false
	if brute == null:
		coordinator = AttackCoordinator.new()
		coordinator.name = "AttackCoordinator"
		coordinator.process_mode = Node.PROCESS_MODE_PAUSABLE
		add_child(coordinator)
		brute = preload("res://scenes/enemies/sandbox_brute.tscn").instantiate()
		brute.name = "SandboxBrute"
		brute.position = Vector2(3090, 900)
		brute.target = player
		brute.coordinator = coordinator
		add_child(brute)
		player.respawned.connect(brute.reset)
		$SandboxGuard.coordinator = coordinator
	encounter_active = true
	encounter_cleared = false
	brute.process_mode = Node.PROCESS_MODE_PAUSABLE
	brute.visible = true
	brute.get_node("Hurtbox").collision_layer = 64
	player.spawn_position = Vector2(2710, 900)
	player.respawn()
	coordinator.reset()
	$CameraRig._snap_to_target()

func leave_encounter() -> void:
	traversal_active = false
	encounter_active = false
	encounter_cleared = false
	player.spawn_position = start_position
	player.respawn()
	if brute != null:
		brute.process_mode = Node.PROCESS_MODE_DISABLED
		brute.visible = false
		brute.get_node("Hurtbox").collision_layer = 0
		coordinator.reset()
		$SandboxGuard.coordinator = null
	$CameraRig._snap_to_target()

func _add_traversal_grove() -> void:
	var swing_course: bool = not traversal_layout.swing_points.is_empty()
	var authored_banks: Array[Node2D] = []
	if natural_traversal_art:
		authored_banks = $EditTerrain.bank_nodes(&"Banks")
	for index in traversal_layout.platforms.size():
		var body: StaticBody2D
		if natural_traversal_art:
			body = authored_banks[index] as StaticBody2D
			if body == null:
				continue
			if not swing_course:
				body.add_to_group("climbable")
		else:
			body = _add_platform(traversal_layout.platforms[index], not swing_course)
		var point: Variant = traversal_layout.swing_exit_platforms.find_key(index)
		if point != null:
			body.add_to_group("climbable")
			player.traversal.swing_exits[point] = body
			if not natural_traversal_art:
				var lip := Line2D.new()
				lip.points = PackedVector2Array([Vector2(0, 12), Vector2.ZERO, Vector2(34, 0)])
				lip.width = 4.0
				lip.default_color = SWING_EXIT_COLOR
				body.add_child(lip)
	if swing_course:
		player.traversal.swing_points = traversal_layout.swing_points
		swing_tether = Line2D.new()
		swing_tether.width = 5 if natural_traversal_art else 3
		swing_tether.default_color = Color("736644") if natural_traversal_art else Color("b79b6d")
		add_child(swing_tether)
		for index in range(0 if natural_traversal_art else traversal_layout.swing_points.size()):
			var ring := Line2D.new()
			ring.position = traversal_layout.swing_points[index]
			ring.points = PackedVector2Array([Vector2(-12, -8), Vector2(0, -14), Vector2(12, -8), Vector2(12, 4), Vector2(0, 12), Vector2(-12, 4), Vector2(-12, -8)])
			ring.width = 4
			ring.default_color = SWING_EXIT_COLOR if traversal_layout.swing_exit_platforms.has(index) else Color("e1bd7a")
			add_child(ring)
	if recovery_scene_id() == &"laboratory":
		for marker in $LabLayout/Checkpoints.get_children():
			var flag := marker.get_node_or_null("Flag") as Node2D
			if flag != null:
				flag.visible = show_world_checkpoints
				checkpoint_markers[marker.name] = flag

func start_traversal() -> void:
	get_node("/root/RunSession").unlock_lab(&"grove")
	if encounter_active:
		leave_encounter()
	traversal_active = true
	traversal_completed = false
	traversal_checkpoint = &"grove_entry"
	for marker in checkpoint_markers.values():
		marker.modulate = Color.WHITE
	player.spawn_position = traversal_layout.entry_position
	player.respawn()
	$CameraRig._snap_to_target()

func leave_traversal() -> void:
	traversal_active = false
	traversal_completed = false
	player.spawn_position = start_position
	player.respawn()
	$CameraRig._snap_to_target()

func _physics_process(_delta: float) -> void:
	if not traversal_active or get_tree().paused or not player.is_on_floor() or player.health.current_health <= 0:
		return
	for id in traversal_layout.checkpoints:
		var at: Vector2 = traversal_layout.checkpoints[id]
		if absf(player.position.x - at.x) < 120 and absf(player.position.y - at.y) < 4:
			traversal_checkpoint = id
			player.spawn_position = at
			if checkpoint_markers.has(id):
				checkpoint_markers[id].modulate = Color(1.3, 1.2, 0.7)
	if traversal_layout.finish_region.has_point(player.position):
		traversal_completed = true

func set_paused(value: bool) -> void:
	var recovery: Node = get_node_or_null("FailureMenu")
	if not value and recovery != null and recovery.opened:
		return
	player.clear_input_buffer()
	get_tree().paused = value
	pause_label.hide()

func _setup_lab_instructions() -> void:
	var signs := $LabLayout/Instructions
	var swing_course := not traversal_layout.swing_points.is_empty()
	signs.get_node("SwingCourse").visible = swing_course
	signs.get_node("WallCourse").visible = not swing_course
	for label in signs.find_children("*", "Label"):
		get_node("/root/InputBindings").track_label(label)

func _add_moving_platform() -> void:
	var platform := $LabLayout/Mechanisms/MovingPlatform
	var tween: Tween = platform.create_tween().set_loops()
	tween.set_process_mode(Tween.TWEEN_PROCESS_PHYSICS)
	tween.tween_property(platform, "position", $LabLayout/Mechanisms/PlatformEnd.position, 3.0)
	tween.tween_property(platform, "position", platform.position, 3.0)

func _process(_delta: float) -> void:
	if swing_tether != null:
		swing_tether.visible = player.traversal.mode == TraversalMotor.Mode.SWING
		if swing_tether.visible:
			swing_tether.points = PackedVector2Array([to_local(player.traversal.swing_anchor), to_local(player.traversal.swing_hand_position())])
	$HUD/Controls.text = get_node("/root/InputBindings").hint("A/D: move | Space: jump | Shift: dash | C + W/S: climb | J: attack | K: parry/guard | E: interact | R: retry | P: settings")
	var cue: String = ""
	if player.combat.queued:
		cue = "NEXT HIT QUEUED"
	elif player.combat.can_queue_combo():
		cue = "PRESS J NOW TO CHAIN"
	elif player.health.current_health <= 0.0:
		cue = "DEFEATED - R to retry"
	if encounter_active:
		encounter_cleared = $SandboxGuard.health.current_health <= 0.0 and brute.health.current_health <= 0.0
		if encounter_cleared:
			cue = "ENCOUNTER CLEAR - R to replay | E to leave"
	if traversal_active and cue.is_empty():
		if traversal_completed:
			cue = "TRAVERSAL COMPLETE | E: leave | R: checkpoint"
		elif swing_tether != null:
			cue = "C: grab | A/D: swing | Space: leap | Checkpoint: %s" % traversal_checkpoint
		else:
			cue = "AIR JUMPS %d | C: grip | W/S: climb | Checkpoint: %s" % [player.air_jumps_left, traversal_checkpoint]
	$HUD/CombatCue.text = cue
	$HUD/Status.text = "HP %d | %s | Combo hits %d | E: arena/start | F: two enemies | K: parry/guard" % [player.health.current_health, SandboxPlayer.State.keys()[player.state], player.combat.combo_hit_count]
	$HUD/Status.text = get_node("/root/InputBindings").hint($HUD/Status.text)

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.echo:
		return
	if event.is_action_pressed("tutorial") and not get_tree().paused:
		get_node("/root/RunSession").new_tutorial()
		get_tree().change_scene_to_file("res://scenes/levels/tutorial/guided_tutorial.tscn")
		return
	if event.is_action_pressed("traversal_demo") and not get_tree().paused:
		start_traversal()
		get_viewport().set_input_as_handled()
		return
	if event.is_action_pressed("boss_sandbox") and not get_tree().paused:
		get_tree().change_scene_to_file("res://scenes/levels/sandbox/boss_sandbox.tscn")
		return
	if event.is_action_pressed("encounter") and not get_tree().paused:
		start_encounter()
		get_viewport().set_input_as_handled()
	if event.is_action_pressed("interact") and not get_tree().paused:
		if traversal_active:
			leave_traversal()
			get_viewport().set_input_as_handled()
			return
		if encounter_active:
			leave_encounter()
			get_viewport().set_input_as_handled()
			return
		var enter_arena: bool = player.position.x < 2300.0
		player.spawn_position = Vector2(2710, 900) if enter_arena else start_position
		player.respawn()
		if enter_arena:
			get_node("/root/RunSession").unlock_lab(&"practice")
		$CameraRig._snap_to_target()
		get_viewport().set_input_as_handled()
	if event.is_action_pressed("pause"):
		if event is InputEventKey and event.echo:
			return
		pause_menu.open_menu()
		get_viewport().set_input_as_handled()
	elif event.is_action_pressed("restart") and not get_tree().paused:
		retry_from_failure()

func _add_platform(rect: Rect2, climbable: bool = true) -> StaticBody2D:
	var body := StaticBody2D.new()
	body.position = rect.position
	body.collision_layer = 1
	body.collision_mask = 6
	if climbable:
		body.add_to_group("climbable")
	var art := _terrain_visual(rect, climbable)
	body.add_child(_platform_collision(rect))
	body.add_child(art)
	_terrain_parent().add_child(body)
	return body

func _platform_collision(rect: Rect2) -> CollisionShape2D:
	var shape := RectangleShape2D.new()
	shape.size = rect.size
	var collider := CollisionShape2D.new()
	collider.position = rect.size / 2.0
	collider.shape = shape
	return collider

func _terrain_visual(rect: Rect2, climbable: bool) -> Node2D:
	var visual: Node2D = preload("res://scripts/levels/terrain_piece.gd").new()
	visual.size = rect.size
	visual.climbable = climbable
	visual.seed_value = rect.position.x + rect.position.y
	return visual

func recovery_scene_id() -> StringName:
	return &"laboratory"

func store_recovery_state() -> void:
	pass

func recovery_options() -> Array[Dictionary]:
	store_recovery_state()
	return get_node("/root/RunSession").options()

func retry_from_failure() -> void:
	player.respawn()
	$TrainingDummy.reset()
	encounter_cleared = false
	traversal_completed = false
	if coordinator != null:
		coordinator.reset()

func recover_to(destination: StringName) -> bool:
	var session: Node = get_node("/root/RunSession")
	if not session.is_allowed(destination):
		return false
	if str(destination).begins_with("lab/"):
		match destination:
			&"lab/entry": leave_encounter()
			&"lab/grove": start_traversal()
			&"lab/encounter": start_encounter()
			&"lab/practice":
				leave_encounter()
				player.spawn_position = Vector2(2710, 900)
				player.respawn()
		$CameraRig._snap_to_target()
		return true
	return session.open_destination(destination)

func _apply_pending_lab_recovery() -> void:
	var session: Node = get_node("/root/RunSession")
	if str(session.pending_destination).begins_with("lab/"):
		var destination: StringName = session.pending_destination
		session.pending_destination = &""
		recover_to(destination)
