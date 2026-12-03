extends CanvasLayer

signal closed

const UI := preload("res://scripts/ui/dam_san_theme.gd")
const WOVEN_RULE := preload("res://scripts/ui/woven_rule.gd")
const MENU_CORNERS := preload("res://scripts/ui/menu_corners.gd")
const HUB := "res://scenes/ui/main_hub.tscn"
const SANDBOX_ACTIONS := [&"laboratory", &"traversal_demo", &"encounter", &"boss_sandbox"]

@export var allow_hub_return: bool = true
@onready var settings: Node = get_node("/root/GameSettings")

var panel: PanelContainer
var dim: ColorRect
var was_paused: bool = false
var volume: HSlider
var mute: CheckBox
var flash: CheckBox
var shake: CheckBox
var compact_hud: CheckBox
var text_size: OptionButton
var status: Label
var title: Label
var resume: Button
var opened: bool = false
var updating: bool = false
var key_column: VBoxContainer
var key_status: Label
var key_buttons: Dictionary = {}
var capture_action: StringName = &""
var capture_slot: int = 0
var keys_open: bool = false
var master_volume: HSlider
var volume_sliders: Dictionary = {}
var volume_values: Dictionary = {}
var window_mode: OptionButton
var resolution: OptionButton
var display_note: Label
var tab_buttons: Array[Button] = []
var pages: Array[Control] = []
var reveal_shift := 0.0
var save_status_until := 0

func _ready() -> void:
	layer = 40
	process_mode = Node.PROCESS_MODE_ALWAYS
	dim = ColorRect.new()
	dim.color = Color(0.035, 0.035, 0.055, 0.77)
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(dim)
	panel = PanelContainer.new()
	add_child(panel)
	panel.add_theme_stylebox_override("panel", UI.menu_panel())
	var margin := MarginContainer.new()
	for side in ["left", "right", "top", "bottom"]:
		margin.add_theme_constant_override("margin_" + side, 32)
	panel.add_child(margin)
	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 16)
	margin.add_child(column)
	title = Label.new()
	title.text = "Cài đặt"
	UI.display_title(title)
	column.add_child(title)
	column.add_child(WOVEN_RULE.new())
	var tabs := HBoxContainer.new()
	tabs.add_theme_constant_override("separation", 8)
	column.add_child(tabs)
	var group := ButtonGroup.new()
	for caption in ["Âm thanh", "Cài đặt phím", "Trợ năng", "Hình ảnh"]:
		var tab := Button.new()
		tab.text = caption
		tab.toggle_mode = true
		tab.button_group = group
		tab.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		tab.custom_minimum_size.y = 48
		tab.pressed.connect(_select_page.bind(tab_buttons.size()))
		tabs.add_child(tab)
		UI.hover_feedback(tab)
		tab_buttons.append(tab)

	var audio := _section(column)
	pages.append(audio.get_parent())
	master_volume = _add_volume(audio, "Âm lượng tổng", "master_volume")
	var music := _add_volume(audio, "Nhạc nền", "music_volume")
	music.tooltip_text = "Điều chỉnh kênh nhạc nền. Bản hiện tại chưa có bản nhạc nền."
	volume = _add_volume(audio, "Hiệu ứng", "sfx_volume")
	mute = _checkbox(audio, "Tắt toàn bộ âm thanh")
	mute.toggled.connect(func(v: bool) -> void: _change("muted", v))

	var controls_page := _section(column)
	pages.append(controls_page.get_parent())
	_build_keys(controls_page)

	var access := _section(column)
	pages.append(access.get_parent())
	flash = _checkbox(access, "Giảm chớp sáng")
	shake = _checkbox(access, "Tắt rung máy quay")
	text_size = OptionButton.new()
	for label in ["Cỡ chữ 100%", "Cỡ chữ 125%", "Cỡ chữ 150%"]:
		text_size.add_item(label)
	access.add_child(text_size)
	UI.hover_feedback(text_size)
	compact_hud = _checkbox(access, "HUD gọn")
	compact_hud.tooltip_text = "Ẩn hàng Lướt và Gạt khi cả hai kỹ năng đã sẵn sàng."

	var display := _section(column)
	pages.append(display.get_parent())
	window_mode = _add_display_option(display, "Chế độ màn hình")
	window_mode.add_item("Cửa sổ")
	window_mode.add_item("Toàn màn hình")
	window_mode.item_selected.connect(func(index: int) -> void: _change("window_mode", settings.WINDOW_MODES[index]))
	resolution = _add_display_option(display, "Độ phân giải cửa sổ")
	resolution.item_selected.connect(func(index: int) -> void: _change("resolution", resolution.get_item_metadata(index)))
	display_note = Label.new()
	display_note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	display_note.add_theme_color_override("font_color", UI.MUTED)
	display.add_child(display_note)

	status = Label.new()
	status.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	status.hide()
	resume = Button.new()
	resume.text = "Quay lại (Esc)"
	UI.primary(resume)
	var footer := HBoxContainer.new()
	footer.alignment = BoxContainer.ALIGNMENT_END
	footer.add_theme_constant_override("separation", 18)
	column.add_child(footer)
	status.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	status.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	footer.add_child(status)
	if allow_hub_return:
		var hub := Button.new()
		hub.text = "Về sảnh"
		hub.pressed.connect(_open_hub)
		footer.add_child(hub)
		UI.hover_feedback(hub)
	footer.add_child(resume)
	UI.hover_feedback(resume)
	master_volume.focus_next = master_volume.get_path_to(volume_sliders["music_volume"])
	volume_sliders["music_volume"].focus_next = volume_sliders["music_volume"].get_path_to(volume)
	volume.focus_next = volume.get_path_to(mute)
	_select_page(0)
	flash.toggled.connect(func(v: bool) -> void: _change("reduced_flash", v))
	shake.toggled.connect(func(v: bool) -> void: _change("reduced_shake", v))
	compact_hud.toggled.connect(func(v: bool) -> void: _change("compact_hud", v))
	text_size.item_selected.connect(func(index: int) -> void: _change("text_scale", 1.0 + index * 0.25))
	panel.add_child(MENU_CORNERS.new())
	resume.pressed.connect(close_menu)
	settings.changed.connect(_sync)
	_sync()
	panel.hide()
	dim.hide()

func _section(parent: Control) -> VBoxContainer:
	var box := PanelContainer.new()
	box.add_theme_stylebox_override("panel", UI.surface(Color("181923"), Color("55464c"), 1, 18))
	parent.add_child(box)
	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 10)
	box.add_child(column)
	return column

func _add_volume(parent: VBoxContainer, caption: String, key: String) -> HSlider:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 16)
	parent.add_child(row)
	var label := Label.new()
	label.text = caption
	label.custom_minimum_size.x = 235
	row.add_child(label)
	var slider := HSlider.new()
	slider.max_value = 100
	slider.step = 5
	slider.custom_minimum_size.y = 40
	slider.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	slider.tooltip_text = caption
	slider.value_changed.connect(func(value: float) -> void: _change(key, value / 100.0))
	row.add_child(slider)
	var amount := Label.new()
	amount.custom_minimum_size.x = 84
	amount.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	row.add_child(amount)
	volume_sliders[key] = slider
	volume_values[key] = amount
	return slider

func _add_display_option(parent: VBoxContainer, caption: String) -> OptionButton:
	var label := Label.new()
	label.text = caption
	parent.add_child(label)
	var option := OptionButton.new()
	parent.add_child(option)
	UI.hover_feedback(option)
	return option

func _select_page(index: int) -> void:
	capture_action = &""
	keys_open = index == 1
	for i in pages.size():
		pages[i].visible = i == index
	tab_buttons[index].set_pressed_no_signal(true)
	if index == 3:
		_sync_display()

func _sync_display() -> void:
	var available: bool = settings.display_is_available()
	var fullscreen: bool = settings.values.window_mode == &"fullscreen"
	window_mode.select(1 if fullscreen else 0)
	window_mode.disabled = not available
	resolution.clear()
	var sizes: Array[Vector2i] = settings.supported_resolutions()
	for size in sizes:
		var item := resolution.item_count
		resolution.add_item("%d × %d" % [size.x, size.y])
		resolution.set_item_metadata(item, size)
	resolution.select(sizes.find(settings.values.resolution) if settings.values.resolution in sizes else sizes.size() - 1)
	resolution.disabled = not available or fullscreen or sizes.is_empty()
	if not available:
		display_note.text = "Mở game trong cửa sổ riêng để đổi kích thước."
	elif fullscreen:
		display_note.text = "Toàn màn hình dùng độ phân giải hiện tại của màn hình."
	else:
		display_note.text = "Độ phân giải thay đổi kích thước cửa sổ theo tỉ lệ 16:9."

func _open_hub() -> void:
	var level := get_parent()
	if level.has_method("store_recovery_state"):
		level.store_recovery_state()
	var tree := get_tree()
	if tree.change_scene_to_file(HUB) == OK:
		tree.paused = false
	else:
		status.text = "Không mở được sảnh."
		status.add_theme_color_override("font_color", UI.COPPER)
		save_status_until = Time.get_ticks_msec() + 4000

func _build_keys(parent: Node) -> void:
	key_column = VBoxContainer.new()
	key_column.add_theme_constant_override("separation", 12)
	parent.add_child(key_column)
	key_status = Label.new()
	key_status.text = "Chọn phím cần đổi. Esc để hủy, Backspace để xóa phím phụ."
	key_status.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	key_status.custom_minimum_size.x = 760
	key_column.add_child(key_status)
	var headers := HBoxContainer.new()
	key_column.add_child(headers)
	for caption in ["Hành động", "Phím chính", "Phím phụ"]:
		var header := Label.new()
		header.text = caption
		if caption == "Hành động":
			header.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		else:
			header.custom_minimum_size.x = 160
		headers.add_child(header)
	var scroll := ScrollContainer.new()
	scroll.custom_minimum_size = Vector2(780, 340)
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.follow_focus = true
	key_column.add_child(scroll)
	var rows := VBoxContainer.new()
	rows.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.add_child(rows)
	var bindings: Node = get_node("/root/InputBindings")
	for action in bindings.ACTIONS:
		if action in SANDBOX_ACTIONS:
			continue
		var row := HBoxContainer.new()
		rows.add_child(row)
		var name_label := Label.new()
		name_label.text = bindings.ACTIONS[action]
		name_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		row.add_child(name_label)
		var buttons: Array[Button] = []
		for slot in range(2):
			var button := Button.new()
			button.custom_minimum_size = Vector2(160, 40)
			button.pressed.connect(_capture.bind(action, slot))
			row.add_child(button)
			UI.hover_feedback(button)
			buttons.append(button)
		key_buttons[action] = buttons
	var reset := Button.new()
	reset.text = "Khôi phục phím mặc định"
	reset.pressed.connect(func() -> void:
		capture_action = &""
		bindings.reset_defaults()
		key_status.text = "Đã khôi phục phím mặc định." if bindings.save_error == OK else "Đã khôi phục phím cho phiên này. Không lưu được cài đặt."
	)
	key_column.add_child(reset)
	UI.hover_feedback(reset)
	bindings.changed.connect(_sync_keys)
	_sync_keys()

func _sync_keys() -> void:
	var bindings: Node = get_node("/root/InputBindings")
	for action in key_buttons:
		for slot in range(2):
			key_buttons[action][slot].text = bindings.label(action, slot)

func _open_keys() -> void:
	_select_page(1)
	key_buttons[&"move_left"][0].grab_focus()

func _close_keys() -> void:
	_select_page(0)
	tab_buttons[1].grab_focus()

func _capture(action: StringName, slot: int) -> void:
	capture_action = action
	capture_slot = slot
	key_status.text = "Nhấn phím cho thao tác %s. Esc để hủy." % get_node("/root/InputBindings").ACTIONS[action]

func _capture_key(event: InputEventKey) -> void:
	if event.keycode == KEY_ESCAPE:
		capture_action = &""
		key_status.text = "Đã hủy đổi phím."
		return
	var code: int = event.physical_keycode if event.physical_keycode else event.keycode
	if event.ctrl_pressed or event.alt_pressed or event.meta_pressed or (event.shift_pressed and code != KEY_SHIFT):
		key_status.text = "Hãy nhấn một phím riêng lẻ."
		return
	if code == KEY_BACKSPACE and capture_slot == 1:
		code = 0
	var bindings: Node = get_node("/root/InputBindings")
	if bindings.rebind(capture_action, capture_slot, code):
		key_status.text = "Đã lưu phím." if bindings.save_error == OK else "Đã đổi phím cho phiên này. Không lưu được cài đặt."
		key_buttons[capture_action][capture_slot].grab_focus()
		capture_action = &""
	else:
		key_status.text = bindings.message

func _checkbox(parent: Node, label: String) -> CheckBox:
	var box := CheckBox.new()
	box.text = label
	parent.add_child(box)
	return box

func _change(key: String, value: Variant) -> void:
	if not updating:
		save_status_until = Time.get_ticks_msec() + 2300
		settings.set_option(key, value)

func _sync() -> void:
	if volume == null:
		return
	updating = true
	for key in volume_sliders:
		volume_sliders[key].value = settings.values[key] * 100
		volume_values[key].text = "%d%%" % volume_sliders[key].value
	_sync_display()
	mute.button_pressed = settings.values.muted
	flash.button_pressed = settings.values.reduced_flash
	shake.button_pressed = settings.values.reduced_shake
	compact_hud.button_pressed = settings.values.compact_hud
	text_size.select(clampi(roundi((settings.values.text_scale - 1) / 0.25), 0, 2))
	var font_size: int = roundi(20 * settings.values.text_scale)
	panel.theme = UI.build(settings.values.text_scale)
	title.add_theme_font_size_override("font_size", font_size + 29)
	status.text = "Đã lưu cài đặt" if settings.save_error == OK else "Đã áp dụng cho phiên này. Không lưu được cài đặt."
	status.add_theme_color_override("font_color", UI.JADE if settings.save_error == OK else UI.COPPER)
	updating = false

func open_menu() -> void:
	if opened:
		return
	was_paused = get_tree().paused
	get_parent().set_paused(true)
	opened = true
	resume.text = "Tiếp tục chơi (Esc)" if allow_hub_return and not was_paused else "Quay lại (Esc)"
	panel.show()
	dim.show()
	UI.reveal(panel, -28.0, func(shift: float) -> void: reveal_shift = shift)
	_select_page(0)
	master_volume.grab_focus()

func close_menu() -> void:
	if not opened:
		return
	opened = false
	if keys_open:
		_close_keys()
	panel.hide()
	dim.hide()
	master_volume.release_focus()
	get_parent().set_paused(was_paused)
	var recovery: Node = get_parent().get_node_or_null("FailureMenu")
	if recovery != null and recovery.opened:
		recovery.restore_focus()
	closed.emit()

func _process(_delta: float) -> void:
	status.visible = settings.save_error != OK or Time.get_ticks_msec() < save_status_until
	var viewport_size: Vector2 = get_viewport().get_visible_rect().size
	dim.size = viewport_size
	panel.size = Vector2(minf(1040, viewport_size.x - 48), panel.get_combined_minimum_size().y)
	panel.position = (viewport_size - panel.size) / 2.0
	panel.position.x += reveal_shift

func _input(event: InputEvent) -> void:
	var story: Node = get_parent().get_node_or_null("StorySequence")
	if story != null and story.opened:
		return
	if event is InputEventKey and event.echo:
		return
	if opened and capture_action != &"" and event is InputEventKey:
		if event.pressed:
			_capture_key(event)
		get_viewport().set_input_as_handled()
		return
	if opened and keys_open and event.is_action_pressed("pause"):
		_close_keys()
		get_viewport().set_input_as_handled()
		return
	if event.is_action_pressed("settings") or (opened and event.is_action_pressed("pause")):
		if opened:
			close_menu()
		else:
			open_menu()
		get_viewport().set_input_as_handled()
