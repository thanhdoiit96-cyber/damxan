extends CanvasLayer

const UI := preload("res://scripts/ui/dam_san_theme.gd")
const MENU_CORNERS := preload("res://scripts/ui/menu_corners.gd")
const WOVEN_RULE := preload("res://scripts/ui/woven_rule.gd")

@export var player: SandboxPlayer
@export var allow_choose_area := true
var opened: bool = false
var generation: int = 0
var panel: PanelContainer
var dim: ColorRect
var retry_button: Button
var choose_button: Button
var back_button: Button
var heading: Label
var detail: Label
var list: VBoxContainer
var scroll: ScrollContainer
var section_buttons: Array[Button] = []
var choosing: bool = false

func _ready() -> void:
	layer = 30
	process_mode = Node.PROCESS_MODE_ALWAYS
	dim = ColorRect.new()
	dim.color = Color(0.015, 0.03, 0.05, 0.92)
	add_child(dim)
	panel = PanelContainer.new()
	add_child(panel)
	panel.add_theme_stylebox_override("panel", UI.menu_panel())
	var margin := MarginContainer.new()
	for side in ["left", "right", "top", "bottom"]:
		margin.add_theme_constant_override("margin_" + side, 32)
	panel.add_child(margin)
	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 18)
	margin.add_child(column)
	heading = Label.new()
	heading.text = "Đã gục ngã"
	UI.display_title(heading)
	column.add_child(heading)
	column.add_child(WOVEN_RULE.new())
	detail = Label.new()
	detail.add_theme_font_size_override("font_size", 22)
	column.add_child(detail)
	retry_button = Button.new()
	retry_button.text = "Về điểm lưu gần nhất (R)"
	get_node("/root/InputBindings").track_label(retry_button)
	UI.primary(retry_button)
	retry_button.custom_minimum_size.y = 50
	retry_button.pressed.connect(retry_checkpoint)
	column.add_child(retry_button)
	UI.hover_feedback(retry_button)
	choose_button = Button.new()
	choose_button.text = "Chọn khu vực đã mở"
	choose_button.custom_minimum_size.y = 50
	choose_button.pressed.connect(show_sections)
	column.add_child(choose_button)
	UI.hover_feedback(choose_button)
	scroll = ScrollContainer.new()
	scroll.custom_minimum_size = Vector2(820, 360)
	scroll.follow_focus = true
	column.add_child(scroll)
	list = VBoxContainer.new()
	list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	list.add_theme_constant_override("separation", 8)
	scroll.add_child(list)
	back_button = Button.new()
	back_button.text = "Quay lại (Esc)"
	back_button.pressed.connect(show_options)
	column.add_child(back_button)
	UI.hover_feedback(back_button)
	panel.add_child(MENU_CORNERS.new())
	get_node("/root/GameSettings").changed.connect(_apply_text_size)
	_apply_text_size()
	player.health.died.connect(_on_death)
	player.respawned.connect(_on_respawn)
	panel.hide()
	dim.hide()

func _apply_text_size() -> void:
	var factor: float = get_node("/root/GameSettings").values.text_scale
	panel.theme = UI.build(factor)
	heading.add_theme_font_size_override("font_size", roundi(44 * minf(factor, 1.25)))

func _on_death() -> void:
	generation += 1
	var token: int = generation
	await get_tree().create_timer(0.25, true).timeout
	if token == generation and player.health.current_health <= 0:
		show_failure()

func _on_respawn() -> void:
	generation += 1
	if opened:
		_hide()
		get_parent().set_paused(_settings_open())

func _settings_open() -> bool:
	var settings: Node = get_parent().get_node_or_null("SettingsMenu")
	return settings != null and settings.opened

func show_failure() -> void:
	if opened or player.health.current_health > 0:
		return
	get_parent().store_recovery_state()
	opened = true
	get_parent().set_paused(true)
	detail.text = "Bạn đã rơi khỏi đường đi. Chọn nơi để tiếp tục." if player.last_failure_reason == &"fall" else "Chọn điểm trở lại. Các bài đã hoàn thành vẫn được lưu."
	panel.show()
	dim.show()
	show_options()

func show_options() -> void:
	choosing = false
	heading.text = "Đã gục ngã"
	retry_button.show()
	choose_button.visible = allow_choose_area
	scroll.hide()
	back_button.hide()
	if not _settings_open():
		retry_button.grab_focus()

func show_sections() -> void:
	choosing = true
	heading.text = "Các khu vực"
	retry_button.hide()
	choose_button.hide()
	scroll.show()
	back_button.show()
	for button in section_buttons:
		list.remove_child(button)
		button.queue_free()
	section_buttons.clear()
	for entry in get_parent().recovery_options():
		var button := Button.new()
		button.text = str(entry.title) + ("" if entry.unlocked else " · Chưa mở")
		button.disabled = not entry.unlocked
		button.custom_minimum_size.y = 44
		button.tooltip_text = button.text
		var destination: StringName = entry.id
		button.pressed.connect(func() -> void: choose_destination(destination))
		list.add_child(button)
		UI.hover_feedback(button)
		section_buttons.append(button)
	for button in section_buttons:
		if not button.disabled:
			button.grab_focus()
			break

func restore_focus() -> void:
	if not opened:
		return
	if choosing:
		for button in section_buttons:
			if is_instance_valid(button) and not button.disabled:
				button.grab_focus()
				return
	else:
		retry_button.grab_focus()

func _hide() -> void:
	opened = false
	panel.hide()
	dim.hide()

func retry_checkpoint() -> void:
	if not opened or _settings_open():
		return
	_hide()
	get_parent().retry_from_failure()
	get_parent().set_paused(false)

func choose_destination(destination: StringName) -> void:
	if not opened or _settings_open():
		return
	if not get_node("/root/RunSession").is_allowed(destination):
		return
	var tree: SceneTree = get_tree()
	var level: Node = get_parent()
	_hide()
	if level.recover_to(destination):
		tree.paused = false
	else:
		opened = true
		panel.show()
		dim.show()
		detail.text = "Không mở được khu vực này. Hãy chọn điểm khác."

func _process(_delta: float) -> void:
	var size: Vector2 = get_viewport().get_visible_rect().size
	dim.size = size
	panel.size = Vector2(960, maxf(340, panel.get_combined_minimum_size().y))
	panel.position = (size - panel.size) / 2

func _input(event: InputEvent) -> void:
	if not opened or _settings_open() or (event is InputEventKey and event.echo):
		return
	if event.is_action_pressed("restart"):
		get_viewport().set_input_as_handled()
		retry_checkpoint()
	elif event.is_action_pressed("pause"):
		get_viewport().set_input_as_handled()
		if choosing:
			show_options()
