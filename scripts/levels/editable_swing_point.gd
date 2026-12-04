@tool
extends Marker2D

## Optional bank the player can grab from this vine. Assign a node from the scene tree.
@export_node_path("Node2D") var exit_bank: NodePath

func _draw() -> void:
	if Engine.is_editor_hint():
		draw_arc(Vector2.ZERO, 14.0, 0.0, TAU, 24, Color("9acbb6"), 2.0)
		draw_line(Vector2(0, -42), Vector2.ZERO, Color("9acbb6"), 3.0)
