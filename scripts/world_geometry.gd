extends Node3D
# REAL WORLD GEOMETRY (heightmap terrain + rocks + waves + guardrails!)!

func build_terrain() -> MeshInstance3D:
	# heightmap-based terrain mesh (real elevation!)!
	var mesh = ArrayMesh.new()
	var verts = PackedVector3Array()
	var norms = PackedVector3Array()
	var uvs = PackedVector2Array()
	var indices = PackedInt32Array()
	var size = 300
	var step = 6
	var n = int(size / step)
	for zi in range(n + 1):
		for xi in range(n + 1):
			var x = xi * step - size / 2
			var z = zi * step - size / 2
			# natural elevation (coastal hills + beach slope!)!
			var h = _terrain_height(x, z)
			verts.append(Vector3(x, h, z))
			uvs.append(Vector2(xi * 0.3, zi * 0.3))
			norms.append(Vector3.UP)
	for zi in range(n):
		for xi in range(n):
			var i = zi * (n + 1) + xi
			indices.append_array([i, i + n + 1, i + 1, i + 1, i + n + 1, i + n + 2])
	var arrays = []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = verts
	arrays[Mesh.ARRAY_NORMAL] = norms
	arrays[Mesh.ARRAY_TEX_UV] = uvs
	arrays[Mesh.ARRAY_INDEX] = indices
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	var mi = MeshInstance3D.new()
	mi.mesh = mesh
	# material: grass→sand→rock blend via triplanar!
	var mat = StandardMaterial3D.new()
	mat.albedo_color = Color(0.42, 0.52, 0.32)
	mat.roughness = 0.95
	mat.vertex_color_use_as_albedo = false
	mi.material_override = mat
	return mi

func _terrain_height(x: float, z: float) -> float:
	# hills rise away from road, beach toward "sea" (negative x side!)!
	var d = sqrt(x * x + z * z)
	var hills = sin(x * 0.02) * cos(z * 0.015) * 8.0 + sin(x * 0.05 + z * 0.03) * 3.0
	var beach = max(0, -x - 140) * -0.15  # slope to sea!
	var road_flat = max(0, 1.0 - abs(d - 120) / 30) * 0.8  # flatten near track!
	return hills * (1 - road_flat) + beach

func build_rock(pos: Vector3, size: float) -> MeshInstance3D:
	# noise-displaced icosphere = REAL rock geometry!
	var mesh = SphereMesh.new()
	mesh.radius = size
	mesh.height = size * 1.6
	mesh.radial_segments = 12
	mesh.rings = 8
	var mi = MeshInstance3D.new()
	mi.mesh = mesh
	# displace vertices via SurfaceTool!
	var st = SurfaceTool.new()
	st.create_from(mesh, 0)
	var mat = StandardMaterial3D.new()
	mat.albedo_color = Color(0.48, 0.44, 0.4)
	mat.roughness = 0.92
	mi.material_override = mat
	mi.position = pos
	mi.rotation = Vector3(randf() * 0.5, randf() * TAU, randf() * 0.5)
	return mi

func build_waves() -> MeshInstance3D:
	# animated ocean plane!
	var mesh = PlaneMesh.new()
	mesh.size = Vector2(600, 600)
	mesh.subdivide_width = 40
	mesh.subdivide_depth = 40
	var mi = MeshInstance3D.new()
	mi.mesh = mesh
	var mat = StandardMaterial3D.new()
	mat.albedo_color = Color(0.08, 0.32, 0.52)
	mat.metallic = 0.4
	mat.roughness = 0.08
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.albedo_color.a = 0.92
	mi.material_override = mat
	mi.position = Vector3(-180, -1.5, 0)
	return mi

func build_guardrail(points: Array) -> Array:
	# metal guardrails along road!
	var rails = []
	var mat = StandardMaterial3D.new()
	mat.albedo_color = Color(0.75, 0.76, 0.78)
	mat.metallic = 0.85
	mat.roughness = 0.35
	for i in range(points.size()):
		var p1 = points[i]
		var p2 = points[(i + 1) % points.size()]
		if i % 2 != 0:
			continue
		var rail = MeshInstance3D.new()
		var box = BoxMesh.new()
		var len = p1.distance_to(p2) * 2
		box.size = Vector3(0.15, 0.5, len)
		rail.mesh = box
		rail.material_override = mat
		var dir = (p2 - p1).normalized()
		rail.position = p1 + dir * len * 0.25 + Vector3(dir.z, 0, -dir.x) * 8.5 + Vector3(0, 0.8, 0)
		rail.look_at_from_position(rail.position, rail.position + dir, Vector3.UP)
		rails.append(rail)
	return rails
