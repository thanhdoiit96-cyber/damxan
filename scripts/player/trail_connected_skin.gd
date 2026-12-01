extends RefCounted
## Connected UV mesh over one assembled painting. Never cuts a joint into separate sprites.
var texture: Texture2D
var binds: Dictionary = {}
var points: PackedVector2Array
var uvs: PackedVector2Array
var indices: PackedInt32Array
var influences: Array = []
var mesh := ArrayMesh.new()
var config: Dictionary

func setup(source: Texture2D, registration: Dictionary) -> void:
	texture = source
	config = registration
	for key in config.bones:
		var pair: Array = config.bones[key]
		binds[key] = [Vector2(pair[0][0], pair[0][1]), Vector2(pair[1][0], pair[1][1])]
	var size: Vector2 = texture.get_size()
	var cols: int = 48
	var rows: int = 96
	for y in range(rows + 1):
		for x in range(cols + 1):
			var uv := Vector2(float(x) / cols, float(y) / rows)
			var p: Vector2 = uv * size
			points.append(p)
			uvs.append(uv)
			influences.append(_weights(p))
	for y in range(rows):
		for x in range(cols):
			var a: int = y * (cols + 1) + x
			indices.append_array(PackedInt32Array([a, a + 1, a + cols + 1, a + 1, a + cols + 2, a + cols + 1]))

func _weights(p: Vector2) -> Dictionary:
	var candidates: Array = ["body", "head"]
	if p.y > config.hip_y:
		var side: String = "near" if p.x > config.leg_divide_x else "far"
		candidates = ["body", side + "_thigh", side + "_shin", side + "_foot"]
	elif p.y > config.shoulder_y and p.x > config.near_arm_x:
		candidates = ["body", "near_upper", "near_fore", "near_hand"]
	elif p.y > config.shoulder_y and p.x < config.far_arm_x:
		candidates = ["body", "far_upper", "far_fore", "far_hand"]
	var distances: Array = []
	for key in candidates:
		var pair: Array = binds[key]
		var nearest: Vector2 = Geometry2D.get_closest_point_to_segment(p, pair[0], pair[1])
		distances.append([key, p.distance_to(nearest)])
	distances.sort_custom(func(a: Array, b: Array) -> bool: return a[1] < b[1])
	var weights: Dictionary = {}
	var total: float = 0
	var radius: float = float(config.blend_radius)
	for i in range(mini(2, distances.size())):
		var value: float = exp(-pow((float(distances[i][1]) - float(distances[0][1])) / radius, 2))
		weights[distances[i][0]] = value
		total += value
	for key in weights:
		weights[key] /= total
	return weights

func update(targets: Dictionary) -> void:
	var transforms: Dictionary = {}
	for key in binds:
		var source: Array = binds[key]
		var target: Array = targets[key]
		var src_axis: Vector2 = source[1] - source[0]
		var dst_axis: Vector2 = target[1] - target[0]
		var scale_factor: float = dst_axis.length() / src_axis.length()
		var transform := Transform2D(dst_axis.angle() - src_axis.angle(), Vector2.ONE * scale_factor, 0, Vector2.ZERO)
		transform.origin = target[0] - transform.basis_xform(source[0])
		transforms[key] = transform
	var vertices := PackedVector3Array()
	for i in range(points.size()):
		var p := Vector2.ZERO
		for key in influences[i]:
			p += (transforms[key] * points[i]) * influences[i][key]
		vertices.append(Vector3(p.x, p.y, 0))
	var arrays: Array = []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = vertices
	arrays[Mesh.ARRAY_TEX_UV] = uvs
	arrays[Mesh.ARRAY_INDEX] = indices
	mesh.clear_surfaces()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
