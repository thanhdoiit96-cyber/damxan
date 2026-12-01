extends Node2D
const BODY = preload("res://scripts/player/trail_pose_study.gd")
var figures: Array[Node2D] = []
var mode: StringName = &"stand"
var phase: float = 0
var playback: float = 0.25
var playing: bool = true
var slider: HSlider
var phase_label: Label

func _ready() -> void:
	var canvas := CanvasLayer.new()
	add_child(canvas)
	var column := VBoxContainer.new()
	column.position = Vector2(28,24)
	canvas.add_child(column)
	var title := Label.new()
	title.text = "TRAIL 01 / LAYERED POSE STUDY / VISUAL REVIEW PENDING"
	title.add_theme_font_size_override("font_size",28)
	column.add_child(title)
	var row := HBoxContainer.new()
	column.add_child(row)
	for id in [&"stand",&"dao_ready",&"walk"]:
		_button(row,str(id),func() -> void: set_mode(id))
	_button(row,"Play / pause",func() -> void: playing = not playing)
	_button(row,"0.25x / 1x",func() -> void: playback = 1 if playback < 1 else 0.25)
	_button(row,"Joints",func() -> void:
		for figure in figures: figure.show_guides = not figure.show_guides)
	_button(row,"Equipment lab",func() -> void: get_tree().change_scene_to_file("res://scenes/levels/sandbox/equipment_sandbox.tscn"))
	slider = HSlider.new()
	slider.min_value = 0
	slider.max_value = 1
	slider.step = 0.001
	slider.custom_minimum_size = Vector2(1100,36)
	slider.value_changed.connect(func(value: float) -> void:
		phase = value
		playing = false)
	column.add_child(slider)
	phase_label = Label.new()
	phase_label.add_theme_font_size_override("font_size",22)
	column.add_child(phase_label)
	for i in range(2):
		var figure: Node2D = BODY.new()
		figure.position = Vector2(470 if i==0 else 1440,860)
		figure.scale = Vector2(7 if i==0 else -7,7)
		figure.playing = false
		add_child(figure)
		figure.set_process(false)
		figures.append(figure)
	queue_redraw()

func _button(row: Control, title: String, action: Callable) -> void:
	var button := Button.new()
	button.text = title
	button.custom_minimum_size = Vector2(150,46)
	button.add_theme_font_size_override("font_size",23)
	button.pressed.connect(func() -> void:
		action.call()
		if is_instance_valid(button) and button.is_inside_tree():
			button.release_focus())
	row.add_child(button)

func set_mode(value: StringName) -> void:
	mode = value
	phase = 0
	playing = true

func _process(delta: float) -> void:
	if mode == &"walk" and playing:
		phase = fposmod(phase+delta*playback/0.9,1)
	for figure in figures:
		figure.mode = mode
		figure.phase = phase
		figure._update_pose()
		figure.queue_redraw()
	slider.set_value_no_signal(phase)
	phase_label.text = "%s | phase %.3f | %.2fx | %s | near: %s | far: %s" % [mode,phase,playback,"playing" if playing else "paused",figures[0].foot_poses.near.state,figures[0].foot_poses.far.state]

func _draw() -> void:
	draw_rect(Rect2(0,210,960,870),Color("15212a"))
	draw_rect(Rect2(960,210,960,870),Color("d3c6af"))
	draw_line(Vector2(30,860),Vector2(930,860),Color("7e9186"),2)
	draw_line(Vector2(990,860),Vector2(1890,860),Color("8b7c67"),2)
