@tool
extends Node2D

@export_range(0, 2) var depth := 0
@export var distant_ridges: Texture2D
@export var forest_canopy: Texture2D
@export var stream_valley := false
## A negative value uses the layer default, from distant sky to near bank.
@export_range(-1.0, 1.0, 0.01) var camera_follow := -1.0
@export var sky_top := Color("6d7f94")
@export var sky_horizon := Color("c5a696")
var origin: Node2D
var authored_offset := Vector2.ZERO
var drift_clock := 0.0
var wisps: Array[ShaderMaterial] = []
const WISP_SHADER := preload("res://scripts/levels/drifting_wisps.gdshader")

func _ready() -> void:
	origin = get_parent()
	authored_offset = position
	if has_node("Artwork"):
		for layer in $Artwork.get_children():
			if layer is ColorRect and layer.material is ShaderMaterial and layer.material.shader == WISP_SHADER:
				if not Engine.is_editor_hint():
					layer.material = layer.material.duplicate()
				layer.resized.connect(_sync_wisp_size.bind(layer))
				_sync_wisp_size(layer)
				wisps.append(layer.material)
		return
	z_index = [-100, -80, -10][depth]
	if depth == 0:
		_add_wisps(77.0, 190.0, 4.5, -0.025, Color("eee1cf50"), 1.0)
		_add_wisps(208.0, 156.0, 2.9, 0.02, Color("e6d4c650"), 9.0)
		if distant_ridges != null:
			_add_distant_ridges()
	if depth == 1:
		_build_forest()

func _sync_wisp_size(layer: ColorRect) -> void:
	layer.material.set_shader_parameter("world_span", layer.size)

func _process(delta: float) -> void:
	if Engine.is_editor_hint():
		return
	if not get_tree().paused:
		drift_clock += delta
		for wisp in wisps:
			wisp.set_shader_parameter("drift_time", drift_clock)
	var camera := get_viewport().get_camera_2d()
	if camera == null:
		return
	var center := origin.to_local(camera.get_screen_center_position())
	var factor: float = [0.15, 0.50, 0.82][depth] if camera_follow < 0.0 else camera_follow
	position = authored_offset + (Vector2(center.x - 960.0, center.y - 540.0) * (1.0 - factor)).round()

func _add_wisps(y: float, height: float, speed: float, density: float, tint: Color, seed_value: float) -> void:
	var layer := ColorRect.new()
	layer.position = Vector2(-1700.0, y)
	layer.size = Vector2(8500.0, height)
	layer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var material := ShaderMaterial.new()
	material.shader = WISP_SHADER
	material.set_shader_parameter("world_span", layer.size)
	material.set_shader_parameter("speed", speed)
	material.set_shader_parameter("density", density)
	material.set_shader_parameter("mist_color", tint)
	material.set_shader_parameter("offset_seed", seed_value)
	layer.material = material
	add_child(layer)
	wisps.append(material)

func _draw() -> void:
	match depth:
		0:
			_draw_sky()
		1:
			_ridge(1040, 94, 270, Color("4b6764"))
		2:
			_draw_near_bank()

func _draw_sky() -> void:
	draw_rect(Rect2(-3000, -2000, 13500, 4500), Color("657b83"))
	for i in range(66):
		var y := -350.0 + i * 22.0
		var horizon := smoothstep(-320.0, 465.0, y)
		var tint := sky_top.lerp(sky_horizon, horizon)
		draw_rect(Rect2(-3000, y, 13500, 22), tint)
	if not has_node("Artwork"):
		var sun := Vector2(1120, 233) if stream_valley else Vector2(1710, 255)
		draw_circle(sun, 45, Color("e6bd91"))
		draw_circle(sun, 39, Color("edcba4"))
	_ridge(745, 50, 290, Color("536d63"))
	if distant_ridges == null:
		_ridge(435, 108, 232, Color("a7a4af"), 0.35)
		_ridge(510, 90, 177, Color("9499ab"), 0.32)
		_ridge(590, 100, 290, Color("8292a4"), 0.28)
		_ridge(715, 80, 181, Color("738693"), 0.25)

func _add_distant_ridges() -> void:
	var blend := ShaderMaterial.new()
	blend.shader = preload("res://scripts/levels/tutorial_vista_fade.gdshader")
	blend.set_shader_parameter("fog_range", Vector2(0.72, 0.98))
	blend.set_shader_parameter("side_fade", 1.0)
	for i in range(3):
		var rect := Rect2(-964 + i * 1490, 300.0 - 60.0 * sin(i * 1.7), 1940, 630)
		if stream_valley:
			rect.position.y -= 61.0
			rect.size.y += 88.0
		var tint := Color("567d82") if stream_valley else Color("648c73")
		var ridge := _add_forest_sprite(distant_ridges, rect, tint, i % 2 == 1)
		ridge.material = blend

func _ridge(height: float, relief: float, wavelength: float, tint: Color, haze: float = 0.0) -> void:
	var points := PackedVector2Array([Vector2(-3000, 2200)])
	for x in range(-3000, 10601, 34):
		var y := height + sin(x / wavelength) * relief + sin(x / (wavelength * 0.51)) * relief * 0.27
		points.append(Vector2(x, roundf(y / 5.0) * 5.0))
	points.append(Vector2(10600, 2200))
	draw_colored_polygon(points, tint)
	if haze > 0.0:
		var crest := points.slice(1, points.size() - 1)
		for step in range(4):
			draw_set_transform(Vector2(0, step * 16 + 10))
			draw_polyline(crest, Color(tint.lightened(0.35), haze / float(step + 2)), 4)
		draw_set_transform(Vector2.ZERO)

func _build_forest() -> void:
	if forest_canopy != null:
		for i in range(-2, 9):
			var x := i * 600.0
			var y := 510.0 + sin(i * 1.9) * 45.0
			if stream_valley:
				y += 124.0 * exp(-pow((x - 510.0) / 660.0, 2.0))
			_add_forest_sprite(forest_canopy, Rect2(x, y, 930, 585), Color("acbfa4"), posmod(i, 2) == 1)
	_add_wisps(614.0, 160.0, -3.4, 0.10, Color("a5beb057"), 5.0)
	if forest_canopy != null:
		for i in range(-1, 7):
			var x := -330.0 + i * 760.0
			var y := 754.0 + cos(i * 2.1) * 61.0
			_add_forest_sprite(forest_canopy, Rect2(x, y, 990, 555), Color("829776"), posmod(i, 2) == 0)
	_add_wisps(777.0, 180.0, 7.2, 0.015, Color("a2bfb342"), 27.0)

func _add_forest_sprite(texture: Texture2D, rect: Rect2, tint: Color, mirror: bool) -> Sprite2D:
	var sprite := Sprite2D.new()
	sprite.texture = texture
	sprite.centered = false
	sprite.position = rect.position
	sprite.scale = rect.size / texture.get_size()
	sprite.modulate = tint
	sprite.flip_h = mirror
	var blend := ShaderMaterial.new()
	blend.shader = preload("res://scripts/levels/tutorial_vista_fade.gdshader")
	sprite.material = blend
	add_child(sprite)
	return sprite

func _draw_near_bank() -> void:
	for i in range(52):
		var y := 1075.0 + i * 8.0
		var opacity := smoothstep(0.0, 38.0, float(i))
		var mist := Color("799698").lerp(Color("426b6d"), opacity)
		draw_rect(Rect2(2360, y, 4200, 8), Color(mist, opacity * 0.88))
	for i in range(27):
		var x := 2570.0 + i * 137.0
		var y := 1230.0 + sin(i * 2.21) * 83.0
		draw_rect(Rect2(x, y, 25 + i % 5 * 16, 2), Color("c7d7ce28"))
