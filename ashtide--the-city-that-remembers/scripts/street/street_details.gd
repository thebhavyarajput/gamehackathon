extends Node3D


func _ready() -> void:
	var curb_mat: StandardMaterial3D = _make_mat(Color(0.32, 0.35, 0.42), 0.9)
	var trim_mat: StandardMaterial3D = _make_mat(Color(0.26, 0.28, 0.34), 0.85)
	var line_mat: StandardMaterial3D = _make_mat(Color(0.62, 0.66, 0.72), 0.75)
	var window_lit_cyan: StandardMaterial3D = _make_emissive(Color(0.35, 0.78, 0.95), 0.85)
	var window_lit_warm: StandardMaterial3D = _make_emissive(Color(1.0, 0.82, 0.52), 0.8)
	var window_dark: StandardMaterial3D = _make_mat(Color(0.11, 0.14, 0.2), 0.4)
	var neon_cyan: StandardMaterial3D = _make_emissive(Color(0.3, 0.85, 1.0), 1.8)
	var neon_violet: StandardMaterial3D = _make_emissive(Color(0.58, 0.42, 1.0), 1.8)
	var awning_mat: StandardMaterial3D = _make_mat(Color(0.18, 0.25, 0.32), 0.85)

	# Sidewalk curbs along left and right sides (leaving east/west alleys open)
	for side_x: float in [-3.75, 3.75]:
		for seg_z: float in [-10.5, 10.5]:
			_add_box(Vector3(0.55, 0.14, 15.8), Vector3(side_x, 0.07, seg_z), curb_mat)

	# Road dashed center markings
	for z_pos: float in [-16.0, -12.0, -8.0, -4.0, 0.0, 4.0, 8.0, 12.0, 16.0]:
		_add_box(Vector3(0.18, 0.02, 1.8), Vector3(0.0, 0.015, z_pos), line_mat)

	# Building skyline details: rooftops, AC units, awnings, neon bars, windows
	var buildings: Array[Dictionary] = [
		{"x": -4.0, "facing": 1.0, "z": -10.0, "h": 8.0, "neon": neon_cyan},
		{"x": -4.0, "facing": 1.0, "z": 10.0, "h": 10.0, "neon": neon_violet},
		{"x": 4.0, "facing": -1.0, "z": -10.0, "h": 9.0, "neon": neon_violet},
		{"x": 4.0, "facing": -1.0, "z": 10.0, "h": 7.0, "neon": neon_cyan},
	]

	for b: Dictionary in buildings:
		var face_x: float = b["x"]
		var dir: float = b["facing"]
		var cz: float = b["z"]
		var h: float = b["h"]

		# Rooftop parapet trim + AC boxes
		_add_box(Vector3(4.3, 0.35, 16.3), Vector3(face_x - dir * 2.0, h + 0.17, cz), trim_mat)
		_add_box(Vector3(1.2, 0.8, 1.6), Vector3(face_x - dir * 2.2, h + 0.72, cz - 3.0), curb_mat)
		_add_box(Vector3(0.9, 0.6, 1.1), Vector3(face_x - dir * 1.6, h + 0.62, cz + 4.0), curb_mat)

		# Storefront awning & neon bar
		_add_box(Vector3(0.9, 0.16, 12.0), Vector3(face_x + dir * 0.42, 2.7, cz), awning_mat)
		_add_box(Vector3(0.1, 0.14, 7.0), Vector3(face_x + dir * 0.08, 3.25, cz), b["neon"])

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
