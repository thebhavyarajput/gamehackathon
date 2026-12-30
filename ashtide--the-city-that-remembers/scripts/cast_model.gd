extends RefCounted

const MODELS := {
	"player": preload("res://assets/characters/Aren.glb"),
	"child": preload("res://assets/characters/Mira.glb"),
	"guard": preload("res://assets/characters/Kabir.glb"),
	"scientist": preload("res://assets/characters/Sen.glb"),
}


# Keep the scene's animation pivots and replace only their rendered geometry.
static func fit(body: Node3D, role: String) -> void:
	var scene: Node3D = MODELS[role].instantiate()
	var model: Node3D = scene.get_node("Cast")
	for original in body.find_children("*", "MeshInstance3D", true, false):
		original.mesh = null
	body.scale = Vector3.ONE
	# Attach distal parts first while both pivots still use model coordinates.
	if role == "player":
		_attach(model, "Photo", "RightForearm")
		for side in ["Left", "Right"]:
			_attach(model, side+"Boot", side+"Shin")
			_attach(model, side+"Shin", side+"Leg")
			_attach(model, side+"Forearm", side+"Arm")
	for joint_name in ["Torso", "Head", "LeftArm", "RightArm", "LeftLeg", "RightLeg"]:
		var joint: Node3D = body.get_node(joint_name)
		var part: MeshInstance3D = model.get_node(joint_name)
		joint.position = part.position
		part.owner = null
		part.reparent(joint, false)
		part.position = Vector3.ZERO
		part.name = "Costume"
	for detail in model.get_children():
		var pivot: Node3D = body.get_node("RightArm" if detail.name == &"Photo" else "Head")
		detail.position -= pivot.position
		detail.owner = null
		detail.reparent(pivot, false)
	scene.free()


static func _attach(model: Node3D, child_name: String, joint_name: String) -> void:
	var part: Node3D = model.get_node(child_name)
	var pivot: Node3D = model.get_node(joint_name)
	part.position -= pivot.position
	part.owner = null
	part.reparent(pivot, false)
