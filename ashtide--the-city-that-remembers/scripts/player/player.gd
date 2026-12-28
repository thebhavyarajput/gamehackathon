extends CharacterBody3D

@export var move_speed: float = 5.0
@export var gravity: float = 20.0
@export var turn_speed: float = 10.0

@onready var camera_pivot: Node3D = $CameraPivot
@onready var body_mesh: MeshInstance3D = $BodyMesh


func _ready() -> void:
	_setup_input_actions()


func _physics_process(delta: float) -> void:
	if not is_on_floor():
		velocity.y -= gravity * delta

	var input_dir: Vector2 = Input.get_vector(
		"move_left",
		"move_right",
		"move_forward",
		"move_backward"
	)

	var move_dir: Vector3 = camera_pivot.global_basis * Vector3(input_dir.x, 0.0, input_dir.y)
	move_dir.y = 0.0

	if move_dir.length() > 0.001:
		move_dir = move_dir.normalized()
		velocity.x = move_dir.x * move_speed
		velocity.z = move_dir.z * move_speed

		var target_angle: float = atan2(-move_dir.x, -move_dir.z)
		body_mesh.rotation.y = lerp_angle(body_mesh.rotation.y, target_angle, turn_speed * delta)
	else:
		velocity.x = move_toward(velocity.x, 0.0, move_speed)
		velocity.z = move_toward(velocity.z, 0.0, move_speed)

	move_and_slide()


func _setup_input_actions() -> void:
	var key_bindings: Dictionary = {
		"move_forward": KEY_W,
		"move_backward": KEY_S,
		"move_left": KEY_A,
		"move_right": KEY_D,
	}

	for action_name: String in key_bindings:
		if not InputMap.has_action(action_name):
			InputMap.add_action(action_name)
			var key_event: InputEventKey = InputEventKey.new()
			key_event.physical_keycode = key_bindings[action_name]
			InputMap.action_add_event(action_name, key_event)
