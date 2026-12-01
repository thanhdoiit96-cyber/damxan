class_name TutorialProgress
extends Node

signal lesson_changed(index: int)
signal tutorial_completed
@export var flow: TutorialFlow
var lesson_index: int = 0
var completed: bool = false
var furthest_lesson_index: int = 0
var completed_ids: Array[StringName] = []
var proofs: Dictionary = {}
var checkpoint_id: StringName = &"entry"
var checkpoint_lesson: int = 0
var checkpoint_proofs: Dictionary = {}

func lesson() -> TutorialLesson:
	return flow.lessons[mini(lesson_index, flow.lessons.size() - 1)]

func record_event(kind: StringName) -> void:
	if not completed and not get_tree().paused:
		proofs[kind] = true

func evaluate(context: Dictionary) -> bool:
	if completed or get_tree().paused or not bool(context.get("alive", false)):
		return false
	var current: TutorialLesson = lesson()
	for required in current.required_events:
		if not proofs.has(required):
			return false
	if current.reach_x >= 0 and (float(context.get("player_x", -INF)) < current.reach_x or not bool(context.get("grounded", false))):
		return false
	if current.condition_key != &"" and not bool(context.get(current.condition_key, false)):
		return false
	if not completed_ids.has(current.id):
		completed_ids.append(current.id)
	proofs.clear()
	checkpoint_proofs.clear()
	if lesson_index + 1 >= flow.lessons.size():
		completed = true
		tutorial_completed.emit()
	else:
		lesson_index += 1
		furthest_lesson_index = maxi(furthest_lesson_index, lesson_index)
		checkpoint_lesson = lesson_index
		lesson_changed.emit(lesson_index)
	return true

func capture_checkpoint(id: StringName) -> void:
	checkpoint_id = id
	checkpoint_lesson = lesson_index
	checkpoint_proofs = proofs.duplicate()

func retry_current() -> void:
	proofs = checkpoint_proofs.duplicate() if checkpoint_lesson == lesson_index else {}

func can_visit(index: int) -> bool:
	return index >= 0 and index < flow.lessons.size() and index <= furthest_lesson_index

func visit(index: int) -> bool:
	if not can_visit(index):
		return false
	lesson_index = index
	completed = false
	proofs.clear()
	checkpoint_proofs.clear()
	checkpoint_lesson = index
	checkpoint_id = lesson().checkpoint_id
	lesson_changed.emit(index)
	return true
