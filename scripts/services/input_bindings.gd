extends Node
signal changed
const ACTIONS: Dictionary = {&"move_left": "Đi sang trái", &"move_right": "Đi sang phải", &"jump": "Nhảy / nhảy đôi", &"dash": "Lướt", &"attack": "Đánh / combo", &"parry": "Gạt / đỡ đòn", &"interact": "Tương tác", &"grab": "Bám", &"climb_up": "Leo lên", &"climb_down": "Leo xuống", &"restart": "Về điểm lưu", &"tutorial": "Chơi lại tutorial", &"laboratory": "Luyện tập tự do", &"traversal_demo": "Vào khu rừng", &"encounter": "Thử giao đấu", &"boss_sandbox": "Thử đánh trùm"}
const RESERVED: Array[int] = [KEY_ESCAPE, KEY_P, KEY_TAB, KEY_ENTER, KEY_KP_ENTER, KEY_BACKSPACE]
var defaults: Dictionary = {}
var bindings: Dictionary = {}
var file_path: String = "user://controls.cfg"
var save_error: Error = OK
var message: String = ""

func _ready() -> void:
	for action in ACTIONS:
		var keys: Array[int] = []
		for event in ProjectSettings.get_setting("input/" + str(action)).events:
			if event is InputEventKey:
				keys.append(int(event.physical_keycode if event.physical_keycode else event.keycode))
		while keys.size() < 2:
			keys.append(0)
		defaults[action] = keys
	bindings = defaults.duplicate(true)
	if DisplayServer.get_name() != "headless" and not OS.has_feature("export_qa"):
		load_bindings()

func label(action: StringName, slot: int = 0) -> String:
	var code: int = bindings[action][slot]
	return OS.get_keycode_string(code) if code else "Unassigned"

func rebind(action: StringName, slot: int, code: int, persist: bool = true) -> bool:
	message = ""
	if not ACTIONS.has(action) or slot < 0 or slot > 1 or code < 0 or (slot == 0 and code == 0) or code in RESERVED or (code != 0 and OS.get_keycode_string(code).is_empty()):
		message = "Phím này không dùng được. P, Esc, Tab, Enter và Backspace đã được dành riêng."
		return false
	for other in bindings:
		for index in range(2):
			if code != 0 and bindings[other][index] == code and (other != action or index != slot):
				message = "Phím đã được gán cho thao tác %s. Hãy chọn phím khác." % ACTIONS[other]
				return false
	bindings[action][slot] = code
	_apply()
	if persist:
		save_error = save_bindings()
	changed.emit()
	return true

func _apply() -> void:
	for action in ACTIONS:
		for event in InputMap.action_get_events(action):
			if event is InputEventKey:
				InputMap.action_erase_event(action, event)
		for code in bindings[action]:
			if code:
				var event := InputEventKey.new()
				event.physical_keycode = code
				InputMap.action_add_event(action, event)
		Input.action_release(action)

func hint(text: String) -> String:
	var aliases: Dictionary = {"A": &"move_left", "D": &"move_right", "Space": &"jump", "SPACE": &"jump", "Shift": &"dash", "SHIFT": &"dash", "J": &"attack", "K": &"parry", "E": &"interact", "C": &"grab", "W": &"climb_up", "S": &"climb_down", "R": &"restart", "N": &"tutorial", "L": &"laboratory", "T": &"traversal_demo", "F": &"encounter", "B": &"boss_sandbox"}
	var pattern := RegEx.new()
	pattern.compile("\\b(A|D|Space|SPACE|Shift|SHIFT|J|K|E|C|W|S|R|N|L|T|F|B)\\b")
	var matches: Array[RegExMatch] = pattern.search_all(text)
	for i in range(matches.size() - 1, -1, -1):
		var found: RegExMatch = matches[i]
		text = text.substr(0, found.get_start()) + label(aliases[found.get_string()]) + text.substr(found.get_end())
	return text

func track_label(control: Control) -> void:
	var source: String = control.get("text")
	control.set("text", hint(source))
	var refresh: Callable = func() -> void:
		if is_instance_valid(control):
			control.set("text", hint(source))
	changed.connect(refresh)
	control.tree_exiting.connect(func() -> void: changed.disconnect(refresh), CONNECT_ONE_SHOT)

func reset_defaults(persist: bool = true) -> void:
	bindings = defaults.duplicate(true)
	_apply()
	if persist:
		save_error = save_bindings()
	changed.emit()

func save_bindings() -> Error:
	var config := ConfigFile.new()
	config.set_value("controls", "schema", 1)
	for action in ACTIONS:
		config.set_value("controls", str(action), bindings[action])
	var result: Error = config.save(file_path + ".tmp")
	if result == OK:
		result = DirAccess.rename_absolute(file_path + ".tmp", file_path)
	return result

func load_bindings() -> Error:
	var config := ConfigFile.new()
	var result: Error = config.load(file_path)
	if result != OK:
		return result
	if config.get_value("controls", "schema", 0) != 1:
		return ERR_INVALID_DATA
	var candidate: Dictionary = {}
	var used: Dictionary = {}
	for action in ACTIONS:
		var keys: Variant = config.get_value("controls", str(action), defaults[action])
		if not keys is Array or keys.size() != 2:
			return ERR_INVALID_DATA
		for i in range(2):
			var code: Variant = keys[i]
			if not code is int or code < 0 or (i == 0 and code == 0) or code in RESERVED or (code != 0 and (used.has(code) or OS.get_keycode_string(code).is_empty())):
				return ERR_INVALID_DATA
			if code:
				used[code] = true
		candidate[action] = keys.duplicate()
	bindings = candidate
	_apply()
	changed.emit()
	return OK
