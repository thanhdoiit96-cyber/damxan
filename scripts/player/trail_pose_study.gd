extends Node2D
## Isolated authored-pose study. No gameplay, equipment FSM or old IK gait dependency.
var mode: StringName = &"stand"
var phase: float = 0
var speed: float = 1
var playing: bool = true
var show_guides: bool = false
var parts: Dictionary = {}
var registration: Dictionary = {}
var bones: Dictionary = {}
var segment_length: float = 19
var atlas: Texture2D
const FOOT = preload("res://scripts/player/trail_foot_articulation.gd")
const HEAD_WIDTH: float = 13.9
const HAND_SCALE: float = 1.10
var foot_poses: Dictionary = {}
var foot_meshes: Dictionary = {"near":ArrayMesh.new(),"far":ArrayMesh.new()}
const KEYS: Array[Vector2] = [Vector2(11,-4), Vector2(7,-4), Vector2(0,-4), Vector2(-7,-4), Vector2(-11,-4), Vector2(-7,-6), Vector2(2,-8), Vector2(9,-6)]

func _ready() -> void:
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	atlas = load("res://assets/sprites/trail_01/body-layered-v02.png") as Texture2D
	registration = JSON.parse_string(FileAccess.get_file_as_string("res://data/player/trail_01/layered-registration-v02.json"))
	for id in registration.parts:
		var data: Dictionary = registration.parts[id]
		var texture := AtlasTexture.new()
		texture.atlas = atlas
		texture.region = Rect2(data.region[0],data.region[1],data.region[2],data.region[3])
		texture.filter_clip = true
		parts[id] = texture
	var torso_data: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/player/trail_01/torso-clean-registration-v01.json"))
	var torso := AtlasTexture.new()
	torso.atlas = load("res://"+str(torso_data.source)) as Texture2D
	torso.region = Rect2(torso_data.region[0],torso_data.region[1],torso_data.region[2],torso_data.region[3])
	torso.filter_clip = true
	parts["torso"] = torso
	_update_pose()

func _process(delta: float) -> void:
	if playing and mode == &"walk":
		phase = fposmod(phase + delta * speed / 0.9, 1)
	_update_pose()
	queue_redraw()

func _vec(data: Array) -> Vector2:
	return Vector2(data[0],data[1])

func _foot_path(t: float) -> Vector2:
	var frame: float = fposmod(t,1) * 8
	var i: int = int(frame)
	var value: Vector2 = KEYS[i].cubic_interpolate(KEYS[(i+1)%8],KEYS[(i+7)%8],KEYS[(i+2)%8],frame-i)
	# A separate sine-squared clearance keeps zero vertical velocity at contact/lift-off.
	value.y = -4-4*pow(sin((fposmod(t,1)-0.5)*TAU),2) if fposmod(t,1)>0.5 else -4
	return value

func _ik(a: Vector2, b: Vector2, length: float, bend: float) -> Vector2:
	var delta: Vector2 = b-a
	var d: float = minf(delta.length(),length*2-0.001)
	var axis: Vector2 = delta.normalized()
	return a + axis*d*0.5 + Vector2(-axis.y,axis.x)*sqrt(maxf(0,length*length-d*d*0.25))*bend

func _update_pose() -> void:
	var walking: bool = mode == &"walk"
	var bob: float = (1+sin(phase*TAU*2))*0.65 if walking else 0
	# The source sandals extend below the ankle; account for their actual sole depth.
	var offset := Vector2(0.6 if walking else 0,bob-(3.4 if walking else 4.65))
	bones = {"hip_far":Vector2(-1.8,-41)+offset, "hip_near":Vector2(1.8,-41)+offset,
		"shoulder_far":Vector2(-1.2,-64.7)+offset, "shoulder_near":Vector2(1.4,-64.7)+offset,
		"offset":offset}
	for side in ["far","near"]:
		var near: bool = side == "near"
		var t: float = fposmod(phase + (0.5 if not near else 0),1)
		var path: Vector2 = _foot_path(t) if walking else Vector2(4 if near else -4,-4)
		var foot_data: Dictionary = registration.parts["foot_"+side]
		foot_poses[side] = FOOT.solve(foot_data,path.x,maxf(0,-path.y-4),t,walking)
		var ankle: Vector2 = foot_poses[side].ankle
		bones[side+"_ankle"] = ankle
		bones[side+"_knee"] = _ik(bones["hip_"+side],ankle,segment_length,-1)
		var hand: Vector2
		if mode != &"stand" and near:
			hand = Vector2(14,-46)+offset
		else:
			var swing: float = sin(t*TAU)*4 if walking else 0
			hand = Vector2((6 if near else -4)+swing,-40.5)+offset
		var wrist: Vector2 = hand-Vector2(2.5*HAND_SCALE,0) if mode != &"stand" and near else hand-Vector2(0,3*HAND_SCALE)
		bones[side+"_hand"] = hand
		bones[side+"_wrist"] = wrist
		bones[side+"_elbow"] = _ik(bones["shoulder_"+side],wrist,11.0,1)

func _segment(id: String, a: Vector2, b: Vector2) -> void:
	var data: Dictionary = registration.parts[id]
	var start: Vector2 = _vec(data.a)
	var end: Vector2 = _vec(data.b)
	var src: Vector2 = end-start
	var dst: Vector2 = b-a
	var factor: float = dst.length()/src.length()
	# Explicit width calibration of trousers; joint-to-joint length stays fixed.
	var width_scale: float = 0.79 if id.begins_with("thigh_") else (0.82 if id.begins_with("shin_") else 1.0)
	var source_axis: Vector2 = src.normalized()
	var source_side := Vector2(-source_axis.y,source_axis.x)
	var target_axis: Vector2 = dst.normalized()
	var target_side := Vector2(-target_axis.y,target_axis.x)
	var transform := Transform2D(target_axis*source_axis.x*factor+target_side*source_side.x*factor*width_scale,target_axis*source_axis.y*factor+target_side*source_side.y*factor*width_scale,Vector2.ZERO)
	transform.origin = a-transform.basis_xform(start)
	draw_set_transform_matrix(transform)
	draw_texture(parts[id],Vector2.ZERO)
	draw_set_transform(Vector2.ZERO)

func _piece(id: String, rect: Rect2) -> void:
	draw_texture_rect(parts[id],rect,false)

func _body_piece(id: String, center_x: float, top: float, width: float, offset: Vector2) -> void:
	var height: float = width*parts[id].get_height()/parts[id].get_width()
	_piece(id,Rect2(Vector2(center_x-width*0.5,top)+offset,Vector2(width,height)))

func _leg(side: String) -> void:
	_segment("thigh_"+side,bones["hip_"+side],bones[side+"_knee"])
	_segment("shin_"+side,bones[side+"_knee"],bones[side+"_ankle"])
	FOOT.update_mesh(foot_meshes[side],registration.parts["foot_"+side],atlas.get_size(),foot_poses[side])
	draw_mesh(foot_meshes[side],atlas)

func _arm(side: String) -> void:
	_segment("upper_"+side,bones["shoulder_"+side],bones[side+"_elbow"])
	_segment("fore_"+side,bones[side+"_elbow"],bones[side+"_wrist"])
	_segment("hand_"+side,bones[side+"_wrist"],bones[side+"_hand"])

func _draw() -> void:
	if parts.is_empty(): return
	_leg("far")
	_leg("near")
	_arm("far")
	var offset: Vector2 = bones.offset
	_body_piece("torso",0,-67,15.4,offset)
	_body_piece("pelvis",0,-44,13.8,offset)
	_body_piece("cloth",0.5,-41,10.5,offset)
	# Grow head around the neck attachment, not around its image centre.
	var head_width: float = HEAD_WIDTH
	var head_height: float = head_width*parts.head.get_height()/parts.head.get_width()
	_body_piece("head",0.3,-64.8-head_height,head_width,offset)
	_arm("near")
	if mode != &"stand":
		var grip: Vector2 = bones.near_hand
		# Minimal handle/short dao silhouette for grip review; not final weapon art.
		draw_line(grip+Vector2(-2,0),grip+Vector2(4,0),Color("735537"),1.5)
		draw_line(grip+Vector2(4,-2),grip+Vector2(4,2),Color("b99b61"),1)
		draw_colored_polygon(PackedVector2Array([grip+Vector2(4,-1),grip+Vector2(22,-4),grip+Vector2(20,0),grip+Vector2(4,1)]),Color("879b9e"))
	if show_guides:
		for side in ["near","far"]:
			for key in ["heel","ball","toe"]:
				draw_circle(foot_poses[side].contacts[key],0.5,Color("edaf63"))
		for side in ["far","near"]:
			for chain in [[bones["hip_"+side],bones[side+"_knee"],bones[side+"_ankle"]],[bones["shoulder_"+side],bones[side+"_elbow"],bones[side+"_wrist"]]]:
				draw_polyline(PackedVector2Array(chain),Color("52e4cf"),0.4)
				for p in chain: draw_circle(p,0.65,Color("ffd578"))
