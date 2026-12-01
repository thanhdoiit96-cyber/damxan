extends SceneTree
const BODY = preload("res://scripts/player/trail_pose_study.gd")
func _initialize() -> void:
	call_deferred("capture")
func capture() -> void:
	if "--stage" in OS.get_cmdline_user_args():
		var review: Node2D = load("res://scenes/levels/sandbox/trail_pose_review.tscn").instantiate()
		root.add_child(review)
		review.set_mode(&"walk")
		review.phase = 0.25
		review.playing = false
		await process_frame
		await RenderingServer.frame_post_draw
		print("Review stage: ",root.get_texture().get_image().save_png("res://docs/evidence/trail-layered-review-stage-v07.png"))
		quit()
		return
	var walk: bool = "--walk" in OS.get_cmdline_user_args()
	var stage := Node2D.new()
	root.add_child(stage)
	for i in range(8 if walk else 4):
		var col: int = i%4 if walk else i%2
		var row: int = i/4 if walk else i/2
		var width: float = 480 if walk else 960
		var bg := Polygon2D.new()
		bg.polygon = PackedVector2Array([Vector2.ZERO,Vector2(width,0),Vector2(width,540),Vector2(0,540)])
		bg.position = Vector2(col*width,row*540)
		bg.color = Color("d3c6af") if col%2 else Color("15212a")
		stage.add_child(bg)
		var body: Node2D = BODY.new()
		body.position = Vector2(col*width+width*0.5,row*540+490)
		var size: float = 4.8
		body.scale = Vector2(-size if not walk and col==1 else size,size)
		body.mode = &"walk" if walk else (&"stand" if row==0 else &"dao_ready")
		body.phase = float(i)/8 if walk else 0
		body.playing = false
		stage.add_child(body)
		var label := Label.new()
		label.position = Vector2(col*width+18,row*540+15)
		label.text = ("walk %.3f" % body.phase) if walk else str(body.mode)
		label.add_theme_font_size_override("font_size",26)
		label.modulate = Color("263039") if col%2 else Color("ede6d8")
		stage.add_child(label)
	await process_frame
	await RenderingServer.frame_post_draw
	var path: String = "res://docs/evidence/trail-layered-walk-v07.png" if walk else "res://docs/evidence/trail-layered-poses-v07.png"
	print("Capture: ",root.get_texture().get_image().save_png(path))
	quit()
