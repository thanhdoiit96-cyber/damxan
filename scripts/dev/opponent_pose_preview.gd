extends VBoxContainer

const FRAMES := preload("res://scripts/enemies/tutorial_pose_frames.gd")
const NAMES := ["Bù nhìn tập đòn", "Bạn tập trong buôn", "Lợn rừng", "Thú giữ lối"]
const DISPLAY_HEIGHTS := [146, 154, 94, 182]

var subject := 0
var walking := false
var elapsed := 0.0
var picture: TextureRect
var atlas := AtlasTexture.new()
var motion: CheckButton
var frame_label: Label

func _ready() -> void:
	add_theme_constant_override("separation", 8)
	var subjects := OptionButton.new()
	for title in NAMES:
		subjects.add_item(title)
	subjects.item_selected.connect(_select_subject)
	add_child(subjects)
	var controls := HBoxContainer.new()
	add_child(controls)
	motion = CheckButton.new()
	motion.text = "Di chuyển"
	motion.disabled = true
	motion.toggled.connect(_select_motion)
	controls.add_child(motion)
	var facing := CheckButton.new()
	facing.text = "Quay trái"
	facing.toggled.connect(func(enabled: bool) -> void: picture.flip_h = enabled)
	controls.add_child(facing)
	var stage := Control.new()
	stage.custom_minimum_size.y = 189
	stage.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(stage)
	picture = TextureRect.new()
	atlas.atlas = FRAMES.SHEET
	atlas.filter_clip = true
	picture.texture = atlas
	picture.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	picture.stretch_mode = TextureRect.STRETCH_SCALE
	picture.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	picture.mouse_filter = Control.MOUSE_FILTER_IGNORE
	stage.add_child(picture)
	stage.resized.connect(_position_pose)
	frame_label = Label.new()
	add_child(frame_label)
	set_process(false)
	_draw_pose()

func set_preview_open(enabled: bool) -> void:
	visible = enabled
	elapsed = 0.0
	set_process(enabled)
	if enabled:
		_draw_pose()

func _select_subject(index: int) -> void:
	subject = index
	motion.disabled = index == 0
	if index == 0:
		motion.set_pressed_no_signal(false)
	_select_motion(motion.button_pressed)

func _select_motion(enabled: bool) -> void:
	walking = enabled and subject != 0
	elapsed = 0.0
	_draw_pose()

func _process(delta: float) -> void:
	elapsed += delta
	_draw_pose()

func _draw_pose() -> void:
	var frame := FRAMES.frame_index(subject, walking, elapsed)
	var source := FRAMES.region(subject, frame)
	if atlas.region == source:
		return
	atlas.region = source
	picture.size = FRAMES.draw_size(subject, frame, DISPLAY_HEIGHTS[subject])
	_position_pose()
	var column := frame - 3 if walking else frame
	frame_label.text = "%s · Mốc %s" % ["Di chuyển" if walking else "Idle", "ABCD"[column]]

func _position_pose() -> void:
	picture.position = Vector2((picture.get_parent().size.x - picture.size.x) * 0.5, 185.0 - picture.size.y)
