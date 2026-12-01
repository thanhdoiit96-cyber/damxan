extends SceneTree
## Uses real OpenGL output and alpha connectivity, not just mathematical sockets.
const BODY = preload("res://scripts/player/trail_pose_study.gd")
var failures: int = 0
func _initialize() -> void:
	call_deferred("run")
func check(ok: bool, title: String) -> void:
	print(("PASS " if ok else "FAIL ")+title)
	if not ok: failures += 1

func connected_pixels(im: Image, start: Vector2i) -> PackedByteArray:
	var width: int = im.get_width()
	var height: int = im.get_height()
	var seen := PackedByteArray()
	seen.resize(width*height)
	var queue := PackedInt32Array()
	queue.append(start.y*width+start.x)
	seen[queue[0]] = 1
	var cursor: int = 0
	while cursor < queue.size():
		var index: int = queue[cursor]
		cursor += 1
		var x: int = index%width
		var y: int = index/width
		for next in [Vector2i(x-1,y),Vector2i(x+1,y),Vector2i(x,y-1),Vector2i(x,y+1)]:
			if next.x<0 or next.y<0 or next.x>=width or next.y>=height: continue
			var j: int = next.y*width+next.x
			if seen[j] or im.get_pixelv(next).a < 0.5: continue
			seen[j] = 1
			queue.append(j)
	return seen

func run() -> void:
	if DisplayServer.get_name() == "headless":
		check(false,"visual regression requires a real renderer, run without --headless")
		quit(1)
		return
	var viewport := SubViewport.new()
	viewport.size = Vector2i(600,600)
	viewport.transparent_bg = true
	viewport.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(viewport)
	var body: Node2D = BODY.new()
	body.position = Vector2(300,570)
	body.scale = Vector2(6,6)
	body.playing = false
	viewport.add_child(body)
	check(body.parts.size()==16 and body.parts.has("pelvis"),"layered source includes separate painted pelvis and all sixteen regions")
	for entry in [[&"stand",1],[&"dao_ready",1],[&"walk",1],[&"stand",-1],[&"dao_ready",-1],[&"walk",-1]]:
		var mode: StringName = entry[0]
		body.scale.x = 6*entry[1]
		var contacts_valid: bool = true
		var reach_valid: bool = true
		var arm_reach_valid: bool = true
		var sole_pixels_valid: bool = true
		var samples: int = 64 if mode==&"walk" else 1
		for frame in range(samples):
			body.mode = mode
			body.phase = float(frame)/samples
			body._update_pose()
			body.queue_redraw()
			await process_frame
			await RenderingServer.frame_post_draw
			var im: Image = viewport.get_texture().get_image()
			for y in range(572,600):
				for x in range(600):
					sole_pixels_valid = sole_pixels_valid and im.get_pixel(x,y).a<0.5
			var seed: Vector2i = Vector2i(body.to_global(body.bones.shoulder_near))
			var connected: PackedByteArray = connected_pixels(im,seed)
			for local in [Vector2(0,-65.5)+body.bones.offset,Vector2(1,-72)+body.bones.offset]:
				var point: Vector2i = Vector2i(body.to_global(local))
				contacts_valid = contacts_valid and im.get_pixelv(point).a>=0.5 and connected[point.y*600+point.x]==1
			for side in ["near","far"]:
				for key in ["hip_"+side,side+"_knee",side+"_ankle","shoulder_"+side,side+"_elbow",side+"_wrist",side+"_hand"]:
					var point: Vector2i = Vector2i(body.to_global(body.bones[key]))
					var valid: bool = im.get_pixelv(point).a>=0.5 and connected[point.y*600+point.x]==1
					if not valid: print("GAP ",mode," phase ",body.phase," ",key," ",point)
					contacts_valid = contacts_valid and valid
				var leg_reach: float = body.bones["hip_"+side].distance_to(body.bones[side+"_ankle"])
				reach_valid = reach_valid and leg_reach <= body.segment_length*2+0.2
				arm_reach_valid = arm_reach_valid and body.bones["shoulder_"+side].distance_to(body.bones[side+"_wrist"])<=22.05
		check(contacts_valid,str(mode)+" facing "+str(entry[1])+" actual rendered limb joints belong to one connected alpha silhouette")
		check(reach_valid,str(mode)+" facing "+str(entry[1])+" poses respect two-bone leg reach")
		check(arm_reach_valid,str(mode)+" facing "+str(entry[1])+" relocated shoulders keep wrists within arm reach")
		check(sole_pixels_valid,str(mode)+" facing "+str(entry[1])+" rendered soles stay above the floor tolerance")
	# Explicit loop-seam check including first derivative.
	body.mode = &"walk"
	body.phase = 0
	body._update_pose()
	var first: Dictionary = body.bones.duplicate()
	body.phase = 1
	body._update_pose()
	var seam_error: float = 0
	for key in first: seam_error = maxf(seam_error,first[key].distance_to(body.bones[key]))
	check(seam_error<0.001,"walk loop has matching start and end joint positions")
	var left_velocity: Vector2 = (body._foot_path(0)-body._foot_path(0.9999))/0.0001
	var right_velocity: Vector2 = (body._foot_path(0.0001)-body._foot_path(0))/0.0001
	check(left_velocity.distance_to(right_velocity)<0.1,"walk foot path also matches velocity across the loop seam")
	var foot_data: Dictionary = body.registration.parts.foot_near
	var heel: Dictionary = body.FOOT.solve(foot_data,0,0,0,true)
	var flat: Dictionary = body.FOOT.solve(foot_data,0,0,0.2,true)
	var push: Dictionary = body.FOOT.solve(foot_data,0,0,0.45,true)
	check(absf(heel.contacts.heel.y)<0.1 and heel.contacts.toe.y<-1,"heel contact grounds painted heel with toes raised")
	check(absf(flat.contacts.heel.y)<0.4 and absf(flat.contacts.toe.y)<0.5 and absf(flat.contacts.ball.y)<0.1,"mid stance supports the curved painted outsole at the ball")
	check(push.contacts.heel.y<-1 and push.contacts.toe.y>-0.6 and absf(push.contacts.ball.y)<0.1,"push off raises heel while articulated forefoot remains planted")
	var loop_a: Dictionary = body.FOOT.solve(foot_data,0,0,0,true)
	var loop_b: Dictionary = body.FOOT.solve(foot_data,0,0,0.99999,true)
	check(loop_a.ankle.distance_to(loop_b.ankle)<0.001 and absf(loop_a.angle-loop_b.angle)<0.001,"foot articulation matches at end and start of the loop")
	print("Failures: ",failures)
	quit(1 if failures else 0)
