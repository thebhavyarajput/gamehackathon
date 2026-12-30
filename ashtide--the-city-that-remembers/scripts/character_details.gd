extends RefCounted

# Batch the small colored pieces into one mesh per moving joint.
const INK := Color("172037")
const STEEL := Color("56677d")
const ICE := Color("77edf6")
const GOLD := Color("ffba48")
const WHITE := Color("e4edf1")
var _surface := SurfaceTool.new()
var _material := StandardMaterial3D.new()
var _cube := BoxMesh.new().get_mesh_arrays()


func dress(body: Node3D, role: String) -> void:
	_material.vertex_color_use_as_albedo = true
	_material.roughness = 0.78
	var head: MeshInstance3D = body.get_node("Head")
	var skin: Color = head.material_override.albedo_color
	var hero := role == "player"
	var trim := ICE if hero or role == "scientist" else GOLD
	_surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	_face(head, role, skin)
	_finish(head)
	_outfit(role, trim, skin)
	_finish(body)
	for side in ["Left", "Right"]:
		var arm: Node3D = body.get_node(side + "Arm")
		var hand_y := -0.56 if hero else -0.54
		_box(Vector3(0, hand_y, 0), Vector3(0.14, 0.17, 0.16), INK if hero or role == "guard" else skin)
		_box(Vector3(0, -0.46, 0), Vector3(0.174, 0.105, 0.193), INK)
		_box(Vector3(0, -0.42, 0), Vector3(0.18, 0.025, 0.195), trim)
		if role == "guard" or hero:
			_box(Vector3(0, -0.02, 0), Vector3(0.19, 0.18, 0.215), STEEL if hero else INK)
			_box(Vector3(0, -0.055, 0), Vector3(0.195, 0.03, 0.22), trim)
		_finish(arm)
		var foot := -0.60 if hero else -0.58
		_box(Vector3(0, foot, -0.035), Vector3(0.22, 0.15, 0.32), INK)
		_box(Vector3(0, foot - 0.068, -0.035), Vector3(0.225, 0.035, 0.325), STEEL)
		_box(Vector3(0, foot + 0.10, 0), Vector3(0.21, 0.045, 0.235), trim if role == "child" else STEEL)
		_finish(body.get_node(side + "Leg"))


func _face(head: MeshInstance3D, role: String, skin: Color) -> void:
	var hair := Color("302039") if role == "child" else Color("202137")
	if role == "scientist":
		hair = Color("a3b2c2")
	var cap := StandardMaterial3D.new()
	cap.albedo_color = hair
	head.get_node("Hair").material_override = cap
	_box(Vector3(0, 0.02, 0.13), Vector3(0.346, 0.25, 0.096), hair)
	_box(Vector3(0, -0.04, -0.157), Vector3(0.034, 0.038, 0.032), skin.darkened(0.12))
	for side in [-1.0, 1.0]:
		_box(Vector3(side * 0.166, -0.014, 0), Vector3(0.045, 0.084, 0.07), skin)
		_box(Vector3(side * 0.157, 0.06, 0), Vector3(0.05, 0.13, 0.22), hair)
		if role != "player":
			_box(Vector3(side * 0.072, 0.057, -0.159), Vector3(0.076, 0.016, 0.018), hair, side * (0.2 if role == "guard" else -0.12))
	if role == "player":
		_box(Vector3(0, 0.016, -0.158), Vector3(0.36, 0.115, 0.052), INK)
		_box(Vector3(0, -0.092, -0.16), Vector3(0.21, 0.02, 0.02), INK)
		_box(Vector3(-0.04, 0.209, 0.02), Vector3(0.25, 0.08, 0.26), hair, -0.18)
		_box(Vector3(0.184, 0.0, 0), Vector3(0.045, 0.15, 0.12), STEEL)
		_box(Vector3(0.208, 0, 0), Vector3(0.01, 0.08, 0.04), ICE)
		return

	_finish(head)
	# Reuse the original eye mesh as a pivot for blinking.
	var eyes: MeshInstance3D = head.get_node("Eyes")
	eyes.mesh = null
	for side in [-1.0, 1.0]:
		_box(Vector3(side * 0.074, 0.0, -0.014), Vector3(0.039, 0.06, 0.02), INK)
		_box(Vector3(side * 0.074 - 0.006, 0.015, -0.027), Vector3(0.013, 0.014, 0.01), WHITE)
	_finish(eyes)
	match role:
		"child":
			for side in [-1.0, 1.0]:
				_box(Vector3(side * 0.16, 0.145, 0.092), Vector3(0.15, 0.15, 0.17), hair, side * 0.3)
				_box(Vector3(side * 0.16, 0.077, 0.09), Vector3(0.14, 0.04, 0.14), GOLD)
				_box(Vector3(side * 0.112, -0.045, -0.152), Vector3(0.054, 0.019, 0.01), Color("da8678"))
			_box(Vector3(-0.052, 0.113, -0.158), Vector3(0.216, 0.078, 0.045), hair, 0.23)
			_box(Vector3(0.119, 0.092, -0.168), Vector3(0.06, 0.022, 0.025), GOLD, -0.25)
		"guard":
			_box(Vector3(0, 0.101, -0.07), Vector3(0.39, 0.045, 0.36), INK)
			_box(Vector3(0, 0.16, -0.17), Vector3(0.066, 0.065, 0.02), GOLD, 0.785)
			_box(Vector3(0, -0.139, -0.044), Vector3(0.327, 0.058, 0.239), Color("493539"))
			for side in [-1.0, 1.0]:
				_box(Vector3(side * 0.134, -0.094, -0.142), Vector3(0.06, 0.076, 0.04), Color("493539"))
		"scientist":
			_box(Vector3(0.025, 0.187, -0.045), Vector3(0.31, 0.1, 0.29), hair, 0.20)
			_box(Vector3(0, 0.015, -0.193), Vector3(0.065, 0.014, 0.017), INK)
			for side in [-1.0, 1.0]:
				for edge in [-1.0, 1.0]:
					_box(Vector3(side * 0.08, 0.01 + edge * 0.046, -0.193), Vector3(0.129, 0.014, 0.016), INK)
					_box(Vector3(side * 0.08 + edge * 0.057, 0.01, -0.193), Vector3(0.015, 0.092, 0.016), INK)


func _outfit(role: String, trim: Color, skin: Color) -> void:
	_box(Vector3(0, 1.37, 0), Vector3(0.19, 0.23, 0.19), skin)
	_box(Vector3(0, 0.735, 0), Vector3(0.564, 0.095, 0.334), INK)
	_box(Vector3(0, 0.735, -0.172), Vector3(0.115, 0.068, 0.02), trim)
	match role:
		"child":
			_box(Vector3(0, 1.32, 0), Vector3(0.56, 0.13, 0.36), GOLD)
			_box(Vector3(-0.115, 1.17, -0.18), Vector3(0.11, 0.31, 0.05), GOLD, -0.18)
			_box(Vector3(0, 0.68, 0), Vector3(0.58, 0.24, 0.35), Color("3874ad"))
			for i in 3:
				_box(Vector3(0.018, 0.87 + 0.14 * i, -0.156), Vector3(0.04, 0.04, 0.027), WHITE)
			_box(Vector3(0, 1.14, 0.18), Vector3(0.45, 0.36, 0.16), Color("3874ad"))
		"guard", "player":
			var vest := Color("29364b") if role == "guard" else Color("344563")
			_box(Vector3(0, 1.055, -0.149), Vector3(0.44, 0.48, 0.08), vest)
			for side in [-1.0, 1.0]:
				_box(Vector3(0.178 * side, 1.135, 0), Vector3(0.08, 0.439, 0.39), INK)
				_box(Vector3(0.13 * side, 0.905, -0.2), Vector3(0.18, 0.15, 0.066), STEEL)
				_box(Vector3(0.13 * side, 0.947, -0.235), Vector3(0.18, 0.044, 0.02), INK)
			_box(Vector3(0.122, 1.168, -0.204), Vector3(0.083, 0.083, 0.03), trim, 0.785)
			_box(Vector3(0, 1.05, 0.20), Vector3(0.41, 0.486, 0.16), INK)
			_box(Vector3(0, 1.05, 0.282), Vector3(0.348, 0.37, 0.04), STEEL)
			_box(Vector3(0, 1.075, 0.31), Vector3(0.22, 0.22, 0.03), INK, 0.785)
			_box(Vector3(0, 1.075, 0.335), Vector3(0.138, 0.138, 0.025), trim, 0.785)
			_box(Vector3(0, 1.075, 0.35), Vector3(0.068, 0.068, 0.015), INK, 0.785)
		"scientist":
			_box(Vector3(0, 1.16, -0.15), Vector3(0.21, 0.38, 0.036), INK)
			_box(Vector3(0, 1.16, -0.17), Vector3(0.045, 0.28, 0.018), Color("268496"))
			for side in [-1.0, 1.0]:
				_box(Vector3(side * 0.10, 1.16, -0.18), Vector3(0.105, 0.41, 0.03), WHITE, -0.42 * side)
				_box(Vector3(side * 0.149, 0.715, 0), Vector3(0.276, 0.55, 0.35), WHITE)
			_box(Vector3(0.185, 1.03, -0.196), Vector3(0.116, 0.155, 0.02), STEEL)
			_box(Vector3(0.185, 1.064, -0.209), Vector3(0.095, 0.045, 0.014), ICE)


func _box(pos: Vector3, size: Vector3, color: Color, tilt := 0.0) -> void:
	var basis := Basis(Vector3.BACK, tilt)
	for index in _cube[Mesh.ARRAY_INDEX]:
		_surface.set_color(color)
		_surface.set_normal(basis * _cube[Mesh.ARRAY_NORMAL][index])
		_surface.add_vertex(pos + basis * (size * _cube[Mesh.ARRAY_VERTEX][index]))


func _finish(joint: Node3D) -> void:
	var detail := MeshInstance3D.new()
	detail.mesh = _surface.commit()
	detail.material_override = _material
	detail.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	joint.add_child(detail)
	_surface.begin(Mesh.PRIMITIVE_TRIANGLES)
