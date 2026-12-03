extends Node

signal changed

const WINDOW_MODES := [&"windowed", &"fullscreen"]
const RESOLUTIONS := [
	Vector2i(640, 360), Vector2i(854, 480), Vector2i(960, 540), Vector2i(1280, 720),
	Vector2i(1600, 900), Vector2i(1920, 1080), Vector2i(2560, 1440), Vector2i(3840, 2160),
]
const DEFAULTS: Dictionary = {
	"master_volume": 1.0, "music_volume": 0.8, "sfx_volume": 0.7, "muted": false,
	"reduced_flash": false, "reduced_shake": false, "text_scale": 1.0, "compact_hud": true,
	"window_mode": &"windowed", "resolution": Vector2i(1280, 720),
}
var values: Dictionary = DEFAULTS.duplicate()
var file_path: String = "user://settings.cfg"
var save_error: Error = OK
var loading := false

func _ready() -> void:
	load_settings()

func set_option(key: String, value: Variant, persist: bool = true) -> bool:
	if not DEFAULTS.has(key):
		return false
	if key in ["master_volume", "music_volume", "sfx_volume", "text_scale"]:
		if not (value is float or value is int) or not is_finite(float(value)):
			return false
		var is_scale := key == "text_scale"
		value = clampf(float(value), 1.0 if is_scale else 0.0, 1.5 if is_scale else 1.0)
	elif key == "window_mode":
		if value not in WINDOW_MODES:
			return false
	elif key == "resolution":
		if not value is Vector2i or value not in RESOLUTIONS:
			return false
	elif not value is bool:
		return false
	var display_changed: bool = key in ["window_mode", "resolution"] and values[key] != value
	values[key] = value
	if loading:
		return true
	if key in ["master_volume", "music_volume", "sfx_volume", "muted"]:
		apply_audio()
	if display_changed:
		apply_display()
	if persist:
		save_error = save_settings()
	changed.emit()
	return true

func apply_audio() -> void:
	_apply_bus("Master", values.master_volume, values.muted)
	_apply_bus("Music", values.music_volume)
	_apply_bus("SFX", values.sfx_volume)

func _apply_bus(bus_name: StringName, volume: float, muted: bool = false) -> void:
	var bus := AudioServer.get_bus_index(bus_name)
	if bus < 0:
		AudioServer.add_bus()
		bus = AudioServer.bus_count - 1
		AudioServer.set_bus_name(bus, bus_name)
	AudioServer.set_bus_mute(bus, muted or volume <= 0.0)
	AudioServer.set_bus_volume_db(bus, linear_to_db(maxf(0.0001, volume)))

func display_is_available() -> bool:
	return DisplayServer.get_name() != "headless" and not get_tree().root.is_embedded()

func supported_resolutions() -> Array[Vector2i]:
	var supported: Array[Vector2i] = []
	if not display_is_available():
		supported.assign(RESOLUTIONS)
		return supported
	var usable := DisplayServer.screen_get_usable_rect(get_tree().root.current_screen)
	var limit := usable.size - Vector2i(24, 64)
	for candidate in RESOLUTIONS:
		if candidate.x <= limit.x and candidate.y <= limit.y:
			supported.append(candidate)
	return supported

func apply_display() -> void:
	if not display_is_available():
		return
	var window := get_tree().root
	if values.window_mode == &"fullscreen":
		window.mode = Window.MODE_FULLSCREEN
		return
	window.mode = Window.MODE_WINDOWED
	var supported := supported_resolutions()
	if supported.is_empty():
		return
	var requested: Vector2i = values.resolution
	var target: Vector2i = supported.back() if requested not in supported else requested
	var area := DisplayServer.screen_get_usable_rect(window.current_screen)
	window.size = target
	window.position = area.position + (area.size - target) / 2

func save_settings() -> Error:
	var config := ConfigFile.new()
	config.set_value("settings", "schema_version", 1)
	for key in DEFAULTS:
		config.set_value("settings", key, values[key])
	return config.save(file_path)

func load_settings() -> Error:
	loading = true
	values = DEFAULTS.duplicate()
	var config := ConfigFile.new()
	var result: Error = config.load(file_path)
	if result == OK:
		if config.get_value("settings", "schema_version", 0) != 1:
			result = ERR_INVALID_DATA
		else:
			for key in DEFAULTS:
				if not set_option(key, config.get_value("settings", key, DEFAULTS[key]), false):
					result = ERR_INVALID_DATA
			if result != OK:
				values = DEFAULTS.duplicate()
	loading = false
	apply_audio()
	apply_display.call_deferred()
	changed.emit()
	return result
