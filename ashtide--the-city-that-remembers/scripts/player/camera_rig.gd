extends Node3D

@export var mouse_sensitivity: float = 0.003
@export var min_pitch_degrees: float = -60.0
@export var max_pitch_degrees: float = 25.0

@onready var spring_arm: SpringArm3D = $SpringArm3D
@onready var player: PlayerController = get_parent() as PlayerController


func _ready() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	if player is CollisionObject3D:
		spring_arm.add_excluded_object(player.get_rid())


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
		rotation.y -= event.relative.x * mouse_sensitivity
		rotation.x -= event.relative.y * mouse_sensitivity
		rotation.x = clampf(
			rotation.x,
			deg_to_rad(min_pitch_degrees),
			deg_to_rad(max_pitch_degrees)
		)
