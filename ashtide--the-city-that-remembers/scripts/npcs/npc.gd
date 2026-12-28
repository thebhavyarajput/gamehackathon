class_name NPCCharacter
extends Interactable

signal talked_to(npc: NPCCharacter, interactor: PlayerController)

@export var npc_id: String = "child"
@export var npc_name: String = "Mira"
@export var body_color: Color = Color(0.35, 0.65, 0.85)
@export var visual_scale: Vector3 = Vector3.ONE

@onready var body_mesh: MeshInstance3D = $BodyMesh
@onready var name_label: Label3D = $NameLabel


func _ready() -> void:
	prompt_text = "Talk to %s" % npc_name
	name_label.text = npc_name
	body_mesh.scale = visual_scale
	body_mesh.position.y = 0.85 * visual_scale.y
	name_label.position.y = 1.7 * visual_scale.y + 0.35
	var mat: StandardMaterial3D = StandardMaterial3D.new()
	mat.albedo_color = body_color
	body_mesh.material_override = mat


func get_prompt_text() -> String:
	return "Talk to %s" % npc_name


func interact(interactor: Node3D) -> void:
	if interactor is PlayerController:
		talked_to.emit(self, interactor)
	super.interact(interactor)
