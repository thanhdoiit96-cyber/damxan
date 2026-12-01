extends CanvasLayer

@onready var settings: Node = get_node("/root/GameSettings")

var panel: PanelContainer
var dim: ColorRect
var was_paused: bool = false
var volume: HSlider
var mute: CheckBox
var flash: CheckBox
var shake: CheckBox
var text_size: OptionButton
var status: Label
var title: Label
var resume: Button
var opened: bool = false
var updating: bool = false
var main_column: VBoxContainer
var key_column: VBoxContainer
var key_status: Label
var key_buttons: Dictionary = {}
var capture_action: StringName = &""
var capture_slot: int = 0
var keys_open: bool = false
var keys_button: Button
var equipment_button: Button

func _ready() -> void:
	layer = 40
	process_mode = Node.PROCESS_MODE_ALWAYS
	dim = ColorRect.new()
	dim.color = Color(0.02, 0.03, 0.05, 0.94)
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(dim)
	panel = PanelContainer.new()
	var background := StyleBoxFlat.new()
	background.bg_color = Color(0.06, 0.08, 0.11, 1.0)
	panel.add_theme_stylebox_override("panel", background)
	panel.offset_left = 510
	panel.offset_top = 230
	panel.offset_right = 1410
	panel.offset_bottom = 850
	add_child(panel)
	var margin := MarginContainer.new()
	for side in ["left", "right", "top", "bottom"]:
		margin.add_theme_constant_override("margin_" + side, 32)
	panel.add_child(margin)
	var column := VBoxContainer.new()
	main_column = column
	column.add_theme_constant_override("separation", 16)
	margin.add_child(column)
	title = Label.new()
	title.text = "SETTINGS | P / Esc: close"
	column.add_child(title)
	var volume_label := Label.new()
	volume_label.text = "SFX volume (Left / Right)"
	column.add_child(volume_label)
	volume = HSlider.new()
	volume.min_value = 0
	volume.max_value = 100
	volume.step = 5
	volume.custom_minimum_size.y = 36
	column.add_child(volume)
	mute = _checkbox(column, "Mute sound")
	flash = _checkbox(column, "Reduced flash / impact brightness")
	shake = _checkbox(column, "Disable camera shake")
	text_size = OptionButton.new()
	for label in ["Text: 100%", "Text: 125%", "Text: 150%"]:
		text_size.add_item(label)
	column.add_child(text_size)
	status = Label.new()
	column.add_child(status)
	keys_button = Button.new()
	keys_button.text = "Keyboard controls..."
	column.add_child(keys_button)
	keys_button.pressed.connect(_open_keys)
	equipment_button = Button.new()
	equipment_button.text = "Equipment attachment lab (prototype)"
	equipment_button.pressed.connect(_open_equipment_lab)
	column.add_child(equipment_button)
	_build_keys(margin)
	resume = Button.new()
	resume.text = "Resume / close settings"
	column.add_child(resume)
	var controls: Array[Control] = [volume, mute, flash, shake, text_size, keys_button, equipment_button, resume]
	var focus_style := StyleBoxFlat.new()
	focus_style.bg_color = Color(0, 0, 0, 0)
	focus_style.border_color = Color(1, 0.8, 0.3)
	focus_style.set_border_width_all(2)
	for i in range(controls.size()):
		controls[i].add_theme_stylebox_override("focus", focus_style)
		controls[i].focus_neighbor_top = controls[i].get_path_to(controls[(i + controls.size() - 1) % controls.size()])
		controls[i].focus_neighbor_bottom = controls[i].get_path_to(controls[(i + 1) % controls.size()])
		controls[i].focus_next = controls[i].focus_neighbor_bottom
		controls[i].focus_previous = controls[i].focus_neighbor_top
	volume.value_changed.connect(func(v: float) -> void: _change("sfx_volume", v / 100.0))
	mute.toggled.connect(func(v: bool) -> void: _change("muted", v))
	flash.toggled.connect(func(v: bool) -> void: _change("reduced_flash", v))
	shake.toggled.connect(func(v: bool) -> void: _change("reduced_shake", v))
	text_size.item_selected.connect(func(index: int) -> void: _change("text_scale", 1.0 + index * 0.25))
	resume.pressed.connect(close_menu)
	settings.changed.connect(_sync)
	_sync()
	panel.hide()
	dim.hide()

func _open_equipment_lab() -> void:
	var level: Node = get_parent()
	if level.has_method("store_recovery_state"):
		level.store_recovery_state()
	var tree: SceneTree = get_tree()
	var result: Error = tree.change_scene_to_file("res://scenes/levels/sandbox/equipment_sandbox.tscn")
	if result == OK:
		tree.paused = false
	else:
		status.text = "Equipment lab could not be opened."

func _build_keys(parent: Node) -> void:
	key_column = VBoxContainer.new()
	key_column.add_theme_constant_override("separation", 12)
	parent.add_child(key_column)
	var heading := Label.new()
	heading.text = "KEYBOARD CONTROLS"
	key_column.add_child(heading)
	key_status = Label.new()
	key_status.text = "Choose a key. Esc: cancel. Backspace: clear alternate.\nP / Esc / Tab / Enter stay reserved for menus."
	key_status.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	key_status.custom_minimum_size.x = 760
	key_column.add_child(key_status)
	var headers := HBoxContainer.new()
	key_column.add_child(headers)
	for caption in ["Action", "Primary", "Alternate"]:
		var header := Label.new()
		header.text = caption
		if caption == "Action":
			header.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		else:
			header.custom_minimum_size.x = 160
		headers.add_child(header)
	var scroll := ScrollContainer.new()
	scroll.custom_minimum_size = Vector2(780, 340)
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	key_column.add_child(scroll)
	var rows := VBoxContainer.new()
	rows.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.add_child(rows)
	var bindings: Node = get_node("/root/InputBindings")
	for action in bindings.ACTIONS:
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
			buttons.append(button)
		key_buttons[action] = buttons
	var reset := Button.new()
	reset.text = "Restore default keys"
	reset.pressed.connect(func() -> void:
		capture_action = &""
		bindings.reset_defaults()
		key_status.text = "Default keys restored." if bindings.save_error == OK else "Defaults applied this session; save unavailable."
	)
	key_column.add_child(reset)
	var back := Button.new()
	back.text = "Back to settings (Esc)"
	back.pressed.connect(_close_keys)
	key_column.add_child(back)
	bindings.changed.connect(_sync_keys)
	_sync_keys()
	key_column.hide()

func _sync_keys() -> void:
	var bindings: Node = get_node("/root/InputBindings")
	for action in key_buttons:
		for slot in range(2):
			key_buttons[action][slot].text = bindings.label(action, slot)

func _open_keys() -> void:
	keys_open = true
	main_column.hide()
	key_column.show()
	key_buttons[&"move_left"][0].grab_focus()

func _close_keys() -> void:
	capture_action = &""
	keys_open = false
	key_column.hide()
	main_column.show()
	keys_button.grab_focus()

func _capture(action: StringName, slot: int) -> void:
	capture_action = action
	capture_slot = slot
	key_status.text = "Press a key for %s. Esc cancels." % get_node("/root/InputBindings").ACTIONS[action]

func _capture_key(event: InputEventKey) -> void:
	if event.keycode == KEY_ESCAPE:
		capture_action = &""
		key_status.text = "Key change cancelled."
		return
	var code: int = event.physical_keycode if event.physical_keycode else event.keycode
	if event.ctrl_pressed or event.alt_pressed or event.meta_pressed or (event.shift_pressed and code != KEY_SHIFT):
		key_status.text = "Choose a single key without modifiers."
		return
	if code == KEY_BACKSPACE and capture_slot == 1:
		code = 0
	var bindings: Node = get_node("/root/InputBindings")
	if bindings.rebind(capture_action, capture_slot, code):
		key_status.text = "Key saved." if bindings.save_error == OK else "Key applied this session; save unavailable."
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
		settings.set_option(key, value)

func _sync() -> void:
	if volume == null:
		return
	updating = true
	volume.value = settings.values.sfx_volume * 100
	mute.button_pressed = settings.values.muted
	flash.button_pressed = settings.values.reduced_flash
	shake.button_pressed = settings.values.reduced_shake
	text_size.select(clampi(roundi((settings.values.text_scale - 1) / 0.25), 0, 2))
	var font_size: int = roundi(20 * settings.values.text_scale)
	var menu_theme := Theme.new()
	menu_theme.default_font_size = font_size
	panel.theme = menu_theme
	title.add_theme_font_size_override("font_size", font_size + 4)
	status.text = "Settings saved" if settings.save_error == OK else "Applied this session; save unavailable"
	updating = false

func open_menu() -> void:
	if opened:
		return
	was_paused = get_tree().paused
	get_parent().set_paused(true)
	opened = true
	panel.show()
	dim.show()
	volume.grab_focus()

func close_menu() -> void:
	if not opened:
		return
	opened = false
	if keys_open:
		_close_keys()
	panel.hide()
	dim.hide()
	volume.release_focus()
	get_parent().set_paused(was_paused)
	var recovery: Node = get_parent().get_node_or_null("FailureMenu")
	if recovery != null and recovery.opened:
		recovery.restore_focus()

func _process(_delta: float) -> void:
	var viewport_size: Vector2 = get_viewport().get_visible_rect().size
	dim.size = viewport_size
	panel.size = Vector2(900, maxf(620, panel.get_combined_minimum_size().y))
	panel.position = (viewport_size - panel.size) / 2.0

func _input(event: InputEvent) -> void:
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
