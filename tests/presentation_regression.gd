extends SceneTree
var failures: int = 0
var settings: Node
var arena: Node2D

func _initialize() -> void:
	call_deferred("_run")

func ticks(count: int) -> void:
	for i in range(count):
		await physics_frame
		await process_frame

func check(ok: bool, label: String) -> void:
	print(("PASS " if ok else "FAIL ") + label)
	if not ok:
		failures += 1

func event_for(health: HealthComponent) -> DamageEvent:
	var event := DamageEvent.new()
	event.source_id = 321
	event.target_id = health.get_instance_id()
	event.attack_instance_id = 1
	event.damage = 20
	event.direction = Vector2.LEFT
	return event

func key(code: Key) -> void:
	var event := InputEventKey.new()
	event.keycode = code
	event.physical_keycode = code
	event.pressed = true
	Input.parse_input_event(event)
	await ticks(1)
	event = InputEventKey.new()
	event.keycode = code
	event.physical_keycode = code
	event.pressed = false
	Input.parse_input_event(event)
	await ticks(1)

func _run() -> void:
	settings = root.get_node("GameSettings")
	settings.file_path = "res://.godot/test-accessibility.cfg"
	settings.values = settings.DEFAULTS.duplicate()
	check(settings.set_option("sfx_volume", 0.3), "volume setting accepted and saved")
	settings.set_option("reduced_flash", true)
	settings.set_option("reduced_shake", true)
	settings.set_option("text_scale", 1.5)
	settings.set_option("music_volume", 0.45)
	settings.set_option("resolution", Vector2i(1600, 900))
	settings.values = settings.DEFAULTS.duplicate()
	check(settings.load_settings() == OK and settings.values.reduced_flash and settings.values.reduced_shake and settings.values.text_scale == 1.5, "settings persist and reload")
	check(settings.values.music_volume == 0.45 and settings.values.resolution == Vector2i(1600, 900), "music and resolution persist")
	check(not settings.set_option("resolution", Vector2i(1, 1), false) and not settings.set_option("window_mode", &"invalid", false), "unsupported display values are rejected")
	settings.set_option("muted", true, false)
	check(AudioServer.is_bus_mute(AudioServer.get_bus_index("Master")), "global mute applies to Master bus")
	settings.set_option("muted", false, false)
	settings.set_option("master_volume", 0.6, false)
	check(is_equal_approx(AudioServer.get_bus_volume_db(AudioServer.get_bus_index("Master")), linear_to_db(0.6)) and is_equal_approx(AudioServer.get_bus_volume_db(AudioServer.get_bus_index("Music")), linear_to_db(0.45)), "master and music use independent buses")
	settings.set_option("sfx_volume", 0, false)
	check(AudioServer.is_bus_mute(AudioServer.get_bus_index("SFX")), "zero volume is silent")
	check(not settings.set_option("unknown", true, false), "unknown key rejected")
	check(not settings.set_option("muted", "yes", false), "wrong value type rejected")
	check(not settings.set_option("sfx_volume", NAN, false), "nonfinite volume rejected")
	settings.set_option("sfx_volume", 100, false)
	check(settings.values.sfx_volume == 1, "volume clamps to valid range")
	var config := ConfigFile.new()
	config.set_value("settings", "schema_version", 999)
	config.save(settings.file_path)
	check(settings.load_settings() == ERR_INVALID_DATA and settings.values == settings.DEFAULTS, "unsupported schema restores defaults")
	settings.set_option("text_scale", 1.5, false)
	settings.file_path = "res://.godot/nonexistent-directory/settings.cfg"
	settings.set_option("muted", true)
	check(settings.save_error != OK and settings.values.muted, "save failure keeps session setting")
	settings.file_path = "res://.godot/test-accessibility.cfg"
	arena = load("res://scenes/levels/sandbox/boss_sandbox.tscn").instantiate()
	root.add_child(arena)
	await ticks(2)
	var menu: CanvasLayer = arena.get_node("SettingsMenu")
	var feedback: CanvasLayer = arena.get_node("Presentation")
	var player: SandboxPlayer = arena.player
	await key(KEY_P)
	check(menu.opened and paused, "P opens settings and pauses gameplay")
	check(menu.resume.text == "Tiếp tục chơi (Esc)", "settings names the destination when opened from gameplay")
	check(root.gui_get_focus_owner() == menu.master_volume, "master volume receives keyboard focus")
	for i in 3:
		await key(KEY_TAB)
	check(root.gui_get_focus_owner() == menu.mute, "Tab navigates without mouse")
	await key(KEY_SPACE)
	check(settings.values.muted == menu.mute.button_pressed, "Space toggles focused checkbox")
	check(menu.panel.get_rect().end.x <= root.get_visible_rect().size.x and menu.panel.position.y >= 0, "150 percent settings panel fits viewport")
	menu.tab_buttons[3].pressed.emit()
	await ticks(2)
	check(menu.pages[3].visible and not menu.pages[0].visible and menu.resolution.item_count > 0, "display tab shows supported choices separately from audio")
	menu.tab_buttons[2].pressed.emit()
	check(menu.pages[2].visible and menu.compact_hud.is_visible_in_tree(), "accessibility tab presents HUD and visual assistance")
	await key(KEY_ESCAPE)
	check(not menu.opened and not paused, "Esc closes menu and resumes")
	arena.set_paused(true)
	menu.open_menu()
	menu.close_menu()
	check(paused, "closing settings preserves preexisting pause")
	arena.set_paused(false)
	settings.set_option("reduced_shake", false, false)
	settings.set_option("reduced_flash", false, false)
	var target_health: HealthComponent = arena.boss.health
	var health_before: float = target_health.current_health
	player.combat.hit_confirmed.emit(event_for(target_health))
	await ticks(2)
	check(target_health.current_health == health_before, "presentation does not apply damage")
	check(feedback.message.text == "Đánh trúng −20" and feedback.markers.size() == 1, "hit event creates text and impact")
	check(arena.get_node("Camera").get_meta("shake_offset", Vector2.ZERO).length() <= feedback.profile.shake_pixels, "camera shake is bounded")
	settings.set_option("reduced_shake", true, false)
	settings.set_option("reduced_flash", true, false)
	await ticks(1)
	check(arena.get_node("Camera").offset == Vector2.ZERO, "reduced shake clears camera offset")
	check(feedback.markers[0].reduced, "reduced flash updates existing impact")
	check(feedback.message.text == "Đánh trúng −20", "reduced effects retain readable combat message")
	await ticks(20)
	check(feedback.markers.is_empty(), "expired impacts are removed")
	player.health.parried.emit(event_for(player.health))
	check(feedback.message.text == "Gạt đòn thành công", "parry has text feedback")
	player.health.receive(event_for(player.health))
	check(feedback.message.text == "Mất máu −20", "damage has distinct text feedback")
	await ticks(1)
	check(is_equal_approx(feedback.hp.level, 0.8) and is_equal_approx(feedback.hp.trail, 0.8), "reduced flash updates health without a damage trail")
	player.respawn()
	check(feedback.message.text.is_empty() and feedback.shake_left == 0, "respawn clears feedback")
	check(feedback.hp.level == 1.0 and feedback.hp.trail == 1.0, "respawn refills health display immediately")
	settings.set_option("reduced_flash", false, false)
	player.health.receive(event_for(player.health))
	await ticks(2)
	check(is_equal_approx(feedback.hp.level, 0.8) and feedback.hp.trail > feedback.hp.level, "damage shows immediate health loss with a trailing fill")
	player.cooldown_left = player.movement.dash_cooldown
	player.parry_cooldown_left = player.movement.parry_cooldown
	settings.set_option("compact_hud", true, false)
	await ticks(2)
	check(feedback.dash_bar.level < 1.0 and feedback.parry_bar.level < 1.0, "energy meters follow both ability cooldowns")
	check(feedback.ability_row.visible, "compact HUD reveals meters while abilities recover")
	player.cooldown_left = 0.0
	player.parry_cooldown_left = 0.0
	await ticks(2)
	check(not feedback.ability_row.visible and feedback.hp.visible, "compact HUD hides ready abilities and keeps health visible")
	settings.set_option("compact_hud", false, false)
	await ticks(2)
	check(feedback.ability_row.visible, "players can keep ability meters visible")
	settings.set_option("text_scale", 1.25, false)
	check(feedback.hp_label.get_theme_font_size("font_size") == 25, "text scale applies to feedback HUD")
	# Persistence failure is visible; settings apply immediately.
	settings.file_path = "res://.godot/nonexistent-directory/settings.cfg"
	settings.set_option("muted", true)
	check(menu.status.text == "Đã áp dụng cho phiên này. Không lưu được cài đặt.", "menu explains failed persistence")
	print("Failures: ", failures)
	arena.queue_free()
	await process_frame
	quit(1 if failures else 0)
