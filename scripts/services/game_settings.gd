extends Node

signal changed
const DEFAULTS: Dictionary = {"sfx_volume": 0.7, "muted": false, "reduced_flash": false, "reduced_shake": false, "text_scale": 1.0}
var values: Dictionary = DEFAULTS.duplicate()
var file_path: String = "user://settings.cfg"
var save_error: Error = OK

func _ready() -> void:
	load_settings()
	apply_audio()

func set_option(key: String, value: Variant, persist: bool = true) -> bool:
	if not DEFAULTS.has(key):
		return false
	if key in ["sfx_volume", "text_scale"]:
		if not (value is float or value is int) or not is_finite(float(value)):
			return false
		value = clampf(float(value), 0.0 if key == "sfx_volume" else 1.0, 1.0 if key == "sfx_volume" else 1.5)
	elif not value is bool:
		return false
	values[key] = value
	apply_audio()
	if persist:
		save_error = save_settings()
	changed.emit()
	return true

func apply_audio() -> void:
	var bus: int = AudioServer.get_bus_index("SFX")
	if bus < 0:
		AudioServer.add_bus()
		bus = AudioServer.bus_count - 1
		AudioServer.set_bus_name(bus, "SFX")
	AudioServer.set_bus_mute(bus, values.muted or values.sfx_volume <= 0.0)
	AudioServer.set_bus_volume_db(bus, linear_to_db(maxf(0.0001, values.sfx_volume)))

func save_settings() -> Error:
	var config := ConfigFile.new()
	config.set_value("settings", "schema_version", 1)
	for key in DEFAULTS:
		config.set_value("settings", key, values[key])
	return config.save(file_path)

func load_settings() -> Error:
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
	apply_audio()
	changed.emit()
	return result
