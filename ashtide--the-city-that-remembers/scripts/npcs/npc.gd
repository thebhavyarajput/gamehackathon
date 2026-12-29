class_name NPCCharacter
extends Interactable

signal talked_to(npc: NPCCharacter, interactor: PlayerController)

@export var npc_id: String = "child"
@export var npc_name: String = "Mira"
@export var body_color: Color = Color(0.35, 0.65, 0.85)
@export var visual_scale: Vector3 = Vector3.ONE

var _is_talking: bool = false
var _anim_time: float = 0.0

@onready var body_mesh: Node3D = $BodyMesh
@onready var torso_mesh: MeshInstance3D = $BodyMesh/Torso
@onready var head_mesh: Node3D = $BodyMesh/Head
@onready var left_arm: Node3D = $BodyMesh/LeftArm
@onready var right_arm: Node3D = $BodyMesh/RightArm
@onready var left_arm_mesh: MeshInstance3D = $BodyMesh/LeftArm/Mesh
@onready var right_arm_mesh: MeshInstance3D = $BodyMesh/RightArm/Mesh
@onready var name_label: Label3D = $NameLabel


func _ready() -> void:
	_anim_time = float(absi(get_instance_id()) % 100) * 0.1
	prompt_text = "Talk to %s" % npc_name
	name_label.text = npc_name
	body_mesh.scale = visual_scale
	name_label.position.y = 1.82 * visual_scale.y + 0.3
	var mat: StandardMaterial3D = StandardMaterial3D.new()
	mat.albedo_color = body_color
	mat.roughness = 0.85
	torso_mesh.material_override = mat
	left_arm_mesh.material_override = mat
	right_arm_mesh.material_override = mat


func _process(delta: float) -> void:
	if _is_talking:
		_anim_time += delta * 5.0
		body_mesh.position.y = sin(_anim_time * 0.6) * 0.03
		head_mesh.rotation.x = sin(_anim_time * 1.1) * 0.09
		head_mesh.rotation.y = sin(_anim_time * 0.5) * 0.08
		left_arm.rotation.x = lerp(left_arm.rotation.x, -0.35 + sin(_anim_time) * 0.18, delta * 8.0)
		right_arm.rotation.x = lerp(right_arm.rotation.x, -0.28 + cos(_anim_time * 0.9) * 0.16, delta * 8.0)
	else:
		_anim_time += delta * 1.8
		body_mesh.position.y = sin(_anim_time) * 0.025
		head_mesh.rotation.x = lerp(head_mesh.rotation.x, sin(_anim_time * 0.5) * 0.03, delta * 6.0)
		head_mesh.rotation.y = lerp(head_mesh.rotation.y, sin(_anim_time * 0.35) * 0.12, delta * 4.0)
		left_arm.rotation.x = lerp(left_arm.rotation.x, sin(_anim_time * 0.7) * 0.04, delta * 6.0)
		right_arm.rotation.x = lerp(right_arm.rotation.x, -sin(_anim_time * 0.7) * 0.04, delta * 6.0)


func set_talking(talking: bool) -> void:
	_is_talking = talking


func get_prompt_text() -> String:
	return "Talk to %s" % npc_name


func interact(interactor: Node3D) -> void:
	if interactor is PlayerController:
		talked_to.emit(self, interactor)
	super.interact(interactor)
