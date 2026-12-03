extends "res://scripts/levels/boss_sandbox.gd"

const UI := preload("res://scripts/ui/dam_san_theme.gd")
const GUARD := preload("res://scenes/enemies/sandbox_guard.tscn")
const BRUTE := preload("res://scenes/enemies/sandbox_brute.tscn")
const ARENA_SPAWN := Vector2(1040, 900)
const ENEMIES := [
	preload("res://data/enemies/sandbox_guard.tres"),
	preload("res://data/enemies/sandbox_brute.tres"),
	preload("res://data/enemies/trail_shield.tres"),
	preload("res://data/enemies/trail_archer.tres"),
	preload("res://data/enemies/trail_beast.tres"),
	preload("res://data/enemies/forest_creature.tres"),
]
const BOSSES := [
	preload("res://data/bosses/sandbox_boss.tres"),
	preload("res://data/bosses/trail_beast.tres"),
	preload("res://data/bosses/mtao_gru.tres"),
	preload("res://data/bosses/mtao_mxay.tres"),
	preload("res://data/bosses/bong_re.tres"),
]
const ENEMY_NAMES := ["Lính cận chiến", "Lính hạng nặng", "Lính khiên", "Lính cung", "Lợn rừng", "Quái rễ"]

var active_enemy: SandboxGuard
var selected_index := 0
var selector: OptionButton
var readout: Label
var panel: PanelContainer
var meters: ProgressBar
var pose_preview: VBoxContainer

func _ready() -> void:
	if not OS.has_feature("editor"):
		get_tree().call_deferred("change_scene_to_file", "res://scenes/ui/main_hub.tscn")
		return
	for item in $HUD.get_children():
		item.hide()
	$FailureMenu.allow_choose_area = false
	pause_menu = preload("res://scripts/ui/pause_menu.gd").new()
	pause_menu.name = "PauseMenu"
	add_child(pause_menu)
	# The room owns its actors and deliberately never unlocks a campaign destination.
	player.respawned.connect(_reset_opponent)
	_build_panel()
	_select_opponent(0)

func _build_panel() -> void:
	var overlay := CanvasLayer.new()
	overlay.layer = 14
	add_child(overlay)
	panel = PanelContainer.new()
	panel.custom_minimum_size.x = 440
	panel.add_theme_stylebox_override("panel", UI.menu_panel())
	overlay.add_child(panel)
	var margin := MarginContainer.new()
	for side in ["left", "right", "top", "bottom"]:
		margin.add_theme_constant_override("margin_" + side, 18)
	panel.add_child(margin)
	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 10)
	margin.add_child(column)
	var title := Label.new()
	title.text = "Phòng thử đối thủ"
	UI.display_title(title)
	column.add_child(title)
	selector = OptionButton.new()
	for label in ENEMY_NAMES:
		selector.add_item(label)
	for config in BOSSES:
		selector.add_item("Boss · %s" % config.display_name)
	selector.item_selected.connect(_select_opponent)
	column.add_child(selector)
	UI.hover_feedback(selector)
	readout = Label.new()
	readout.custom_minimum_size.y = 68
	column.add_child(readout)
	meters = ProgressBar.new()
	meters.show_percentage = false
	meters.custom_minimum_size.y = 12
	column.add_child(meters)
	UI.meter(meters, UI.TERRACOTTA)
	var actions := HBoxContainer.new()
	actions.add_theme_constant_override("separation", 8)
	column.add_child(actions)
	var retry_button := _add_button(actions, "Thử lại (R)", retry)
	get_node("/root/InputBindings").track_label(retry_button)
	_add_button(actions, "Về sảnh", pause_menu.return_to_hub)
	var preview_toggle := CheckButton.new()
	preview_toggle.text = "Demo idle / di chuyển Tutorial"
	column.add_child(preview_toggle)
	pose_preview = preload("res://scripts/dev/opponent_pose_preview.gd").new()
	pose_preview.name = "TutorialPosePreview"
	column.add_child(pose_preview)
	pose_preview.set_preview_open(false)
	preview_toggle.toggled.connect(pose_preview.set_preview_open)
	get_node("/root/GameSettings").changed.connect(_apply_theme)
	_apply_theme()

func _add_button(row: HBoxContainer, caption: String, action: Callable) -> Button:
	var button := Button.new()
	button.text = caption
	button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	button.pressed.connect(action)
	row.add_child(button)
	UI.hover_feedback(button)
	return button

func _apply_theme() -> void:
	panel.theme = UI.build(get_node("/root/GameSettings").values.text_scale)

func _select_opponent(index: int) -> void:
	if index < 0 or index >= ENEMIES.size() + BOSSES.size():
		return
	selected_index = index
	selector.select(index)
	selector.release_focus()
	if is_instance_valid(active_enemy):
		active_enemy.clear_projectile()
		active_enemy.process_mode = Node.PROCESS_MODE_DISABLED
		remove_child(active_enemy)
		active_enemy.queue_free()
		active_enemy = null
	var fight_boss := index >= ENEMIES.size()
	boss.visible = fight_boss
	boss.process_mode = Node.PROCESS_MODE_PAUSABLE if fight_boss else Node.PROCESS_MODE_DISABLED
	boss.get_node("Hurtbox").set_deferred("collision_layer", 64 if fight_boss else 0)
	if fight_boss:
		boss.config = BOSSES[index - ENEMIES.size()].duplicate()
		boss.get_node("Visuals").use_tutorial_art(3 if boss.config.encounter_role == &"trail_beast" else -1)
	else:
		active_enemy = (BRUTE if index in [1, 4] else GUARD).instantiate()
		active_enemy.config = ENEMIES[index]
		active_enemy.target = player
		active_enemy.position = ARENA_SPAWN
		add_child(active_enemy)
		if active_enemy.config == ENEMIES[4]:
			active_enemy.get_node("Visuals").use_tutorial_art(2)
	retry()

func _reset_opponent() -> void:
	if is_instance_valid(active_enemy):
		active_enemy.reset()
	else:
		boss.reset()
		boss.start()

func _process(_delta: float) -> void:
	if panel == null:
		return
	var using_boss := not is_instance_valid(active_enemy)
	var health: HealthComponent = boss.health if using_boss else active_enemy.health
	var state: String = SandboxBoss.State.keys()[boss.state] if using_boss else SandboxGuard.State.keys()[active_enemy.state]
	var detail := "Pha %d · %s" % [boss.phase_number, boss.pattern.label] if using_boss else str(active_enemy.config.role)
	readout.text = "%s · %s\nHP %d / %d" % [state, detail, health.current_health, health.max_health]
	meters.max_value = health.max_health
	meters.value = health.current_health
	panel.reset_size()
	panel.position = Vector2(get_viewport_rect().size.x - panel.size.x - 24, 24)

func _unhandled_input(event: InputEvent) -> void:
	if panel == null or event.is_echo():
		return
	if event.is_action_pressed("pause"):
		pause_menu.open_menu()
	elif not get_tree().paused and event.is_action_pressed("restart"):
		retry()

func recovery_options() -> Array[Dictionary]:
	return []

func recover_to(_destination: StringName) -> bool:
	return false
