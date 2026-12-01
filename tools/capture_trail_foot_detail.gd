extends SceneTree
const BODY = preload("res://scripts/player/trail_pose_study.gd")
func _initialize() -> void:
	call_deferred("capture")
func capture() -> void:
	var stage := Node2D.new()
	root.add_child(stage)
	for i in range(8):
		var col: int = i%4
		var row: int = i/4
		var light: bool = col%2==1
		var bg := Polygon2D.new()
		bg.position = Vector2(col*480,row*540)
		bg.polygon = PackedVector2Array([Vector2.ZERO,Vector2(480,0),Vector2(480,540),Vector2(0,540)])
		bg.color = Color("d3c6af") if light else Color("15212a")
		stage.add_child(bg)
		var container := SubViewportContainer.new()
		container.position = Vector2(col*480,row*540+55)
		stage.add_child(container)
		var view := SubViewport.new()
		view.size = Vector2i(480,470)
		view.transparent_bg = true
		view.render_target_update_mode = SubViewport.UPDATE_ALWAYS
		container.add_child(view)
		var floor_line := Line2D.new()
		floor_line.points = PackedVector2Array([Vector2(5,430),Vector2(475,430)])
		floor_line.width = 1
		floor_line.default_color = Color("847864") if light else Color("748e86")
		view.add_child(floor_line)
		var body: Node2D = BODY.new()
		body.position = Vector2(205,430)
		body.scale = Vector2(12,12)
		body.mode = &"walk"
		body.phase = float(i)/8
		body.playing = false
		view.add_child(body)
		var label := Label.new()
		label.position = Vector2(col*480+15,row*540+12)
		label.text = "%.3f | near: %s" % [body.phase,body.foot_poses.near.state]
		label.add_theme_font_size_override("font_size",23)
		label.modulate = Color("263039") if light else Color("ede6d8")
		stage.add_child(label)
	await process_frame
	await RenderingServer.frame_post_draw
	print("Foot detail: ",root.get_texture().get_image().save_png("res://docs/evidence/trail-foot-detail-v06.png"))
	quit()
