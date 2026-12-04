extends SceneTree

const FRAMES := preload("res://scripts/enemies/soldier_death_frames.gd")

func _initialize() -> void:
	call_deferred("run")

func run() -> void:
	var session := root.get_node("RunSession")
	session.persistence_enabled = false
	var tutorial := preload("res://scenes/levels/tutorial/guided_tutorial.tscn").instantiate()
	root.add_child(tutorial)
	var trainer: Node = tutorial.partner.get_node("Visuals")
	if not trainer.surrender_on_defeat or trainer.uses_soldier_death_art():
		push_error("The Tutorial human must keep the training surrender animation.")
		quit(1)
		return
	if tutorial.story.opened:
		tutorial.story.skip_button.pressed.emit()
	tutorial.queue_free()
	await process_frame

	session.stream_state = {"checkpoint": &"watch"}
	var stream := preload("res://scenes/levels/campaign/stream_trail.tscn").instantiate()
	root.add_child(stream)
	var shield: Node = stream.guards[0].get_node("Visuals")
	var archer: Node = stream.guards[1].get_node("Visuals")
	if not (shield.uses_soldier_death_art() and archer.uses_soldier_death_art()):
		push_error("Both campaign soldiers must use the lethal animation.")
		quit(1)
		return
	if shield._soldier_death_row() != 0 or archer._soldier_death_row() != 1:
		push_error("Shield and bow soldiers must use their own sprite rows.")
		quit(1)
		return
	for soldier in stream.guards:
		soldier.health.defeat()
	for i in 14:
		await physics_frame
		await process_frame
	if FRAMES.frame_index(shield.pose_time) != 1 or stream.watch_clear:
		push_error("Soldiers should still be falling and the encounter gate should be closed.")
		quit(1)
		return
	for i in 22:
		await physics_frame
		await process_frame
	if FRAMES.frame_index(shield.pose_time) != 2 or not stream.watch_clear:
		push_error("Soldiers should lie on the ground and the encounter gate should open.")
		quit(1)
		return
	print("PASS Tutorial surrender, distinct soldier falls, grounded last frame and encounter gate")
	for i in 190:
		await physics_frame
		await process_frame
	if shield.self_modulate.a != 0.0 or archer.self_modulate.a != 0.0 or not stream.watch_clear:
		push_error("Defeated soldiers should fade out while the gate stays open.")
		quit(1)
		return
	stream.guards[0].reset()
	if shield.self_modulate.a != 1.0:
		push_error("Reset should restore the soldier's opacity.")
		quit(1)
		return
	print("PASS defeated soldiers fade out and reset restores their opacity")
	quit()
