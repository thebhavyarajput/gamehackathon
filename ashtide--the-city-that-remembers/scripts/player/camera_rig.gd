extends Node3D

@export var min_pitch_degrees: float = -60.0
@export var max_pitch_degrees: float = 25.0

var _shake_intensity: float = 0.0
var _shake_time_left: float = 0.0
var _base_camera_pos: Vector3 = Vector3.ZERO

@onready var spring_arm: SpringArm3D = $SpringArm3D
@onready var camera: Camera3D = $SpringArm3D/Camera3D
@onready var player: PlayerController = get_parent() as PlayerController


func _ready() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	_base_camera_pos = camera.position
	if player is CollisionObject3D:
		spring_arm.add_excluded_object(player.get_rid())


func _process(delta: float) -> void:
	if _shake_time_left > 0.0:
		_shake_time_left -= delta
		camera.position = _base_camera_pos + Vector3(
			randf_range(-_shake_intensity, _shake_intensity),
			randf_range(-_shake_intensity, _shake_intensity),
			0.0
		)
	else:
		camera.position = _base_camera_pos


func shake(intensity: float, duration: float) -> void:
	_shake_intensity = intensity
	_shake_time_left = duration


func _unhandled_input(event: InputEvent) -> void:
	if player != null and player.interaction_locked:
		return

	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		if Input.mouse_mode != Input.MOUSE_MODE_CAPTURED:
			Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
			return

	if event.is_action_pressed("ui_cancel"):
		if Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
			Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
		else:
			Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
		return

	if event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		var sens: float = GameState.mouse_sensitivity
		rotation.y -= event.relative.x * sens
		rotation.x -= event.relative.y * sens
		rotation.x = clampf(
			rotation.x,
			deg_to_rad(min_pitch_degrees),
			deg_to_rad(max_pitch_degrees)
		)
