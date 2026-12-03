extends CanvasLayer

const UI := preload("res://scripts/ui/dam_san_theme.gd")
const WOVEN_RULE := preload("res://scripts/ui/woven_rule.gd")
const MENU_CORNERS := preload("res://scripts/ui/menu_corners.gd")
const HUB := "res://scenes/ui/main_hub.tscn"

var opened := false
var overlay: ColorRect
var frame: CenterContainer
var panel: PanelContainer
var resume_button: Button
var settings_button: Button
var status: Label
var heading: Label
@onready var settings_menu: CanvasLayer = get_parent().get_node("SettingsMenu")

func _ready() -> void:
	layer = 24
	process_mode = Node.PROCESS_MODE_ALWAYS
	overlay = ColorRect.new()
	overlay.color = Color("151720c9")
	add_child(overlay)
	overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	frame = CenterContainer.new()
	add_child(frame)
	frame.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	panel = PanelContainer.new()
	panel.custom_minimum_size.x = 520
	panel.add_theme_stylebox_override("panel", UI.menu_panel())
	frame.add_child(panel)
	var margin := MarginContainer.new()
	for side in ["left", "right", "top", "bottom"]:
		margin.add_theme_constant_override("margin_" + side, 30)
	panel.add_child(margin)
	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 14)
	margin.add_child(column)
	heading = Label.new()
	heading.text = "Tạm dừng"
	UI.display_title(heading)
	column.add_child(heading)
	column.add_child(WOVEN_RULE.new())
	resume_button = _button(column, "Tiếp tục (Esc)", close_menu)
	UI.primary(resume_button)
	settings_button = _button(column, "Cài đặt (P)", settings_menu.open_menu)
	_button(column, "Về sảnh", return_to_hub)
	status = Label.new()
	column.add_child(status)
	status.hide()
	panel.add_child(MENU_CORNERS.new())
	settings_menu.closed.connect(_restore_focus)
	get_node("/root/GameSettings").changed.connect(_apply_theme)
	_apply_theme()
	overlay.hide()
	frame.hide()

func _button(parent: VBoxContainer, caption: String, action: Callable) -> Button:
	var button := Button.new()
	button.text = caption
	button.custom_minimum_size.y = 52
	button.pressed.connect(action)
	parent.add_child(button)
	UI.hover_feedback(button)
	return button

func _apply_theme() -> void:
	var factor: float = get_node("/root/GameSettings").values.text_scale
	panel.theme = UI.build(factor)
	heading.add_theme_font_size_override("font_size", roundi(48 * minf(factor, 1.25)))

func open_menu() -> void:
	if get_tree().paused:
		return
	opened = true
	get_parent().set_paused(true)
	overlay.show()
	frame.show()
	UI.reveal(frame, -32.0, func(shift: float) -> void: frame.position.x = shift)
	resume_button.grab_focus()

func close_menu() -> void:
	opened = false
	frame.hide()
	overlay.hide()
	get_parent().set_paused(false)

func return_to_hub() -> void:
	var tree := get_tree()
	get_parent().store_recovery_state()
	if tree.change_scene_to_file(HUB) == OK:
		tree.paused = false
	else:
		status.text = "Không mở được sảnh."
		status.show()

func _restore_focus() -> void:
	if opened:
		settings_button.grab_focus()

func _input(event: InputEvent) -> void:
	if opened and not settings_menu.opened and not event.is_echo() and event.is_action_pressed("pause"):
		get_viewport().set_input_as_handled()
		close_menu()
