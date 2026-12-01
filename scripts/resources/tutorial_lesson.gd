class_name TutorialLesson
extends Resource

@export var id: StringName
@export var title: String
@export_multiline var hint: String
@export var required_events: Array[StringName] = []
@export var reach_x: float = -1.0
@export var condition_key: StringName = &""
@export var checkpoint_title: String
@export var checkpoint_id: StringName
@export var checkpoint_position: Vector2
@export var gate_x: float = -1.0
@export var floor_y: float = 900.0
