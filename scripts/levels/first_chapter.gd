extends "res://scripts/levels/guided_tutorial.gd"

const STORY := preload("res://scripts/ui/story_sequence.gd")
const VILLAGE := preload("res://assets/ui/dam-san-longhouse-village.png")
const SHIELD := preload("res://data/enemies/trail_shield.tres")
const ARCHER := preload("res://data/enemies/trail_archer.tres")
const OPENING := [
	["Người kể", "Sáng ấy, dưới hiên nhà dài, người đan gùi, người sửa soạn ra rẫy. Đăm Săn còn nghe tiếng gọi từ đầu cầu thang."],
	["Hơ Bhị", "Đăm Săn, qua bãi tập rồi ra đường rẫy nhé. Hơ Nhị còn ở đầu buôn."],
	["Đăm Săn", "Tôi đi một lát rồi về."],
]
const TO_THE_GROVE := [
	["Người đưa tin", "Mtao Grư đã đưa Hơ Nhị đi. Người trong buôn thấy họ rẽ xuống suối."],
	["Hơ Bhị", "Chỗ bờ đất có dấu Hơ Nhị để lại. Nhìn lên vách, sẽ thấy lối qua."],
]
const ENDING := [
	["Người kể", "Bên kia vách, dấu chỉ đường vẫn còn. Đường xuống suối đã mở."],
	["Đăm Săn", "Từ đây, tôi sẽ lần theo dấu đến buôn Mtao Grư."],
]

var story: STORY
var stream_button: Button

func _ready() -> void:
	var returning: bool = not get_node("/root/RunSession").tutorial_state.is_empty()
	super._ready()
	story = STORY.new()
	story.name = "StorySequence"
	add_child(story)
	story.finished.connect(_resume_after_story)
	stream_button = Button.new()
	stream_button.text = "Tiếp tục · Theo dấu bên suối"
	stream_button.pressed.connect(_open_stream)
	var actions := replay_button.get_parent()
	actions.add_child(stream_button)
	actions.move_child(stream_button, replay_button.get_index())
	UI.primary(stream_button)
	UI.hover_feedback(stream_button)
	if progress.completed:
		stream_button.grab_focus()
	if not returning:
		_show_story("Buôn bên sườn đồi", OPENING, VILLAGE)

func _physics_process(delta: float) -> void:
	var previous: StringName = progress.lesson().id
	super._physics_process(delta)
	if story != null and previous == &"encounter" and progress.lesson().id == &"traversal":
		_show_story("Dấu bên bờ suối", TO_THE_GROVE)

func _apply_lesson() -> void:
	partner.config = ARCHER if progress.lesson().id == &"encounter" else SHIELD
	super._apply_lesson()

func _completed() -> void:
	super._completed()
	if story != null:
		completion_panel.hide()
		_show_story("Đường tới buôn Mtao Grư", ENDING, null, "Xem kết quả")

func _show_story(caption: String, dialogue: Array, art: Texture2D = null, final_action: String = "Vào màn chơi") -> void:
	set_paused(true)
	story.play(caption, dialogue, art, final_action)

func _resume_after_story() -> void:
	set_paused(false)
	if progress.completed:
		completion_panel.show()
		stream_button.grab_focus()

func _open_stream() -> void:
	store_recovery_state()
	if not get_node("/root/RunSession").open_stream():
		stream_button.text = "Thử mở lại đường xuống suối"
