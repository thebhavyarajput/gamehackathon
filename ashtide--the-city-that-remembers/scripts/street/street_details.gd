extends Node3D


func _ready() -> void:
	_apply_procedural_textures()

	var curb_mat: StandardMaterial3D = _make_mat(Color(0.32, 0.35, 0.42), 0.9)
	var trim_mat: StandardMaterial3D = _make_mat(Color(0.24, 0.27, 0.34), 0.85)
	var line_mat: StandardMaterial3D = _make_mat(Color(0.64, 0.68, 0.74), 0.7)
	var window_lit_cyan: StandardMaterial3D = _make_emissive(Color(0.35, 0.78, 0.95), 0.95)
	var window_lit_warm: StandardMaterial3D = _make_emissive(Color(1.0, 0.82, 0.52), 0.85)
	var window_dark: StandardMaterial3D = _make_mat(Color(0.11, 0.14, 0.2), 0.4)
	var neon_cyan: StandardMaterial3D = _make_emissive(Color(0.28, 0.88, 1.0), 2.1)
	var neon_violet: StandardMaterial3D = _make_emissive(Color(0.6, 0.42, 1.0), 2.1)
	var neon_amber: StandardMaterial3D = _make_emissive(Color(1.0, 0.68, 0.26), 1.9)
	var neon_red: StandardMaterial3D = _make_emissive(Color(1.0, 0.26, 0.32), 2.2)
	var awning_mat: StandardMaterial3D = _make_mat(Color(0.16, 0.23, 0.31), 0.85)
	var bench_mat: StandardMaterial3D = _make_mat(Color(0.34, 0.26, 0.2), 0.88)
	var metal_mat: StandardMaterial3D = _make_mat(Color(0.22, 0.25, 0.3), 0.5)
	var crate_mat: StandardMaterial3D = _make_mat(Color(0.29, 0.34, 0.38), 0.85)
	var skyline_mat: StandardMaterial3D = _make_mat(Color(0.08, 0.1, 0.16), 0.95)
	var moon_mat: StandardMaterial3D = _make_emissive(Color(0.84, 0.9, 1.0), 1.45)

	# Sidewalk curbs along left and right sides (leaving east/west alleys open)
	for side_x: float in [-3.75, 3.75]:
		for seg_z: float in [-10.5, 10.5]:
			_add_box(Vector3(0.55, 0.14, 15.8), Vector3(side_x, 0.07, seg_z), curb_mat)

	# Road dashed center markings
	for z_pos: float in [-16.0, -12.0, -8.0, -4.0, 0.0, 4.0, 8.0, 12.0, 16.0]:
		_add_box(Vector3(0.18, 0.02, 1.8), Vector3(0.0, 0.015, z_pos), line_mat)

	# Building skyline details: rooftops, AC units, awnings, neon bars, vertical signs, windows
	var buildings: Array[Dictionary] = [
		{"x": -4.0, "facing": 1.0, "z": -10.0, "h": 8.0, "neon": neon_cyan, "sign": neon_violet},
		{"x": -4.0, "facing": 1.0, "z": 10.0, "h": 10.0, "neon": neon_violet, "sign": neon_cyan},
		{"x": 4.0, "facing": -1.0, "z": -10.0, "h": 9.0, "neon": neon_violet, "sign": neon_amber},
		{"x": 4.0, "facing": -1.0, "z": 10.0, "h": 7.0, "neon": neon_cyan, "sign": neon_violet},
	]

	for b: Dictionary in buildings:
		var face_x: float = b["x"]
		var dir: float = b["facing"]
		var cz: float = b["z"]
		var h: float = b["h"]

		# Rooftop parapet trim + AC boxes + antenna
		_add_box(Vector3(4.3, 0.35, 16.3), Vector3(face_x - dir * 2.0, h + 0.17, cz), trim_mat)
		_add_box(Vector3(1.2, 0.8, 1.6), Vector3(face_x - dir * 2.2, h + 0.72, cz - 3.0), curb_mat)
		_add_box(Vector3(0.9, 0.6, 1.1), Vector3(face_x - dir * 1.6, h + 0.62, cz + 4.0), curb_mat)
		_add_box(Vector3(0.08, 2.2, 0.08), Vector3(face_x - dir * 2.8, h + 1.4, cz - 6.0), metal_mat)
		_add_box(Vector3(0.18, 0.18, 0.18), Vector3(face_x - dir * 2.8, h + 2.55, cz - 6.0), neon_red)

		# Storefront awning & horizontal neon bar
		_add_box(Vector3(0.9, 0.16, 12.0), Vector3(face_x + dir * 0.42, 2.7, cz), awning_mat)
		_add_box(Vector3(0.1, 0.14, 7.0), Vector3(face_x + dir * 0.08, 3.25, cz), b["neon"])

		# Vertical holographic neon sign projecting outward
		_add_box(Vector3(0.75, 2.1, 0.12), Vector3(face_x + dir * 0.68, 4.9, cz - 1.5), trim_mat)
		_add_box(Vector3(0.55, 1.75, 0.16), Vector3(face_x + dir * 0.68, 4.9, cz - 1.5), b["sign"])

		# Window grid
		var rows: int = int((h - 3.8) / 1.55)
		for row: int in range(rows):
			var wy: float = 4.2 + row * 1.55
			for col: int in range(5):
				var wz: float = cz - 5.6 + col * 2.8
				var seed_val: int = absi(int(cz * 3.0) + row * 7 + col * 11) % 5
				var mat: StandardMaterial3D = window_dark
				if seed_val == 0:
					mat = window_lit_cyan
				elif seed_val == 2:
					mat = window_lit_warm
				_add_box(Vector3(0.08, 0.85, 1.4), Vector3(face_x + dir * 0.03, wy, wz), mat)

	# Glowing sidewalk bollards (visual leading lines down the street)
	for bz: float in [13.0, 5.0, -4.0, -12.0]:
		for bx: float in [-3.4, 3.4]:
			_add_box(Vector3(0.18, 0.65, 0.18), Vector3(bx, 0.32, bz), metal_mat)
			_add_box(Vector3(0.2, 0.14, 0.2), Vector3(bx, 0.6, bz), neon_cyan)

	# Low-poly benches & utility crates tucked neatly along curbs
	_add_bench(Vector3(-3.35, 0.0, 12.0), bench_mat, metal_mat)
	_add_bench(Vector3(3.35, 0.0, -11.5), bench_mat, metal_mat)
	_add_box(Vector3(0.6, 0.55, 0.6), Vector3(-3.45, 0.275, 15.2), crate_mat)
	_add_box(Vector3(0.5, 0.42, 0.7), Vector3(3.48, 0.21, 14.5), crate_mat)

	# Distant futuristic skyline silhouettes behind the street walls
	var towers: Array[Dictionary] = [
		{"pos": Vector3(-14, 14, -34), "size": Vector3(9, 28, 8), "beacon": neon_red},
		{"pos": Vector3(-3, 18, -38), "size": Vector3(11, 36, 9), "beacon": neon_cyan},
		{"pos": Vector3(9, 13, -33), "size": Vector3(8, 26, 8), "beacon": neon_violet},
		{"pos": Vector3(20, 16, -30), "size": Vector3(10, 32, 9), "beacon": neon_red},
		{"pos": Vector3(-22, 15, -18), "size": Vector3(9, 30, 10), "beacon": neon_cyan},
		{"pos": Vector3(22, 17, 10), "size": Vector3(9, 34, 10), "beacon": neon_violet},
		{"pos": Vector3(-8, 12, 34), "size": Vector3(10, 24, 9), "beacon": neon_red},
		{"pos": Vector3(8, 15, 36), "size": Vector3(10, 30, 9), "beacon": neon_cyan},
	]
	for t: Dictionary in towers:
		var sz: Vector3 = t["size"]
		var ps: Vector3 = t["pos"]
		_add_box(sz, ps, skyline_mat)
		_add_box(Vector3(0.45, 0.45, 0.45), Vector3(ps.x, ps.y + sz.y * 0.5 + 0.5, ps.z), t["beacon"])
		_add_box(Vector3(sz.x * 0.4, 0.35, 0.2), Vector3(ps.x, ps.y + 4.0, ps.z + sz.z * 0.5 + 0.1), window_lit_cyan)
		_add_box(Vector3(sz.x * 0.35, 0.35, 0.2), Vector3(ps.x - 1.0, ps.y - 2.0, ps.z + sz.z * 0.5 + 0.1), window_lit_warm)

	# Stylized glowing moon in the northern night sky
	var moon: MeshInstance3D = MeshInstance3D.new()
	var sphere: SphereMesh = SphereMesh.new()
	sphere.radius = 4.2
	sphere.height = 8.4
	sphere.radial_segments = 16
	sphere.rings = 10
	moon.mesh = sphere
	moon.material_override = moon_mat
	moon.position = Vector3(6.5, 22.0, -48.0)
	add_child(moon)


func _apply_procedural_textures() -> void:
	var asphalt_path: String = "res://assets/textures/road_asphalt.png"
	var concrete_path: String = "res://assets/textures/concrete_panel.png"

	var parent_street: Node = get_parent()
	if parent_street == null:
		return

	if ResourceLoader.exists(asphalt_path):
		var road_tex: Texture2D = load(asphalt_path) as Texture2D
		var floor_node: CSGBox3D = parent_street.get_node_or_null("StreetFloor") as CSGBox3D
		if floor_node != null and road_tex != null:
			var road_mat: StandardMaterial3D = StandardMaterial3D.new()
			road_mat.albedo_texture = road_tex
			road_mat.albedo_color = Color(0.85, 0.88, 0.95)
			road_mat.roughness = 0.55
			road_mat.uv1_triplanar = true
			road_mat.uv1_scale = Vector3(0.25, 0.25, 0.25)
			floor_node.material = road_mat

	if ResourceLoader.exists(concrete_path):
		var conc_tex: Texture2D = load(concrete_path) as Texture2D
		if conc_tex != null:
			var wall_mat: StandardMaterial3D = StandardMaterial3D.new()
			wall_mat.albedo_texture = conc_tex
			wall_mat.albedo_color = Color(0.75, 0.78, 0.86)
			wall_mat.roughness = 0.88
			wall_mat.uv1_triplanar = true
			wall_mat.uv1_scale = Vector3(0.22, 0.22, 0.22)

			var bldg_mat: StandardMaterial3D = wall_mat.duplicate() as StandardMaterial3D
			bldg_mat.albedo_color = Color(0.88, 0.9, 0.96)

			var walls_node: Node = parent_street.get_node_or_null("Walls")
			if walls_node != null:
				for c: Node in walls_node.get_children():
					if c is CSGBox3D:
						(c as CSGBox3D).material = wall_mat

			var bldgs_node: Node = parent_street.get_node_or_null("Buildings")
			if bldgs_node != null:
				for c: Node in bldgs_node.get_children():
					if c is CSGBox3D:
						(c as CSGBox3D).material = bldg_mat


func _add_bench(pos: Vector3, wood_mat: StandardMaterial3D, metal_mat: StandardMaterial3D) -> void:
	_add_box(Vector3(0.45, 0.08, 1.4), pos + Vector3(0, 0.42, 0), wood_mat)
	_add_box(Vector3(0.08, 0.42, 0.08), pos + Vector3(0, 0.21, -0.55), metal_mat)
	_add_box(Vector3(0.08, 0.42, 0.08), pos + Vector3(0, 0.21, 0.55), metal_mat)


func _add_box(size: Vector3, pos: Vector3, mat: StandardMaterial3D) -> void:
	var mesh_instance: MeshInstance3D = MeshInstance3D.new()
	var box: BoxMesh = BoxMesh.new()
	box.size = size
	mesh_instance.mesh = box
	mesh_instance.material_override = mat
	mesh_instance.position = pos
	add_child(mesh_instance)


func _make_mat(color: Color, rough: float) -> StandardMaterial3D:
	var mat: StandardMaterial3D = StandardMaterial3D.new()
	mat.albedo_color = color
	mat.roughness = rough
	return mat


func _make_emissive(color: Color, energy: float) -> StandardMaterial3D:
	var mat: StandardMaterial3D = StandardMaterial3D.new()
	mat.albedo_color = color
	mat.emission_enabled = true
	mat.emission = color
	mat.emission_energy_multiplier = energy
	return mat
