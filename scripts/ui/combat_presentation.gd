extends CanvasLayer

const UI := preload("res://scripts/ui/dam_san_theme.gd")
const COMBAT_METER := preload("res://scripts/ui/combat_meter.gd")

@onready var settings: Node = get_node("/root/GameSettings")

@export var player: SandboxPlayer
@export var camera: Camera2D
@export var profile: FeedbackProfile
var message: Label
var hud: PanelContainer
var hp_label: Label
var hp: COMBAT_METER
var dash_bar: COMBAT_METER
var parry_bar: COMBAT_METER
var cooldown: Label
var ability_row: HBoxContainer
var dash_label: Label
var parry_label: Label
var equipment_label: Label
var quick_settings: Button
var message_left: float = 0.0
var shake_left: float = 0.0
var markers: Array[Control] = []
var sound: AudioStreamPlayer
var waves: Dictionary = {}

func _ready() -> void:
	layer = 10
	process_mode = Node.PROCESS_MODE_ALWAYS
	hud = PanelContainer.new()
	hud.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(hud)
	var plate := UI.surface(Color("191923b5"), Color("98715ca8"), 1, 8)
	plate.border_width_left = 2
	hud.add_theme_stylebox_override("panel", plate)
	var hud_column := VBoxContainer.new()
	hud_column.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hud_column.custom_minimum_size.x = 226
	hud_column.add_theme_constant_override("separation", 4)
	hud.add_child(hud_column)
	var meters := HBoxContainer.new()
	ability_row = meters
	meters.mouse_filter = Control.MOUSE_FILTER_IGNORE
	meters.add_theme_constant_override("separation", 8)
	hud_column.add_child(meters)
	message = Label.new()
	message.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	message.mouse_filter = Control.MOUSE_FILTER_IGNORE
	message.add_theme_color_override("font_color", UI.PARCHMENT)
	message.add_theme_color_override("font_outline_color", UI.INK)
	message.add_theme_constant_override("outline_size", 8)
	add_child(message)
	hp_label = Label.new()
	hp_label.add_theme_color_override("font_color", UI.PARCHMENT)
	hp = COMBAT_METER.new()
	dash_bar = COMBAT_METER.new()
	parry_bar = COMBAT_METER.new()
	dash_label = Label.new()
	parry_label = Label.new()
	dash_label.add_theme_color_override("font_color", Color("edb776"))
	parry_label.add_theme_color_override("font_color", Color("9dd0bb"))
	_add_meter(hud_column, hp_label, hp, Color("bf5449"), 18)
	hud_column.move_child(hp.get_parent(), 0)
	hp.gemstone = true
	_add_meter(meters, dash_label, dash_bar, Color("b98348"), 11)
	_add_meter(meters, parry_label, parry_bar, Color("5d9d87"), 11)
	cooldown = Label.new()
	cooldown.add_theme_color_override("font_color", UI.MUTED)
	hud_column.add_child(cooldown)
	equipment_label = Label.new()
	equipment_label.add_theme_color_override("font_color", UI.COPPER)
	hud_column.add_child(equipment_label)
	quick_settings = Button.new()
	quick_settings.text = "⚙"
	quick_settings.tooltip_text = "Cài đặt (P)"
	quick_settings.focus_mode = Control.FOCUS_NONE
	add_child(quick_settings)
	UI.hover_feedback(quick_settings)
	quick_settings.pressed.connect(func() -> void:
		var menu: Node = get_parent().get_node_or_null("SettingsMenu")
		if menu != null:
			menu.open_menu()
	)
	sound = AudioStreamPlayer.new()
	sound.bus = "SFX"
	sound.volume_db = -12
	add_child(sound)
	for entry in [["HIT", 440.0], ["PARRY", 880.0], ["HURT", 220.0], ["BLOCK", 310.0]]:
		var data := PackedByteArray()
		data.resize(3528)
		for sample in range(1764):
			data.encode_s16(sample * 2, int(2400 * sin(PI * sample / 1764.0) * sin(TAU * entry[1] * sample / 22050.0)))
		var wave := AudioStreamWAV.new()
		wave.format = AudioStreamWAV.FORMAT_16_BITS
		wave.mix_rate = 22050
		wave.data = data
		waves[entry[0]] = wave
	player.combat.hit_confirmed.connect(_hit)
	player.health.damaged.connect(_hurt)
	player.health.parried.connect(_parry)
	player.health.blocked.connect(_block)
	player.respawned.connect(clear_effects)
	player.movement_event.connect(_movement_hint)
	settings.changed.connect(_settings_changed)
	_settings_changed()

func _add_meter(parent: Container, caption: Label, bar: COMBAT_METER, tint: Color, height: float) -> void:
	var column := VBoxContainer.new()
	column.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	column.add_theme_constant_override("separation", 2)
	column.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(column)
	column.add_child(caption)
	bar.custom_minimum_size.y = height
	bar.tint = tint
	column.add_child(bar)

func _movement_hint(kind: StringName) -> void:
	if kind == &"mantle_blocked":
		message.text = "Phía trên mép không đủ chỗ trèo"
		message.visible = true
		message_left = profile.message_seconds

func _hit(event: DamageEvent) -> void:
	_feedback("HIT", event)
	if player.combat.combo_hit_count > 1:
		message.text += " | COMBO %d" % player.combat.combo_hit_count

func _hurt(event: DamageEvent) -> void:
	_feedback("HURT", event)

func _parry(event: DamageEvent) -> void:
	_feedback("PARRY", event)

func _block(event: DamageEvent, chip_damage: float) -> void:
	_feedback("BLOCK", event, chip_damage)

func _feedback(kind: String, event: DamageEvent, chip_damage: float = -1.0) -> void:
	var amount: float = event.damage if chip_damage < 0.0 else chip_damage
	match kind:
		"HIT": message.text = "Đánh trúng −%d" % amount
		"HURT": message.text = "Mất máu −%d" % amount
		"BLOCK": message.text = "Đỡ khiên −%.1f" % amount
		"PARRY": message.text = "Gạt đòn thành công"
	message.visible = true
	message_left = profile.message_seconds
	if not settings.values.reduced_shake:
		shake_left = profile.shake_seconds
	var target: Object = instance_from_id(event.target_id)
	if target is Node and target.get_parent() is Node2D:
		var marker: Control = preload("res://scripts/ui/impact_marker.gd").new()
		var defender: Node2D = target.get_parent()
		var hurtbox := defender.get_node_or_null("Hurtbox") as Node2D
		var center := hurtbox.global_position if hurtbox != null else defender.global_position + Vector2(0, -32)
		marker.world_position = center - Vector2(event.direction.x * 9.0, 0)
		marker.direction = -1.0 if event.direction.x < 0.0 else 1.0
		marker.kind = kind
		marker.position = get_viewport().get_canvas_transform() * marker.world_position
		marker.duration = profile.impact_seconds
		marker.remaining = marker.duration
		marker.radius = profile.impact_radius
		marker.reduced = settings.values.reduced_flash
		marker.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(marker)
		markers.append(marker)
	if DisplayServer.get_name() != "headless":
		sound.stream = waves[kind]
		sound.play()

func _settings_changed() -> void:
	var size: int = roundi(20 * settings.values.text_scale)
	hud.theme = UI.build(settings.values.text_scale)
	quick_settings.theme = hud.theme
	for label in [message, hp_label, dash_label, parry_label, cooldown, equipment_label]:
		if label != null:
			label.add_theme_font_size_override("font_size", size)
	for label in [dash_label, parry_label, cooldown, equipment_label]:
		label.add_theme_font_size_override("font_size", roundi(size * 0.84))
	if settings.values.reduced_shake:
		shake_left = 0.0
		_reset_shake()
	for marker in markers:
		if is_instance_valid(marker):
			marker.reduced = settings.values.reduced_flash

func _reset_shake() -> void:
	camera.offset -= camera.get_meta("shake_applied", Vector2.ZERO)
	camera.set_meta("shake_applied", Vector2.ZERO)
	camera.set_meta("shake_offset", Vector2.ZERO)

func clear_effects() -> void:
	shake_left = 0.0
	message_left = 0.0
	message.text = ""
	_reset_shake()
	sound.stop()
	for marker in markers:
		if is_instance_valid(marker):
			marker.queue_free()
	markers.clear()
	_update_meters(0.0, false)

func _update_meters(delta: float, animate: bool) -> void:
	hp.show_level(player.health.current_health / maxf(1.0, player.health.max_health), delta, animate)
	dash_bar.show_level(1.0 - player.cooldown_left / maxf(player.movement.dash_cooldown, 0.001), delta, false)
	parry_bar.show_level(1.0 - player.parry_cooldown_left / maxf(player.movement.parry_cooldown, 0.001), delta, false)

func _process(delta: float) -> void:
	var viewport: Vector2 = get_viewport().get_visible_rect().size
	hp_label.text = "Sinh lực %d / %d" % [player.health.current_health, player.health.max_health]
	_update_meters(0.0 if get_tree().paused else delta, not settings.values.reduced_flash)
	ability_row.visible = not settings.values.compact_hud or dash_bar.level < 1.0 or parry_bar.level < 1.0
	dash_label.text = "Lướt" if player.cooldown_left <= 0 else "Lướt · %.1fs" % player.cooldown_left
	parry_label.text = "Gạt" if player.parry_cooldown_left <= 0 else "Gạt · %.1fs" % player.parry_cooldown_left
	cooldown.visible = player.movement.extra_jumps > 0 and player.air_jumps_left == 0
	cooldown.text = "Đã dùng nhảy đôi"
	var equipment := player.equipment as EquipmentTransition
	equipment_label.visible = equipment != null and equipment.use_gameplay_loadout and equipment.state != EquipmentTransition.State.READY
	if equipment_label.visible:
		equipment_label.text = ["", "Đang cất dao và khiên", "Dao và khiên đã cất", "Đang rút dao và khiên"][equipment.state]
	hud.reset_size()
	hud.position = Vector2(24, 24)
	quick_settings.reset_size()
	quick_settings.position = viewport - quick_settings.size - Vector2(24, 24)
	message.size.x = minf(viewport.x - 48, 770)
	message.position = Vector2((viewport.x - message.size.x) * 0.5, viewport.y * 0.26)
	for index in range(markers.size() - 1, -1, -1):
		if not is_instance_valid(markers[index]):
			markers.remove_at(index)
	if get_tree().paused:
		_reset_shake()
		sound.stop()
		return
	message_left = maxf(0.0, message_left - delta)
	message.visible = message_left > 0.0
	shake_left = maxf(0.0, shake_left - delta)
	var strength: float = profile.shake_pixels * shake_left / maxf(profile.shake_seconds, 0.001)
	var offset := Vector2(sin(shake_left * 170), cos(shake_left * 130)).normalized() * strength
	camera.set_meta("shake_offset", offset if not settings.values.reduced_shake else Vector2.ZERO)
