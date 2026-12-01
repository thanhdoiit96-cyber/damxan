extends "res://scripts/player/trail_body_rig.gd"
## Experimental connected source, isolated until visual review passes.
const SKIN = preload("res://scripts/player/trail_connected_skin.gd")
var skin: RefCounted

func _ready() -> void:
	super._ready()
	skin = SKIN.new()
	var source := ImageTexture.create_from_image(Image.load_from_file("res://assets/sprites/trail_01/body-connected-v01.png"))
	var registration: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/player/trail_01/connected-skin-v01.json"))
	skin.setup(source, registration)

func shoulder_socket(far: bool) -> Vector2:
	return Vector2(-3 if far else 4, -58) + body_offset

func _draw() -> void:
	if skin == null or not joints_initialized:
		return
	var contacts: Array[Vector2] = hand_targets()
	var targets: Dictionary = {
		"body": [Vector2(0, -38) + body_offset, Vector2(0, -58) + body_offset],
		"head": [Vector2(0, -58) + body_offset, Vector2(0.7, -68) + body_offset]
	}
	for i in range(2):
		var side: String = "far" if i == 0 else "near"
		var arm: int = 1 if i == 0 else 0
		var pose: Dictionary = hand_pose(arm, contacts[arm])
		targets[side + "_upper"] = [shoulder_socket(i == 0), elbows[arm]]
		targets[side + "_fore"] = [elbows[arm], pose.wrist]
		targets[side + "_hand"] = [pose.wrist, contacts[arm]]
		targets[side + "_thigh"] = [hip_socket(i == 0), knees[i]]
		targets[side + "_shin"] = [knees[i], feet[i]]
		targets[side + "_foot"] = [feet[i], feet[i] + Vector2(6, 4)]
	skin.update(targets)
	if attachment_weight() >= 0.5:
		for item in equipment.item_ids():
			_draw_item(item, item_position(item), attachment_weight())
	draw_mesh(skin.mesh, skin.texture)
	if attachment_weight() < 0.5:
		for item in equipment.item_ids():
			_draw_item(item, item_position(item), attachment_weight())
