class_name Boat
extends CharacterBody3D

@export var sail_speed: float = 6.0
@export var turn_speed: float = 6.0
@export var dry_y: float = 0.0
@export var flood_y: float = 1.05

var is_flooded: bool = false
var _player_aboard: bool = false
var _rider: PlayerController = null
var _float_tween: Tween

@onready var seat_point: Marker3D = $SeatPoint
@onready var exit_point: Marker3D = $ExitPoint


func _ready() -> void:
	position.y = dry_y


func _physics_process(delta: float) -> void:
	if not _player_aboard or _rider == null:
		return

	var input_dir: Vector2 = Input.get_vector(
		"move_left",
		"move_right",
		"move_forward",
		"move_backward"
	)

	var camera_pivot: Node3D = _rider.camera_pivot
	var move_dir: Vector3 = camera_pivot.global_basis * Vector3(input_dir.x, 0.0, input_dir.y)
	move_dir.y = 0.0

	if move_dir.length() > 0.001:
		move_dir = move_dir.normalized()
		velocity.x = move_dir.x * sail_speed
		velocity.z = move_dir.z * sail_speed

		var target_angle: float = atan2(-move_dir.x, -move_dir.z)
		rotation.y = lerp_angle(rotation.y, target_angle, turn_speed * delta)
	else:
		velocity.x = move_toward(velocity.x, 0.0, sail_speed)
		velocity.z = move_toward(velocity.z, 0.0, sail_speed)

	velocity.y = 0.0
	move_and_slide()
	position.y = flood_y
	_rider.global_position = seat_point.global_position


func is_player_aboard() -> bool:
	return _player_aboard


func board_boat(player: PlayerController) -> void:
	if not is_flooded or _player_aboard:
		return
	_rider = player
	_player_aboard = true
	_rider.set_in_boat(true, self)
	_rider.global_position = seat_point.global_position


func exit_boat() -> void:
	if not _player_aboard:
		return
	_player_aboard = false
	velocity = Vector3.ZERO
	if _rider != null:
		_rider.global_position = exit_point.global_position
		_rider.set_in_boat(false, null)
		_rider = null


func set_flooded(flooded: bool) -> void:
	is_flooded = flooded
	if not flooded and _player_aboard:
		exit_boat()

	if _float_tween and _float_tween.is_valid():
		_float_tween.kill()

	var target_y: float = flood_y if flooded else dry_y
	_float_tween = create_tween()
	_float_tween.tween_property(self, "position:y", target_y, 1.2)
