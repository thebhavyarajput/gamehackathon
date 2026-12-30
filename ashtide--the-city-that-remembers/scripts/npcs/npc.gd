class_name NPCCharacter
extends Interactable

signal talked_to(npc: NPCCharacter, interactor: PlayerController)

@export var npc_id: String = "child"
@export var npc_name: String = "Mira"
@export var body_color: Color = Color(0.35, 0.65, 0.85)
@export var visual_scale: Vector3 = Vector3.ONE

var observer: PlayerController
var skin: ShaderMaterial
var _emphasis := 0.0
var _speech_time := 0.0
var _blink_time := 0.0
var _is_talking: bool = false
var _anim_time: float = 0.0

@onready var body_mesh: Node3D = $BodyMesh
@onready var head_mesh: Node3D = $BodyMesh/Head
@onready var left_arm: Node3D = $BodyMesh/LeftArm
@onready var right_arm: Node3D = $BodyMesh/RightArm
@onready var name_label: Label3D = $NameLabel


func _ready() -> void:
	_anim_time = float(absi(get_instance_id()) % 100) * 0.1
	prompt_text = "Talk to %s" % npc_name
	name_label.text = npc_name
	preload("res://scripts/cast_model.gd").fit(body_mesh, npc_id)
	name_label.position.y = head_mesh.position.y + 0.42
	head_mesh.get_node("Speech").hide()
	head_mesh.get_node("Lids").hide()
	name_label.pixel_size = 0.0027
	_blink_time = 1.0 + fmod(_anim_time, 3.0)


func _process(delta: float) -> void:
	_blink_time -= delta
	if _blink_time < 0.0:
		_blink_time = randf_range(2.5, 5.0)
	if skin == null:
		skin = head_mesh.get_node("Costume").material_override as ShaderMaterial
	_speech_time = maxf(0.0, _speech_time - delta)
	var pace := 1.22 if npc_id == "child" else (0.83 if npc_id == "guard" else 0.96)
	_anim_time += delta * pace
	var t := _anim_time
	var speaking := minf(1.0, _speech_time * 6.0)
	_emphasis = maxf(0, _emphasis - delta * 1.65)
	if skin:
		var blink := 1.0 - smoothstep(0.015, 0.085, absf(_blink_time - 0.085))
		var syllable := absf(sin(t * 12.3 + sin(t * 5.2))) * smoothstep(-0.86, 0.2, sin(t * 4.9))
		skin.set_shader_parameter("blink", blink)
		skin.set_shader_parameter("speech", syllable * speaking)

	var yaw := 0.08 * sin(t * 0.72)
	var pitch := -0.05 if npc_id == "guard" else 0.0
	if _is_talking:
		yaw = 0.023 + sin(t * 1.8) * 0.022
		pitch = -0.009 + speaking * sin(t * 5.4) * 0.017 - sin(PI * _emphasis) * 0.039
	elif observer:
		var offset := body_mesh.to_local(observer.global_position + Vector3.UP * 1.57) - head_mesh.position
		var distance := Vector2(offset.x, offset.z).length()
		var attention := (1.0 - smoothstep(2.1, 5.3, distance)) * smoothstep(-0.3, 0.5, -offset.z)
		yaw = lerpf(yaw, clampf(atan2(-offset.x, -offset.z), -0.54, 0.54), attention)
		pitch = lerpf(pitch, clampf(atan2(offset.y, distance), -0.2, 0.25), attention)

	var weight := 1.0 - exp(-5.6 * delta)
	var breath := sin(t * 1.84)
	head_mesh.rotation.x = lerpf(head_mesh.rotation.x, pitch + breath * 0.013, weight)
	head_mesh.rotation.y = lerpf(head_mesh.rotation.y, yaw, weight)
	head_mesh.rotation.z = lerpf(head_mesh.rotation.z, sin(t * 1.2) * (0.029 if npc_id == "child" else 0.017), weight)
	$BodyMesh/Torso.position.y = breath * 0.004
	left_arm.rotation.x = 0.018 * breath + 0.037 * speaking * sin(t * 3.7)
	right_arm.rotation.x = -0.012 * breath - 0.024 * speaking * sin(t * 3.7 + 0.35)


func react_to_line(speaker: String, words: String) -> void:
	if _is_talking and speaker == npc_id:
		_speech_time = clampf(words.length() / 15.0, 1.0, 8.0)
		_emphasis = 1.0


func set_talking(talking: bool) -> void:
	_is_talking = talking
	_speech_time = 2.4 if talking else 0.0


func get_prompt_text() -> String:
	return "Talk to %s" % npc_name


func interact(interactor: Node3D) -> void:
	if interactor is PlayerController:
		talked_to.emit(self, interactor)
	super.interact(interactor)
