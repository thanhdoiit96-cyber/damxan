extends Node

const SCENES: Dictionary = {&"tutorial": "res://scenes/levels/tutorial/guided_tutorial.tscn", &"laboratory": "res://scenes/levels/sandbox/movement_sandbox.tscn", &"boss": "res://scenes/levels/sandbox/boss_sandbox.tscn"}
const STREAM_TRAIL := "res://scenes/levels/campaign/stream_trail.tscn"
const STREAM_CHECKPOINTS := [&"entry", &"watch", &"ledge", &"outlook"]
var unlocked_scenes: Dictionary = {&"tutorial": true}
var unlocked_lab_sections: Dictionary = {&"entry": true}
var tutorial_state: Dictionary = {}
var stream_state: Dictionary = {}
var pending_destination: StringName = &""
var file_path: String = "user://progress-v1.json"
var persistence_enabled: bool = DisplayServer.get_name() != "headless" and not OS.has_feature("export_qa")
var save_error: Error = OK
var primary_valid: bool = false
var writes_allowed: bool = true
var last_payload: String = ""
var notice: Label

func _ready() -> void:
	if persistence_enabled:
		var result: Error = load_progress()
		var layer := CanvasLayer.new()
		layer.layer = 60
		add_child(layer)
		notice = Label.new()
		notice.text = ""
		notice.position = Vector2(24, 180)
		layer.add_child(notice)
		if result != OK and result != ERR_FILE_NOT_FOUND:
			notice.text = "Progress could not be loaded. Using a safe start."
		elif not primary_valid and FileAccess.file_exists(file_path + ".bak"):
			notice.text = "Progress recovered from backup."

func persist() -> Error:
	if not persistence_enabled:
		return OK
	if not writes_allowed:
		return _save_failed(ERR_UNAVAILABLE)
	var payload: String = JSON.stringify({"schema": 1, "tutorial": tutorial_state, "scenes": unlocked_scenes.keys(), "lab": unlocked_lab_sections.keys(), "stream": stream_state})
	if payload == last_payload:
		return OK
	var file := FileAccess.open(file_path + ".tmp", FileAccess.WRITE)
	if file == null:
		return _save_failed(FileAccess.get_open_error())
	file.store_string(payload)
	file.flush()
	var result: Error = file.get_error()
	file.close()
	if result != OK:
		return _save_failed(result)
	if primary_valid and FileAccess.file_exists(file_path):
		result = DirAccess.copy_absolute(file_path, file_path + ".bak")
		if result != OK:
			return _save_failed(result)
	result = DirAccess.rename_absolute(file_path + ".tmp", file_path)
	if result != OK:
		return _save_failed(result)
	primary_valid = true
	last_payload = payload
	save_error = OK
	if notice != null:
		notice.text = ""
	return OK

func _save_failed(error: Error) -> Error:
	save_error = error
	if notice != null:
		notice.text = "Progress not saved. You can continue this session."
	return error

func load_progress() -> Error:
	primary_valid = false
	last_payload = ""
	writes_allowed = true
	tutorial_state = {}
	stream_state = {}
	unlocked_scenes = {&"tutorial": true}
	unlocked_lab_sections = {&"entry": true}
	for path in [file_path, file_path + ".bak"]:
		if not FileAccess.file_exists(path):
			continue
		var file := FileAccess.open(path, FileAccess.READ)
		if file == null or file.get_length() > 262144:
			continue
		var json := JSON.new()
		if json.parse(file.get_as_text()) != OK or not json.data is Dictionary:
			continue
		if json.data.get("schema", 0) != 1:
			# Never overwrite a save produced by a newer application.
			var schema: Variant = json.data.get("schema", 0)
			if (schema is float or schema is int) and schema > 1:
				writes_allowed = false
				return ERR_UNAVAILABLE
			continue
		var clean: Dictionary = validate_save(json.data)
		if clean.is_empty():
			continue
		tutorial_state = clean.tutorial
		stream_state = clean.stream
		unlocked_scenes = clean.scenes
		unlocked_lab_sections = clean.lab
		primary_valid = path == file_path
		return OK
	return ERR_INVALID_DATA if FileAccess.file_exists(file_path) or FileAccess.file_exists(file_path + ".bak") else ERR_FILE_NOT_FOUND

func validate_save(raw: Dictionary) -> Dictionary:
	if not raw.get("tutorial") is Dictionary or not raw.get("scenes") is Array or not raw.get("lab") is Array:
		return {}
	var clean: Dictionary = {"tutorial": {}, "scenes": {&"tutorial": true}, "lab": {&"entry": true}, "stream": {}}
	for id in raw.scenes:
		if id is String and SCENES.has(StringName(id)):
			clean.scenes[StringName(id)] = true
	for id in raw.lab:
		if id in ["entry", "practice", "encounter", "grove"]:
			clean.lab[StringName(id)] = true
	var saved: Dictionary = raw.tutorial
	if saved.is_empty():
		return clean
	var flow: Resource = load("res://data/tutorial/grove_tutorial.tres")
	if saved.get("flow_id") != str(flow.id):
		return clean
	for key in ["lesson", "furthest"]:
		var value: Variant = saved.get(key)
		if not (value is float or value is int) or not is_finite(float(value)) or float(value) != floor(float(value)) or value < 0 or value >= flow.lessons.size():
			return {}
	if saved.lesson > saved.furthest or not saved.get("completed_ids") is Array or not saved.get("sections") is Dictionary:
		return {}
	var result: Dictionary = {"flow_id": flow.id, "lesson": int(saved.lesson), "furthest": int(saved.furthest), "completed_ids": [], "sections": {}}
	for i in range(int(saved.furthest) + 1):
		var lesson: Resource = flow.lessons[i]
		if str(lesson.id) in saved.completed_ids:
			result.completed_ids.append(lesson.id)
		var section: Variant = saved.sections.get(str(lesson.id), {})
		if not section is Dictionary:
			continue
		var checkpoint: StringName = StringName(str(section.get("checkpoint", lesson.checkpoint_id)))
		var valid: bool = checkpoint == lesson.checkpoint_id or (lesson.id == &"traversal" and checkpoint in [&"grove_rest", &"canopy_rest"])
		var proofs: Dictionary = {}
		if valid and section.get("proofs") is Dictionary:
			for event in lesson.required_events:
				if event != &"boss_started" and section.proofs.get(str(event)) == true:
					proofs[event] = true
		result.sections[lesson.id] = {"checkpoint": checkpoint if valid else lesson.checkpoint_id, "proofs": proofs}
	clean.tutorial = result
	if result.completed_ids.size() == flow.lessons.size() and raw.get("stream") is Dictionary:
		var checkpoint := StringName(str(raw.stream.get("checkpoint", "")))
		if checkpoint in STREAM_CHECKPOINTS:
			clean.stream = {"checkpoint": checkpoint}
	return clean

func unlock_scene(id: StringName) -> void:
	if SCENES.has(id):
		unlocked_scenes[id] = true
		persist()

func unlock_lab(id: StringName) -> void:
	if id in [&"entry", &"practice", &"encounter", &"grove"]:
		unlocked_lab_sections[id] = true
		persist()

func new_tutorial() -> void:
	tutorial_state.clear()
	stream_state.clear()
	pending_destination = &""
	persist()

func can_open_stream() -> bool:
	var flow := preload("res://data/tutorial/grove_tutorial.tres")
	return tutorial_state.get("flow_id") == flow.id and tutorial_state.get("completed_ids", []).size() == flow.lessons.size()

func store_stream_checkpoint(id: StringName) -> void:
	if can_open_stream() and id in STREAM_CHECKPOINTS:
		stream_state = {"checkpoint": id}
		persist()

func open_stream() -> bool:
	if not can_open_stream() or get_tree().change_scene_to_file(STREAM_TRAIL) != OK:
		return false
	pending_destination = &""
	get_tree().paused = false
	return true

func options() -> Array[Dictionary]:
	var entries: Array[Dictionary] = []
	var flow: Resource = load("res://data/tutorial/grove_tutorial.tres")
	var highest: int = clampi(int(tutorial_state.get("furthest", 0)), 0, flow.lessons.size() - 1) if tutorial_state.get("flow_id", flow.id) == flow.id else 0
	for index in range(flow.lessons.size()):
		var lesson: Resource = flow.lessons[index]
		entries.append({"id": StringName("lesson/" + str(lesson.id)), "title": "%02d - %s" % [index + 1, lesson.title], "unlocked": index <= highest})
	for id in [&"entry", &"practice", &"encounter", &"grove"]:
		var names: Dictionary = {&"entry": "Laboratory - entrance", &"practice": "Laboratory - practice court", &"encounter": "Laboratory - two enemies", &"grove": "Laboratory - Traversal Grove"}
		entries.append({"id": StringName("lab/" + str(id)), "title": names[id], "unlocked": unlocked_scenes.has(&"laboratory") and unlocked_lab_sections.has(id)})
	entries.append({"id": &"scene/boss", "title": "Standalone tutorial boss", "unlocked": unlocked_scenes.has(&"boss")})
	return entries

func is_allowed(destination: StringName) -> bool:
	for entry in options():
		if entry.id == destination:
			return entry.unlocked
	return false

func open_destination(destination: StringName) -> bool:
	if not is_allowed(destination):
		return false
	var scene_id: StringName = &"tutorial" if str(destination).begins_with("lesson/") else (&"laboratory" if str(destination).begins_with("lab/") else &"boss")
	var previous: StringName = pending_destination
	pending_destination = destination
	var result: Error = get_tree().change_scene_to_file(SCENES[scene_id])
	if result != OK:
		pending_destination = previous
		return false
	get_tree().paused = false
	return true
