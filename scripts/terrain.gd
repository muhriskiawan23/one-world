extends Node3D
## Regional lab coordinates in meters. Planetary coordinate system is future work.
const SEED: int = 917340
const CHUNK: int = 48
const STEP: int = 3
const RADIUS: int = 2
const WATER: float = 0.0
var chunks: Dictionary = {}
var noise := FastNoiseLite.new()
var grass := StandardMaterial3D.new()
var trunk := StandardMaterial3D.new()
var leaves := StandardMaterial3D.new()
var stone := StandardMaterial3D.new()
var tree_trunk_mesh := CylinderMesh.new()
var tree_top_mesh := SphereMesh.new()
var rock_mesh := SphereMesh.new()

func _init() -> void:
	noise.seed = SEED
	noise.frequency = 0.009
	noise.fractal_octaves = 4
	grass.vertex_color_use_as_albedo = true
	grass.roughness = 1.0
	trunk.albedo_color = Color("785747")
	leaves.albedo_color = Color("477b51")
	stone.albedo_color = Color("8c9186")
	tree_trunk_mesh.top_radius = 0.16
	tree_trunk_mesh.bottom_radius = 0.25
	tree_trunk_mesh.height = 2.8
	tree_trunk_mesh.radial_segments = 6
	tree_top_mesh.radius = 1.25
	tree_top_mesh.height = 2.9
	tree_top_mesh.radial_segments = 8
	tree_top_mesh.rings = 4
	rock_mesh.radius = 0.55
	rock_mesh.height = 0.8
	rock_mesh.radial_segments = 6
	rock_mesh.rings = 3

func height_at(x: float, z: float) -> float:
	# Broad dry origin plus distant valleys. Same input => same terrain on reload.
	return 3.0 + noise.get_noise_2d(x,z) * 22.0 + sin(x * 0.012) * 3.0

func chunk_at(p: Vector3) -> Vector2i:
	return Vector2i(floori(p.x / CHUNK), floori(p.z / CHUNK))

func stream(p: Vector3) -> void:
	var center := chunk_at(p)
	var wanted: Dictionary = {}
	for z in range(-RADIUS, RADIUS + 1):
		for x in range(-RADIUS, RADIUS + 1):
			var key := center + Vector2i(x,z)
			wanted[key] = true
			if not chunks.has(key):
				chunks[key] = _build(key)
	for key in chunks.keys():
		if not wanted.has(key):
			chunks[key].queue_free()
			chunks.erase(key)

func _vertex(x: float,z: float) -> Vector3:
	return Vector3(x,height_at(x,z),z)

func _color(h: float) -> Color:
	if h < 0.7: return Color("b7a57b")
	if h > 12.0: return Color("929b7b")
	return Color("789d56").lerp(Color("3e7755"), clampf(h/12.0,0,1))

func _build(key: Vector2i) -> Node3D:
	var root := Node3D.new()
	root.name = "Chunk_%s_%s" % [key.x,key.y]
	add_child(root)
	var surface := SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	var ox := key.x * CHUNK
	var oz := key.y * CHUNK
	for z in range(0,CHUNK,STEP):
		for x in range(0,CHUNK,STEP):
			var a := _vertex(ox+x,oz+z)
			var b := _vertex(ox+x+STEP,oz+z)
			var c := _vertex(ox+x,oz+z+STEP)
			var d := _vertex(ox+x+STEP,oz+z+STEP)
			# Godot front-face winding is clockwise, viewed from above.
			for point in [a,b,c,b,d,c]:
				surface.set_color(_color(point.y))
				surface.add_vertex(point)
	surface.generate_normals()
	var mesh := MeshInstance3D.new()
	mesh.mesh = surface.commit()
	mesh.material_override = grass
	root.add_child(mesh)
	mesh.create_trimesh_collision()
	var rng := RandomNumberGenerator.new()
	rng.seed = hash(Vector3i(key.x,SEED,key.y))
	for i in range(10):
		var px := ox+rng.randf_range(2,CHUNK-2)
		var pz := oz+rng.randf_range(2,CHUNK-2)
		var h := height_at(px,pz)
		if h < WATER+0.8: continue
		var pos := Vector3(px,h,pz)
		if rng.randf() < 0.65:
			_prop(root,tree_trunk_mesh,trunk,pos+Vector3.UP*1.4)
			_prop(root,tree_top_mesh,leaves,pos+Vector3.UP*3.1)
		else:
			_prop(root,rock_mesh,stone,pos+Vector3.UP*0.2)
	return root

func _prop(parent: Node3D, asset: Mesh, mat: Material, pos: Vector3) -> void:
	var m := MeshInstance3D.new()
	m.mesh = asset
	m.material_override = mat
	m.position = pos
	parent.add_child(m)
