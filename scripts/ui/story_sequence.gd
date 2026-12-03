extends CanvasLayer

signal finished

const UI := preload("res://scripts/ui/dam_san_theme.gd")
const WOVEN := preload("res://scripts/ui/woven_rule.gd")

var opened := false
var title: Label
var speaker: Label
var body: Label
var advance_button: Button
var skip_button: Button
var backdrop: TextureRect
var frame: CenterContainer
var panel: PanelContainer
var lines: Array
var line_index := 0
var finish_caption := ""

func _ready() -> void:
	layer = 50
	process_mode = Node.PROCESS_MODE_ALWAYS
	backdrop = TextureRect.new()
	backdrop.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	backdrop.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	add_child(backdrop)
	backdrop.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var dim := ColorRect.new()
	dim.color = Color("161722ac")
	add_child(dim)
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	frame = CenterContainer.new()
	add_child(frame)
	frame.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	panel = PanelContainer.new()
	panel.add_theme_stylebox_override("panel", UI.menu_panel())
	frame.add_child(panel)
	var margin := MarginContainer.new()
	for side in ["left", "right", "top", "bottom"]:
		margin.add_theme_constant_override("margin_" + side, 32)
	panel.add_child(margin)
	var column := VBoxContainer.new()
	column.custom_minimum_size.x = 660
	column.add_theme_constant_override("separation", 14)
	margin.add_child(column)
	title = Label.new()
	UI.display_title(title)
	column.add_child(title)
	column.add_child(WOVEN.new())
	speaker = Label.new()
	speaker.add_theme_color_override("font_color", UI.COPPER)
	column.add_child(speaker)
	body = Label.new()
	body.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	body.custom_minimum_size.y = 125
	column.add_child(body)
	var actions := HBoxContainer.new()
	actions.alignment = BoxContainer.ALIGNMENT_END
	actions.add_theme_constant_override("separation", 12)
	column.add_child(actions)
	skip_button = Button.new()
	skip_button.text = "Bỏ qua (Esc)"
	skip_button.pressed.connect(_finish)
	actions.add_child(skip_button)
	UI.hover_feedback(skip_button)
	advance_button = Button.new()
	advance_button.pressed.connect(advance)
	actions.add_child(advance_button)
	UI.primary(advance_button)
	UI.hover_feedback(advance_button)
	get_node("/root/GameSettings").changed.connect(_scale)
	_scale()
	hide()

func _scale() -> void:
	var factor: float = get_node("/root/GameSettings").values.text_scale
	panel.theme = UI.build(factor)
	title.add_theme_font_size_override("font_size", roundi(37 * factor))

func play(caption: String, dialogue: Array, art: Texture2D = null, final_action: String = "Vào màn chơi") -> void:
	if opened or dialogue.is_empty():
		return
	title.text = caption
	finish_caption = final_action
	lines = dialogue
	line_index = 0
	backdrop.texture = art
	backdrop.visible = art != null
	opened = true
	_show_line()
	show()
	advance_button.grab_focus()

func advance() -> void:
	if not opened:
		return
	if line_index == lines.size() - 1:
		_finish()
		return
	line_index += 1
	_show_line()

func _show_line() -> void:
	speaker.text = lines[line_index][0]
	body.text = lines[line_index][1]
	advance_button.text = finish_caption if line_index == lines.size() - 1 else "Tiếp"

func _finish() -> void:
	if not opened:
		return
	opened = false
	hide()
	finished.emit()

func _input(event: InputEvent) -> void:
	if opened and not event.is_echo() and event.is_action_pressed("pause"):
		get_viewport().set_input_as_handled()
		_finish()
