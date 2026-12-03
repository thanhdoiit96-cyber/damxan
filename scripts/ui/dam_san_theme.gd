extends RefCounted

const INK := Color("161923")
const PANEL := Color("24222e")
const PARCHMENT := Color("f0e3c9")
const MUTED := Color("c3b59d")
const COPPER := Color("d59467")
const TERRACOTTA := Color("a94e43")
const JADE := Color("8bc2ac")

static func surface(color: Color, edge: Color, width: int = 2, padding: int = 10) -> StyleBoxFlat:
	var box := StyleBoxFlat.new()
	box.bg_color = color
	box.border_color = edge
	box.set_border_width_all(width)
	for side in [SIDE_LEFT, SIDE_TOP, SIDE_RIGHT, SIDE_BOTTOM]:
		box.set_content_margin(side, padding)
	return box

static func panel() -> StyleBoxFlat:
	var box := surface(PANEL, Color("82605a"), 2, 0)
	box.border_width_top = 4
	box.border_color = Color("a66b54")
	box.shadow_color = Color(0, 0, 0, 0.35)
	box.shadow_size = 8
	return box

static func menu_panel() -> StyleBoxFlat:
	var box := surface(Color("1f1e29"), Color("76574f"), 2, 0)
	box.border_width_top = 3
	box.shadow_color = Color("0c0810a8")
	box.shadow_size = 20
	box.shadow_offset = Vector2(0, 8)
	return box

static func display_title(label: Label) -> void:
	var serif := SystemFont.new()
	serif.font_names = PackedStringArray(["Georgia", "Noto Serif", "DejaVu Serif"])
	serif.font_weight = 700
	label.add_theme_font_override("font", serif)
	label.add_theme_color_override("font_color", PARCHMENT)

static func reduce_motion(control: Control) -> bool:
	var settings: Node = control.get_node("/root/GameSettings")
	return settings.values.reduced_flash or settings.values.reduced_shake

static func reveal(control: Control, offset_x: float, set_shift: Callable) -> void:
	if control.has_meta("reveal_tween"):
		var previous: Tween = control.get_meta("reveal_tween")
		if previous.is_valid():
			previous.kill()
	if reduce_motion(control):
		control.modulate.a = 1.0
		set_shift.call(0.0)
		return
	control.modulate.a = 0.0
	set_shift.call(offset_x)
	var tween := control.create_tween().set_parallel().set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	control.set_meta("reveal_tween", tween)
	tween.tween_method(set_shift, offset_x, 0.0, 0.42)
	tween.tween_property(control, "modulate:a", 1.0, 0.34)

static func hover_feedback(button: Button) -> void:
	button.mouse_entered.connect(_hover_toward.bind(button, Color("ffe8c4").lightened(0.45)))
	button.mouse_exited.connect(_hover_toward.bind(button, Color.WHITE))
	button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND

static func _hover_toward(button: Button, tint: Color) -> void:
	if button.has_meta("hover_tween"):
		var previous: Tween = button.get_meta("hover_tween")
		if previous.is_valid():
			previous.kill()
	if reduce_motion(button):
		button.self_modulate = tint
		return
	var tween := button.create_tween()
	button.set_meta("hover_tween", tween)
	tween.tween_property(button, "self_modulate", tint, 0.15)

static func meter(bar: ProgressBar, fill: Color) -> void:
	bar.add_theme_stylebox_override("background", surface(INK, Color("63515a"), 2, 0))
	bar.add_theme_stylebox_override("fill", surface(fill, fill.lightened(0.16), 1, 0))

static func build(text_scale: float = 1.0) -> Theme:
	var theme := Theme.new()
	theme.default_font_size = roundi(20 * text_scale)
	theme.set_color("font_color", "Label", PARCHMENT)
	theme.set_color("font_color", "ItemList", PARCHMENT)
	theme.set_color("font_color", "PopupMenu", PARCHMENT)
	theme.set_stylebox("panel", "PopupMenu", panel())
	theme.set_stylebox("hover", "PopupMenu", surface(Color("59383b"), COPPER, 1))
	theme.set_stylebox("panel", "PanelContainer", panel())
	for type in ["Button", "OptionButton", "CheckBox"]:
		theme.set_color("font_color", type, PARCHMENT)
		theme.set_color("font_hover_color", type, Color.WHITE)
		theme.set_color("font_focus_color", type, Color.WHITE)
		theme.set_color("font_disabled_color", type, Color("97919b"))
		theme.set_stylebox("normal", type, surface(Color("342d3b"), Color("75555b"), 2))
		theme.set_stylebox("hover", type, surface(Color("604348"), Color("edb481"), 2))
		theme.set_stylebox("pressed", type, surface(Color("693f44"), COPPER, 2))
		theme.set_stylebox("disabled", type, surface(INK, Color("494451"), 2))
		theme.set_stylebox("focus", type, surface(Color.TRANSPARENT, Color("ffcf87"), 3, 0))
	theme.set_stylebox("slider", "HSlider", surface(INK, Color("674f59"), 2, 4))
	theme.set_stylebox("grabber_area", "HSlider", surface(TERRACOTTA, COPPER, 1, 4))
	theme.set_stylebox("grabber_area_highlight", "HSlider", surface(TERRACOTTA.lightened(0.13), COPPER, 1, 4))
	return theme

static func primary(button: Button) -> void:
	button.add_theme_stylebox_override("normal", _action_surface(Color("743e3a"), COPPER))
	button.add_theme_stylebox_override("hover", _action_surface(Color("905045"), Color("ffcf87")))
	button.add_theme_stylebox_override("pressed", _action_surface(Color("9c5145"), Color("ffcf87")))

static func _action_surface(color: Color, edge: Color) -> StyleBoxFlat:
	var box := surface(color, edge, 1, 14)
	box.border_width_left = 5
	box.border_width_bottom = 3
	box.set_content_margin(SIDE_LEFT, 21)
	box.set_content_margin(SIDE_RIGHT, 21)
	return box
