class_name MemoryObject
extends Interactable

@export var memory_id: String = "wet_photo"
@export var display_name: String = "Wet Photo"
@export var object_color: Color = Color(0.45, 0.82, 1.0)
@export var required_memory_id: String = ""
@export var locked_message: String = "Locked: Search the West Power Room first."

var _collected: bool = false

@onready var visual_mesh: MeshInstance3D = $VisualMesh
@onready var glow_light: OmniLight3D = $GlowLight


func _ready() -> void:
	_apply_visual_color()
	_refresh_state()
	GameState.memory_collected.connect(_on_any_memory_collected)


func get_prompt_text() -> String:
	if _is_locked():
		return "Examine Locked Pillar"
	return "Pick up %s" % display_name


func can_interact() -> bool:
	return not _collected


func interact(interactor: Node3D) -> void:
	if _collected:
		return

	if _is_locked():
		GameState.show_hud_message(locked_message)
		return

	if GameState.collect_memory(memory_id):
		_collected = true
		_refresh_state()
		_play_pickup_sound()
		super.interact(interactor)


func _play_pickup_sound() -> void:
	var path: String = "res://assets/audio/sfx/sfx_pickup.wav"
	if not ResourceLoader.exists(path):
		return
	var stream_res: AudioStream = load(path) as AudioStream
	if stream_res == null:
		return
	var sfx: AudioStreamPlayer = AudioStreamPlayer.new()
	sfx.stream = stream_res
	sfx.volume_db = -5.0
	get_tree().current_scene.add_child(sfx)
	sfx.finished.connect(sfx.queue_free)
	sfx.play()


func _is_locked() -> bool:
	return required_memory_id != "" and not GameState.has_memory(required_memory_id)


func _refresh_state() -> void:
	_collected = GameState.has_memory(memory_id)
	visual_mesh.visible = not _collected
	if _collected:
		glow_light.visible = false
	elif _is_locked():
		glow_light.light_color = Color(0.4, 0.4, 0.45)
		glow_light.light_energy = 0.4
	else:
		glow_light.light_color = object_color
		glow_light.light_energy = 1.4
		glow_light.visible = true


func _apply_visual_color() -> void:
	var mat: StandardMaterial3D = StandardMaterial3D.new()
	mat.albedo_color = object_color
	mat.emission_enabled = true
	mat.emission = object_color
	mat.emission_energy_multiplier = 0.7
	visual_mesh.material_override = mat


func _on_any_memory_collected(_id: String) -> void:
	_refresh_state()
