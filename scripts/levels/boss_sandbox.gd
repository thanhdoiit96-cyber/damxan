extends Node2D

@onready var player: SandboxPlayer = $Player
@onready var boss: SandboxBoss = $SandboxBoss
@onready var tone: AudioStreamPlayer = $Cue
var fight_started: bool = false
var pause_menu: CanvasLayer

func _ready() -> void:
	pause_menu = preload("res://scripts/ui/pause_menu.gd").new()
	pause_menu.name = "PauseMenu"
	add_child(pause_menu)
	get_node("/root/InputBindings").track_label($HUD/Controls)
	get_node("/root/RunSession").unlock_scene(&"boss")
	if get_node("/root/RunSession").pending_destination == &"scene/boss":
		get_node("/root/RunSession").pending_destination = &""
	player.respawned.connect(_reset_boss)
	boss.telegraph_started.connect(_cue)
	# Original procedural placeholder tone, no third-party or cultural source.
	var bytes := PackedByteArray()
	bytes.resize(4410)
	for sample in range(2205):
		var envelope: float = sin(PI * sample / 2205.0)
		bytes.encode_s16(sample * 2, int(3000 * envelope * sin(TAU * 660 * sample / 22050.0)))
	var wave := AudioStreamWAV.new()
	wave.format = AudioStreamWAV.FORMAT_16_BITS
	wave.mix_rate = 22050
	wave.data = bytes
	tone.stream = wave
	if AudioServer.get_bus_index("SFX") < 0:
		AudioServer.add_bus()
		AudioServer.set_bus_name(AudioServer.bus_count - 1, "SFX")
	tone.bus = "SFX"

func _cue(_pattern_name: String) -> void:
	if DisplayServer.get_name() != "headless":
		tone.play()

func start_fight() -> void:
	fight_started = true
	boss.start()

func _reset_boss() -> void:
	tone.stop()
	boss.reset()
	if fight_started:
		boss.start()

func retry() -> void:
	player.respawn()

func set_paused(value: bool) -> void:
	if not value and $FailureMenu.opened:
		return
	player.clear_input_buffer()
	if value:
		boss.interrupt_for_pause()
		tone.stop()
	get_tree().paused = value
	$HUD/Pause.hide()

func _process(_delta: float) -> void:
	$HUD/Health.value = boss.health.current_health
	$HUD/Health.max_value = boss.health.max_health
	$HUD/Title.text = "%s | PHASE %d | HP %d / %d" % [boss.config.display_name, boss.phase_number, boss.health.current_health, boss.health.max_health]
	$HUD/Status.text = "PLAYER HP %d | %s | B: movement | R: retry | Esc: pause" % [player.health.current_health, SandboxPlayer.State.keys()[player.state]]
	$HUD/Status.text = get_node("/root/InputBindings").hint($HUD/Status.text)
	var cue: String = "TUTORIAL | E: start | Watch wind-up, K to parry, J to counter"
	if fight_started:
		cue = "%s | %s" % [boss.pattern.label, SandboxBoss.State.keys()[boss.state]]
		if boss.state == SandboxBoss.State.STAGGER or boss.state == SandboxBoss.State.RECOVER:
			cue += " | COUNTER WINDOW: J"
	if boss.state == SandboxBoss.State.TRANSITION:
		cue = "PHASE 2 - transition, no damage"
	elif boss.state == SandboxBoss.State.DEAD:
		cue = "BOSS DEFEATED | R: replay | B: movement"
	elif player.health.current_health <= 0:
		cue = "DEFEATED | R: retry from checkpoint"
	elif player.combat.queued:
		cue = "NEXT HIT QUEUED"
	elif player.combat.combo_window_open():
		cue = "PRESS J NOW TO CHAIN"
	$HUD/CombatCue.text = cue

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.echo:
		return
	if event.is_action_pressed("pause"):
		pause_menu.open_menu()
	elif not get_tree().paused:
		if event.is_action_pressed("boss_sandbox"):
			get_tree().change_scene_to_file("res://scenes/levels/sandbox/movement_sandbox.tscn")
		elif event.is_action_pressed("restart"):
			retry()
		elif event.is_action_pressed("interact"):
			start_fight()

func store_recovery_state() -> void:
	pass

func recovery_options() -> Array[Dictionary]:
	return get_node("/root/RunSession").options()

func retry_from_failure() -> void:
	retry()

func recover_to(destination: StringName) -> bool:
	var session: Node = get_node("/root/RunSession")
	if not session.is_allowed(destination):
		return false
	if destination == &"scene/boss":
		fight_started = false
		retry()
		return true
	return session.open_destination(destination)
