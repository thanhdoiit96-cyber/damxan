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
		theme.set_stylebox("hover", type, surface(Color("54383f"), COPPER, 2))
		theme.set_stylebox("pressed", type, surface(Color("693f44"), COPPER, 2))
		theme.set_stylebox("disabled", type, surface(INK, Color("494451"), 2))
		theme.set_stylebox("focus", type, surface(Color.TRANSPARENT, Color("ffcf87"), 3, 0))
	theme.set_stylebox("slider", "HSlider", surface(INK, Color("674f59"), 2, 4))
	theme.set_stylebox("grabber_area", "HSlider", surface(TERRACOTTA, COPPER, 1, 4))
	theme.set_stylebox("grabber_area_highlight", "HSlider", surface(TERRACOTTA.lightened(0.13), COPPER, 1, 4))
	return theme

static func primary(button: Button) -> void:
	button.add_theme_stylebox_override("normal", surface(Color("703d3d"), COPPER, 2, 12))
	button.add_theme_stylebox_override("hover", surface(Color("904d46"), Color("ffcf87"), 2, 12))
	button.add_theme_stylebox_override("pressed", surface(Color("a15549"), Color("ffcf87"), 2, 12))
