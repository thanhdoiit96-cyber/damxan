extends Control

const UI := preload("res://scripts/ui/dam_san_theme.gd")
const WOVEN_RULE := preload("res://scripts/ui/woven_rule.gd")
const BACKDROP := preload("res://assets/ui/dam-san-longhouse-interior.png")
const MENU_CORNERS := preload("res://scripts/ui/menu_corners.gd")
const TUTORIAL_FLOW := preload("res://data/tutorial/grove_tutorial.tres")
const FIRST_CHAPTER := preload("res://scenes/levels/campaign/first_chapter.tscn")

var menu_column: VBoxContainer
var heading: Label
var progress_label: Label
var progress_meter: ProgressBar
var start_button: Button
var new_game_button: Button
var restart_dialog: ConfirmationDialog
var settings_button: Button
var status: Label
var reveal_shift := 0.0

func _ready() -> void:
	var art := TextureRect.new()
	art.texture = BACKDROP
	art.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	art.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	art.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(art)
	art.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_add_wash(Vector2.RIGHT, [Color("14141dec"), Color("1a1823d8"), Color("251e2920"), Color.TRANSPARENT])
	_add_wash(Vector2.DOWN, [Color("18141e36"), Color.TRANSPARENT, Color.TRANSPARENT, Color("18141e8a")])
	var frame := MENU_CORNERS.new()
	frame.inset = 27.0
	frame.length = 46.0
	frame.tint = Color("e0ad77a8")
	add_child(frame)
	menu_column = VBoxContainer.new()
	menu_column.add_theme_constant_override("separation", 20)
	add_child(menu_column)
	heading = Label.new()
	heading.text = "ĐĂM SĂN"
	UI.display_title(heading)
	heading.add_theme_color_override("font_shadow_color", Color("090910b5"))
	heading.add_theme_constant_override("shadow_offset_x", 2)
	heading.add_theme_constant_override("shadow_offset_y", 5)
	menu_column.add_child(heading)
	menu_column.add_child(WOVEN_RULE.new())
	start_button = _button(menu_column, "Tiếp tục", _open_scene.bind(false))
	start_button.alignment = HORIZONTAL_ALIGNMENT_LEFT
	start_button.custom_minimum_size.y = 78
	UI.primary(start_button)
	var progress_group := VBoxContainer.new()
	progress_group.add_theme_constant_override("separation", 7)
	menu_column.add_child(progress_group)
	progress_label = Label.new()
	progress_label.add_theme_color_override("font_color", UI.MUTED)
	progress_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	progress_group.add_child(progress_label)
	progress_meter = ProgressBar.new()
	progress_meter.show_percentage = false
	progress_meter.custom_minimum_size.y = 7
	progress_meter.mouse_filter = Control.MOUSE_FILTER_IGNORE
	progress_group.add_child(progress_meter)
	UI.meter(progress_meter, UI.COPPER)
	new_game_button = _button(menu_column, "Chơi mới", _request_new_game)
	new_game_button.alignment = HORIZONTAL_ALIGNMENT_LEFT
	restart_dialog = ConfirmationDialog.new()
	restart_dialog.title = "Bắt đầu lại từ đầu?"
	restart_dialog.dialog_text = "Dự án có một ô lưu. Chơi mới sẽ thay thế tiến độ hiện tại."
	restart_dialog.ok_button_text = "Chơi mới"
	restart_dialog.cancel_button_text = "Giữ bản lưu"
	add_child(restart_dialog)
	restart_dialog.confirmed.connect(_open_scene.bind(true))
	restart_dialog.canceled.connect(new_game_button.grab_focus)
	var secondary := HBoxContainer.new()
	secondary.add_theme_constant_override("separation", 12)
	menu_column.add_child(secondary)
	settings_button = _button(secondary, "Cài đặt (P)", $SettingsMenu.open_menu)
	_button(secondary, "Thoát game", func() -> void: get_tree().quit())
	if OS.has_feature("editor"):
		_button(menu_column, "Phòng thử đối thủ", _open_encounter_room)
	status = Label.new()
	status.add_theme_color_override("font_color", UI.COPPER)
	status.hide()
	menu_column.add_child(status)
	$SettingsMenu.closed.connect(settings_button.grab_focus)
	get_node("/root/GameSettings").changed.connect(_layout)
	resized.connect(_layout)
	_refresh_progress()
	_layout()
	UI.reveal(menu_column, -44.0, _shift_menu)
	if start_button.visible:
		start_button.grab_focus()
	else:
		new_game_button.grab_focus()

func _add_wash(direction: Vector2, colors: PackedColorArray) -> void:
	var wash := TextureRect.new()
	var ramp := Gradient.new()
	ramp.offsets = PackedFloat32Array([0.0, 0.29, 0.63, 1.0])
	ramp.colors = colors
	var gradient := GradientTexture2D.new()
	gradient.gradient = ramp
	gradient.fill_to = direction
	gradient.width = 256 if direction.x > 0.0 else 1
	gradient.height = 256 if direction.y > 0.0 else 1
	wash.texture = gradient
	wash.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	wash.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(wash)
	wash.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

func _button(parent: Container, caption: String, action: Callable) -> Button:
	var button := Button.new()
	button.text = caption
	button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	button.custom_minimum_size.y = 53
	button.pressed.connect(action)
	parent.add_child(button)
	UI.hover_feedback(button)
	return button

func _refresh_progress() -> void:
	var session := get_node("/root/RunSession")
	var state: Dictionary = session.tutorial_state
	var started: bool = state.get("flow_id") == TUTORIAL_FLOW.id
	var total: int = TUTORIAL_FLOW.lessons.size()
	var completed := clampi(state.get("completed_ids", []).size(), 0, total)
	start_button.visible = started
	start_button.text = "Tiếp tục"
	progress_label.text = "%d / %d bài hoàn thành" % [completed, total]
	if started and completed < total:
		var lesson: TutorialLesson = TUTORIAL_FLOW.lessons[clampi(int(state.get("lesson", 0)), 0, total - 1)]
		var section: Dictionary = state.get("sections", {}).get(lesson.id, {})
		var checkpoint_id := StringName(section.get("checkpoint", lesson.checkpoint_id))
		var place: String = TUTORIAL_FLOW.extra_checkpoint_titles.get(checkpoint_id, lesson.checkpoint_title)
		progress_label.text = "%s\n%s" % [place, progress_label.text]
	progress_label.visible = started
	progress_meter.max_value = total
	progress_meter.value = completed
	progress_meter.visible = started
	if started and completed == total:
		start_button.text = "Xem kết quả"
		if not session.stream_state.is_empty():
			start_button.text = "Tiếp tục"
			progress_label.text = "Theo dấu bên suối"
			progress_meter.hide()
	if not started:
		UI.primary(new_game_button)
		new_game_button.custom_minimum_size.y = 78

func _layout() -> void:
	var factor: float = get_node("/root/GameSettings").values.text_scale
	menu_column.theme = UI.build(factor)
	restart_dialog.theme = menu_column.theme
	var heading_size := clampf(size.x * 0.062, 58, 124)
	heading.add_theme_font_size_override("font_size", roundi(heading_size))
	start_button.add_theme_font_size_override("font_size", roundi(26 * factor))
	new_game_button.add_theme_font_size_override("font_size", roundi(24 * factor))
	menu_column.size = Vector2(clampf(size.x * 0.32, 360, 590), menu_column.get_combined_minimum_size().y)
	_shift_menu(reveal_shift)

func _shift_menu(shift: float) -> void:
	reveal_shift = shift
	menu_column.position = Vector2(maxf(48, size.x * 0.075) + shift, maxf(48, (size.y - menu_column.size.y) * 0.45))

func _request_new_game() -> void:
	if start_button.visible:
		restart_dialog.popup_centered()
		_focus_keep_save.call_deferred()
	else:
		_open_scene(true)

func _open_encounter_room() -> void:
	if get_tree().change_scene_to_file("res://scenes/levels/dev/encounter_room.tscn") != OK:
		status.text = "Không mở được phòng thử."
		status.show()

func _focus_keep_save() -> void:
	var keep_save := restart_dialog.get_cancel_button()
	if restart_dialog.visible and keep_save.is_inside_tree():
		keep_save.grab_focus()

func _open_scene(reset_progress: bool) -> void:
	var session := get_node("/root/RunSession")
	if not reset_progress and not session.stream_state.is_empty() and session.open_stream():
		return
	if get_tree().change_scene_to_packed(FIRST_CHAPTER) != OK:
		status.text = "Không mở được khu vực. Hãy thử lại."
		status.show()
	elif reset_progress:
		session.new_tutorial()

func set_paused(value: bool) -> void:
	get_tree().paused = value
	menu_column.visible = not value
