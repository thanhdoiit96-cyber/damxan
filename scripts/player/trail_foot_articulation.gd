extends RefCounted
## Foot-local metatarsal bend. One continuous UV mesh, explicit sole contacts.
const WIDTH: float = 12.2
const ANGLE_KEYS: Array[Vector2] = [Vector2(0,-0.18),Vector2(0.10,0),Vector2(0.30,0),Vector2(0.50,0.38),Vector2(0.625,0.12),Vector2(0.75,-0.16),Vector2(0.875,-0.22),Vector2(1,-0.18)]

static func _ease(value: float) -> float:
	value = clampf(value,0,1)
	return value*value*(3-2*value)

static func angle_at(t: float) -> float:
	t = fposmod(t,1)
	for i in range(ANGLE_KEYS.size()-1):
		if t <= ANGLE_KEYS[i+1].x:
			return lerpf(ANGLE_KEYS[i].y,ANGLE_KEYS[i+1].y,_ease((t-ANGLE_KEYS[i].x)/(ANGLE_KEYS[i+1].x-ANGLE_KEYS[i].x)))
	return ANGLE_KEYS[0].y

static func landmarks(data: Dictionary) -> Dictionary:
	var result: Dictionary = {"ankle":Vector2(data.ankle[0],data.ankle[1])}
	for key in ["heel","ball","toe"]:
		result[key] = Vector2(data.contacts[key][0],data.contacts[key][1])
	return result

static func local_point(point: Vector2, pose: Dictionary) -> Vector2:
	var ball: Vector2 = pose.landmarks.ball
	var blend: float = _ease((point.x-ball.x+pose.blend)/(pose.blend*2))
	var bent: Vector2 = point.lerp(ball+(point-ball).rotated(pose.toe_angle),blend)
	return ((bent-pose.landmarks.ankle)*pose.factor).rotated(pose.angle)

static func solve(data: Dictionary, x: float, clearance: float, t: float, walking: bool) -> Dictionary:
	var pose: Dictionary = {"landmarks":landmarks(data),"factor":WIDTH/float(data.region[2]),"angle":angle_at(t) if walking else 0.0,"toe_angle":0.0,"blend":float(data.region[2])*0.07}
	# Forefoot remains flat during heel rise, then relaxes during swing.
	if walking and t>=0.30 and t<=0.625:
		pose.toe_angle = -pose.angle*(1-_ease((t-0.50)/0.125))
	var sole_y: float = -INF
	for key in ["heel","ball","toe"]:
		sole_y = maxf(sole_y,local_point(pose.landmarks[key],pose).y)
	# Ground the painted outsole, including its rounded heel and toe silhouette.
	for point in data.sole_contour:
		sole_y = maxf(sole_y,local_point(Vector2(point[0],point[1]),pose).y)
	pose.ankle = Vector2(x,-sole_y-clearance)
	pose.contacts = {}
	for key in ["heel","ball","toe"]:
		pose.contacts[key] = pose.ankle+local_point(pose.landmarks[key],pose)
	pose.clearance = clearance
	pose.state = "heel contact" if t<0.10 else ("flat support" if t<0.30 else ("heel rise" if t<0.50 else ("toe off" if t<0.56 else ("swing" if t<0.875 else "prepare contact"))))
	if not walking: pose.state = "flat stance"
	return pose

static func update_mesh(mesh: ArrayMesh, data: Dictionary, atlas_size: Vector2, pose: Dictionary) -> void:
	var vertices := PackedVector3Array()
	var uv := PackedVector2Array()
	var indices := PackedInt32Array()
	var w: float = data.region[2]
	var h: float = data.region[3]
	var xs: Array[float] = [0,w*0.50,w*0.58,w*0.65,w*0.72,w*0.80,w]
	var ys: Array[float] = [0,h*0.5,h*0.8,h]
	for y in ys:
		for x in xs:
			var point := Vector2(x,y)
			var target: Vector2 = pose.ankle+local_point(point,pose)
			vertices.append(Vector3(target.x,target.y,0))
			uv.append((Vector2(data.region[0],data.region[1])+point)/atlas_size)
	for row in range(ys.size()-1):
		for col in range(xs.size()-1):
			var a: int = row*xs.size()+col
			indices.append_array(PackedInt32Array([a,a+1,a+xs.size(),a+1,a+xs.size()+1,a+xs.size()]))
	var arrays: Array = []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = vertices
	arrays[Mesh.ARRAY_TEX_UV] = uv
	arrays[Mesh.ARRAY_INDEX] = indices
	mesh.clear_surfaces()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arrays)
