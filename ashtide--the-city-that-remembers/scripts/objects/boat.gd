class_name Boat
extends CharacterBody3D

@export var sail_speed: float = 6.0
@export var turn_speed: float = 6.0
@export var dry_y: float = 0.0
@export var flood_y: float = 1.05

const BERTH := Vector3(-0.3,0,6.5)
const CHANNEL := Vector3(-2.25,0,6.5)
const LANDING := Vector3(-2.25,1.5,-12.3)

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

	if _rider.interaction_locked:
		velocity = Vector3.ZERO
		_rider.global_position = seat_point.global_position
		return

	var input_dir: Vector2 = Input.get_vector(
		"move_left",
		"move_right",
		"move_forward",
		"move_backward"
	)

	var camera_pivot: Node3D = _rider.camera_pivot
	var move_dir := Vector3(input_dir.x, 0, input_dir.y).rotated(Vector3.UP, camera_pivot.global_rotation.y)
	var rate := 22.0 if move_dir.is_zero_approx() else 14.0
	velocity = velocity.move_toward(move_dir * sail_speed, rate * delta)
	if not move_dir.is_zero_approx():
		var target_angle := atan2(-move_dir.x, -move_dir.z)
		rotation.y = lerp_angle(rotation.y, target_angle, 1.0 - exp(-turn_speed * delta))

	velocity.y = 0.0
	move_and_slide()
	position.y = flood_y
	_rider.global_position = seat_point.global_position


func is_player_aboard() -> bool:
	return _player_aboard


func board_boat(player: PlayerController) -> void:
	if not is_flooded or _player_aboard:
		return
	if _float_tween and _float_tween.is_running():
		reset_berth()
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
		var landing := exit_point.global_position
		if is_flooded and global_position.distance_to(LANDING) < 3.25:
			landing = LANDING
		_rider.global_position = landing
		_rider.set_in_boat(false, null)
		_rider = null


func reset_berth() -> void:
	if _float_tween and _float_tween.is_valid():
		_float_tween.kill()
	velocity = Vector3.ZERO
	rotation.y = 0
	position = CHANNEL + Vector3.UP*flood_y if is_flooded else BERTH + Vector3.UP*dry_y


func set_flooded(flooded: bool) -> void:
	is_flooded = flooded
	if not flooded and _player_aboard:
		exit_boat()

	if _float_tween and _float_tween.is_valid():
		_float_tween.kill()

	# Float clear of both pedestals. Keep the central walking route open when dry.
	var target := CHANNEL + Vector3.UP*flood_y if flooded else BERTH + Vector3.UP*dry_y
	rotation.y = 0
	_float_tween = create_tween()
	_float_tween.tween_property(self, "position", target, 1.2)
