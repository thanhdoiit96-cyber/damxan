extends Node2D
## Static source review ONLY. This is deliberately not a playable animation claim.
func _ready() -> void:
	var rejected := Sprite2D.new()
	rejected.texture = ImageTexture.create_from_image(Image.load_from_file("res://assets/sprites/trail_01/body-v03-review-reference.png"))
	rejected.position = Vector2(390, 555)
	rejected.scale = Vector2(2, 2)
	add_child(rejected)
	var source := Sprite2D.new()
	source.texture = ImageTexture.create_from_image(Image.load_from_file("res://assets/sprites/trail_01/body-connected-v01.png"))
	source.position = Vector2(1330, 555)
	source.scale = Vector2.ONE * 0.59
	add_child(source)
	for entry in [[Vector2(50, 35), "V03 / USER REJECTED"], [Vector2(1010, 35), "CONNECTED ANATOMY SOURCE / STATIC ONLY"], [Vector2(50, 990), "No visual acceptance. No runtime replacement. Mesh deformation experiment also rejected."]]:
		var label := Label.new()
		label.position = entry[0]
		label.text = entry[1]
		label.add_theme_font_size_override("font_size", 26)
		add_child(label)
