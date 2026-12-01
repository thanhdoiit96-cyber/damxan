extends SceneTree
const BODY = preload("res://scripts/player/trail_pose_study.gd")
func _initialize() -> void:
	call_deferred("capture")
func capture() -> void:
	var stage := Node2D.new()
	root.add_child(stage)
	for i in range(4):
		var col: int = i%2
		var row: int = i/2
		var light: bool = col==1
		var bg := Polygon2D.new()
		bg.position = Vector2(col*960,row*540)
		bg.polygon = PackedVector2Array([Vector2.ZERO,Vector2(960,0),Vector2(960,540),Vector2(0,540)])
		bg.color = Color("d3c6af") if light else Color("15212a")
		stage.add_child(bg)
		var container := SubViewportContainer.new()
		container.position = Vector2(col*960,row*540)
		stage.add_child(container)
		var view := SubViewport.new()
		view.size = Vector2i(960,540)
		view.transparent_bg = true
		view.render_target_update_mode = SubViewport.UPDATE_ALWAYS
		container.add_child(view)
		var body: Node2D = BODY.new()
		body.position = Vector2(480,980)
		body.scale = Vector2(-11 if light else 11,11)
		body.mode = &"stand" if row==0 else &"dao_ready"
		body.playing = false
		view.add_child(body)
		var label := Label.new()
		label.position = Vector2(col*960+16,row*540+10)
		label.text = str(body.mode)+" | head / shoulder / hand v07"
		label.add_theme_font_size_override("font_size",25)
		label.modulate = Color("263039") if light else Color("ede6d8")
		stage.add_child(label)
	await process_frame
	await RenderingServer.frame_post_draw
	print("Upper detail: ",root.get_texture().get_image().save_png("res://docs/evidence/trail-upper-detail-v07.png"))
	quit()
