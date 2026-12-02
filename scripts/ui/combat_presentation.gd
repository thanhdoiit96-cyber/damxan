extends CanvasLayer

@onready var settings: Node = get_node("/root/GameSettings")

@export var player: SandboxPlayer
@export var camera: Camera2D
@export var profile: FeedbackProfile
var message: Label
var hud_background: ColorRect
var hp_label: Label
var hp: ProgressBar
var dash_bar: ProgressBar
var parry_bar: ProgressBar
var cooldown: Label
var message_left: float = 0.0
var shake_left: float = 0.0
var markers: Array[Control] = []
var sound: AudioStreamPlayer
var waves: Dictionary = {}

func _ready() -> void:
	layer = 10
	process_mode = Node.PROCESS_MODE_ALWAYS
	hud_background = ColorRect.new()
	hud_background.color = Color(0.04, 0.08, 0.11, 0.9)
	hud_background.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(hud_background)
	message = Label.new()
	message.position = Vector2(40, 280)
	add_child(message)
	hp_label = Label.new()
	add_child(hp_label)
	hp = ProgressBar.new()
	hp.show_percentage = false
	hp.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(hp)
	_style_bar(hp, Color("78bb95"))
	dash_bar = ProgressBar.new()
	parry_bar = ProgressBar.new()
	for bar in [dash_bar, parry_bar]:
		bar.show_percentage = false
		bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
		bar.size = Vector2(180, 22)
		add_child(bar)
	_style_bar(dash_bar, Color("d9b568"))
	_style_bar(parry_bar, Color("7bc6d6"))
	cooldown = Label.new()
	add_child(cooldown)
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

func _style_bar(bar: ProgressBar, color: Color) -> void:
	var background := StyleBoxFlat.new()
	background.bg_color = Color("142a35")
	var fill := StyleBoxFlat.new()
	fill.bg_color = color
	bar.add_theme_stylebox_override("background", background)
	bar.add_theme_stylebox_override("fill", fill)

func _movement_hint(kind: StringName) -> void:
	if kind == &"mantle_blocked":
		message.text = "NOT ENOUGH ROOM TO CLIMB UP"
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
	message.text = kind + (" -%.1f" % amount if kind == "BLOCK" else (" -%d" % amount if kind != "PARRY" else " SUCCESS"))
	message.visible = true
	message_left = profile.message_seconds
	if not settings.values.reduced_shake:
		shake_left = profile.shake_seconds
	var target: Object = instance_from_id(event.target_id)
	if target is Node and target.get_parent() is Node2D:
		var marker: Control = preload("res://scripts/ui/impact_marker.gd").new()
		marker.position = target.get_parent().get_global_transform_with_canvas().origin + Vector2(0, -32)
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
	for label in [message, hp_label, cooldown]:
		if label != null:
			label.add_theme_font_size_override("font_size", size)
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

func _process(delta: float) -> void:
	var height: float = get_viewport().get_visible_rect().size.y
	hud_background.position = Vector2(0, height - 172)
	hud_background.size = Vector2(get_viewport().get_visible_rect().size.x, 172)
	hp_label.position = Vector2(40, height - 140)
	hp_label.text = "HP %d / %d" % [player.health.current_health, player.health.max_health]
	hp.position = Vector2(40, height - 92)
	hp.size = Vector2(260, 22)
	hp.max_value = player.health.max_health
	hp.value = player.health.current_health
	dash_bar.position = Vector2(340, height - 92)
	parry_bar.position = Vector2(550, height - 92)
	dash_bar.value = 100 * (1 - clampf(player.cooldown_left / maxf(player.movement.dash_cooldown, 0.001), 0, 1))
	parry_bar.value = 100 * (1 - clampf(player.parry_cooldown_left / maxf(player.movement.parry_cooldown, 0.001), 0, 1))
	cooldown.position = Vector2(340, height - 140)
	cooldown.text = "DASH %s | PARRY %s | P: settings | AIR %d" % ["READY" if player.cooldown_left <= 0 else "%.1fs" % player.cooldown_left, "READY" if player.parry_cooldown_left <= 0 else "%.1fs" % player.parry_cooldown_left, player.air_jumps_left]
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
