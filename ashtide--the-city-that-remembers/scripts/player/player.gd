class_name PlayerController
extends CharacterBody3D

@export var move_speed: float = 5.0
@export var gravity: float = 20.0
@export var turn_speed: float = 10.0

var is_in_boat: bool = false
var current_boat: Boat = null
var interaction_locked: bool = false
var _anim_time: float = 0.0

@onready var camera_pivot: Node3D = $CameraPivot
@onready var body_mesh: Node3D = $BodyMesh
@onready var collision_shape: CollisionShape3D = $CollisionShape3D
@onready var left_arm: Node3D = $BodyMesh/LeftArm
@onready var right_arm: Node3D = $BodyMesh/RightArm
@onready var left_leg: Node3D = $BodyMesh/LeftLeg
@onready var right_leg: Node3D = $BodyMesh/RightLeg
@onready var head_mesh: Node3D = $BodyMesh/Head


func _ready() -> void:
	_setup_input_actions()


func _process(delta: float) -> void:
	_animate_character(delta)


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


func _animate_character(delta: float) -> void:
	var horiz_speed: float = Vector2(velocity.x, velocity.z).length()
	var is_walking: bool = horiz_speed > 0.25 and not is_in_boat and not interaction_locked

	if is_walking:
		_anim_time += delta * 9.5
		var swing: float = sin(_anim_time) * 0.55
		left_arm.rotation.x = lerp(left_arm.rotation.x, swing, delta * 12.0)
		right_arm.rotation.x = lerp(right_arm.rotation.x, -swing, delta * 12.0)
		left_leg.rotation.x = lerp(left_leg.rotation.x, -swing * 0.9, delta * 12.0)
		right_leg.rotation.x = lerp(right_leg.rotation.x, swing * 0.9, delta * 12.0)
		body_mesh.position.y = lerp(body_mesh.position.y, absf(sin(_anim_time)) * 0.055, delta * 12.0)
		head_mesh.rotation.x = lerp(head_mesh.rotation.x, 0.04, delta * 8.0)
	else:
		_anim_time += delta * 2.2
		var breathe: float = sin(_anim_time) * 0.025
		var target_y: float = (-0.12 if is_in_boat else 0.0) + breathe
		var target_arm: float = sin(_anim_time * 0.8) * 0.04
		var talk_nod: float = sin(_anim_time * 2.0) * 0.05 if interaction_locked else 0.0
		left_arm.rotation.x = lerp(left_arm.rotation.x, target_arm, delta * 8.0)
		right_arm.rotation.x = lerp(right_arm.rotation.x, -target_arm, delta * 8.0)
		left_leg.rotation.x = lerp(left_leg.rotation.x, 0.0, delta * 8.0)
		right_leg.rotation.x = lerp(right_leg.rotation.x, 0.0, delta * 8.0)
		body_mesh.position.y = lerp(body_mesh.position.y, target_y, delta * 8.0)
		head_mesh.rotation.x = lerp(head_mesh.rotation.x, talk_nod, delta * 8.0)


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
