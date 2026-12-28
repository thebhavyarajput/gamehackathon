class_name PlayerController
extends CharacterBody3D

@export var move_speed: float = 5.0
@export var gravity: float = 20.0
@export var turn_speed: float = 10.0

var is_in_boat: bool = false
var current_boat: Boat = null
var interaction_locked: bool = false

@onready var camera_pivot: Node3D = $CameraPivot
@onready var body_mesh: MeshInstance3D = $BodyMesh
@onready var collision_shape: CollisionShape3D = $CollisionShape3D


func _ready() -> void:
	_setup_input_actions()


func _physics_process(delta: float) -> void:
	if interaction_locked:
		velocity = Vector3.ZERO
		return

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


func set_in_boat(aboard: bool, boat: Boat = null) -> void:
	is_in_boat = aboard
	current_boat = boat
	collision_shape.disabled = aboard
	set_physics_process(not aboard)
	velocity = Vector3.ZERO


func _setup_input_actions() -> void:
	var key_bindings: Dictionary = {
		"move_forward": KEY_W,
		"move_backward": KEY_S,
		"move_left": KEY_A,
		"move_right": KEY_D,
		"interact": KEY_E,
		"journal": KEY_J,
	}

	for action_name: String in key_bindings:
		if not InputMap.has_action(action_name):
			InputMap.add_action(action_name)
			var key_event: InputEventKey = InputEventKey.new()
			key_event.physical_keycode = key_bindings[action_name]
			InputMap.action_add_event(action_name, key_event)

	var tab_event: InputEventKey = InputEventKey.new()
	tab_event.physical_keycode = KEY_TAB
	if not InputMap.action_has_event("journal", tab_event):
		InputMap.action_add_event("journal", tab_event)
