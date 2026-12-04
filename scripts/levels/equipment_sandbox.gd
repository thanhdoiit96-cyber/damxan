extends Node2D
@onready var player: SandboxPlayer = $Player
@onready var equipment: EquipmentTransition = $Player/Equipment
var gait_mode: StringName = &"run"
var view_mode: StringName = &"near"

func _ready() -> void:
	player.get_node("Visuals").hide()
	player.movement = player.movement.duplicate()
	player.traversal.config = player.movement
	for bank in $EditTerrain.get_children():
		if bank.has_method("level_rect"):
			_platform(bank.level_rect(self), bank.name != &"Floor")
	player.spawn_position = $EditTerrain/Entry.position
	player.position = player.spawn_position
	for id in EquipmentTransition.LOADOUTS:
		_button(str(id), func() -> void: equipment.select_loadout(id))
	_button("Stow", equipment.request_stow)
	_button("Draw", equipment.request_draw)
	_button("Retry", player.respawn)
	_button("Body pose review", func() -> void: get_tree().change_scene_to_file("res://scenes/levels/sandbox/trail_pose_review.tscn"))
	_button("Tutorial", func() -> void: get_tree().change_scene_to_file("res://scenes/levels/tutorial/guided_tutorial.tscn"))
	for mode in [&"slow_walk", &"walk", &"run"]:
		var button := Button.new()
		button.text = str(mode).replace("_", " ")
		button.custom_minimum_size = Vector2(160, 42)
		button.add_theme_font_size_override("font_size", 22)
		button.pressed.connect(func() -> void:
			set_gait(mode)
			button.release_focus())
		$HUD/Panel/GaitButtons.add_child(button)
	_button("View: near", func() -> void: set_view_mode(&"near"), $HUD/Panel/GaitButtons)
	_button("View: wide", func() -> void: set_view_mode(&"wide"), $HUD/Panel/GaitButtons)
	_button("Body guides", func() -> void:
		$Player/EquipmentPreview.show_guides = not $Player/EquipmentPreview.show_guides, $HUD/Panel/GaitButtons)

func set_view_mode(mode: StringName) -> bool:
	if mode not in [&"near", &"wide"]:
		return false
	view_mode = mode
	$Camera.zoom = Vector2(3, 3) if mode == &"near" else Vector2(1.8, 1.8)
	$Camera._snap_to_target()
	return true

func set_gait(mode: StringName) -> bool:
	if mode not in [&"slow_walk", &"walk", &"run"]:
		return false
	gait_mode = mode
	player.movement.run_speed = 70 if mode == &"slow_walk" else (140 if mode == &"walk" else 260)
	return true

func _button(title: String, action: Callable, row: Node = null) -> void:
	var button := Button.new()
	button.text = title
	button.custom_minimum_size = Vector2(100, 42)
	button.add_theme_font_size_override("font_size", 22)
	button.pressed.connect(func() -> void:
		action.call()
		if is_instance_valid(button) and button.is_inside_tree():
			button.release_focus())
	var target: Node = $HUD/Panel/Buttons if row == null else row
	target.add_child(button)

func _platform(rect: Rect2, climbable: bool) -> void:
	var body := StaticBody2D.new()
	body.position = rect.position
	body.collision_layer = 1
	body.collision_mask = 0
	if climbable:
		body.add_to_group("climbable")
	var collision := CollisionShape2D.new()
	var shape := RectangleShape2D.new()
	shape.size = rect.size
	collision.shape = shape
	collision.position = rect.size / 2
	body.add_child(collision)
	var visual: Node2D = preload("res://scripts/levels/terrain_piece.gd").new()
	visual.size = rect.size
	visual.climbable = climbable
	visual.z_index = -1
	body.add_child(visual)
	add_child(body)

func set_paused(value: bool) -> void:
	if not value and $FailureMenu.opened:
		return
	get_tree().paused = value
	player.clear_input_buffer()

func store_recovery_state() -> void:
	# This lab never overwrites the saved tutorial snapshot.
	pass

func recovery_options() -> Array[Dictionary]:
	return get_node("/root/RunSession").options()

func retry_from_failure() -> void:
	player.respawn()

func recover_to(destination: StringName) -> bool:
	return get_node("/root/RunSession").open_destination(destination)

func _process(_delta: float) -> void:
	$HUD/Panel/Controls.text = get_node("/root/InputBindings").hint("A/D: move | Space: jump | C + W/S: grip/climb | R: retry | P: settings | Esc: pause")
	$HUD/Panel/Status.text = "Gait: %s | Selected: %s | %s %.0f%% | Hands free: %s | Traversal: %s" % [gait_mode, equipment.requested_loadout, EquipmentTransition.State.keys()[equipment.state], equipment.storage_weight() * 100, equipment.hands_free(), TraversalMotor.Mode.keys()[player.traversal.mode]]

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.echo:
		return
	if event.is_action_pressed("restart"):
		player.respawn()
	elif event.is_action_pressed("pause"):
		set_paused(not get_tree().paused)
