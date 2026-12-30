extends Node3D

const Style = preload("res://scripts/ui/harbour_style.gd")

@export var min_pitch_degrees: float = -60.0
@export var max_pitch_degrees: float = 25.0

var _shake_intensity: float = 0.0
var _shake_time_left: float = 0.0
@onready var third_person_height: float = position.y
@onready var first_camera: Camera3D = $FirstPersonCamera
@onready var view_button: Button = $"../InteractionHUD/ViewButton"

@onready var spring_arm: SpringArm3D = $SpringArm3D
@onready var camera: Camera3D = $SpringArm3D/Camera3D
@onready var player: PlayerController = get_parent() as PlayerController


@onready var base_fov := camera.fov
@onready var eye_fov := first_camera.fov
var _shake_duration := 0.0


func _ready() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	view_button.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_RIGHT)
	view_button.offset_left = -192
	view_button.offset_right = -24
	view_button.offset_top = -60
	view_button.offset_bottom = -18
	view_button.text = "V    FIRST PERSON"
	Style.action(view_button)
	view_button.add_theme_font_size_override("font_size",13)
	view_button.add_theme_stylebox_override("normal",StyleBoxEmpty.new())
	view_button.pressed.connect(_toggle_view)
	if player is CollisionObject3D:
		spring_arm.add_excluded_object(player.get_rid())


func _toggle_view() -> void:
	if player.interaction_locked:
		return
	var first_person := not first_camera.current
	player.body_mesh.visible = not first_person
	position.y = 1.62 if first_person else third_person_height
	if first_person:
		first_camera.make_current()
		view_button.text = "V    THIRD PERSON"
	else:
		camera.make_current()
		view_button.text = "V    FIRST PERSON"
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED


func _process(delta: float) -> void:
	view_button.visible = not player.interaction_locked
	var height := 1.62 if first_camera.current else third_person_height
	var seat_drop := 0.82 if first_camera.current else 0.44
	position.y = lerpf(position.y, height - (seat_drop if player.is_in_boat else 0.0), 1.0 - exp(-9.0 * delta))
	var boost := player.sprint_blend * GameState.camera_motion
	camera.fov = lerpf(camera.fov, base_fov + boost * 5.0, 1.0 - exp(-7.0 * delta))
	first_camera.fov = lerpf(first_camera.fov, eye_fov + boost * 2.0, 1.0 - exp(-7.0 * delta))
	# Keep the spring arm in control of the third-person camera's position.
	var active_camera := first_camera if first_camera.current else camera
	if _shake_time_left > 0.0:
		_shake_time_left = maxf(0, _shake_time_left - delta)
		var t := _shake_duration - _shake_time_left
		var envelope := _shake_intensity * pow(_shake_time_left / _shake_duration, 2)
		active_camera.h_offset = envelope * sin(t * 54.0)
		active_camera.v_offset = envelope * sin(t * 73.0)
	else:
		active_camera.h_offset = 0.0
		active_camera.v_offset = 0.0
	if first_camera.current:
		first_camera.h_offset += player.head_motion.x * GameState.camera_motion
		first_camera.v_offset += player.head_motion.y * GameState.camera_motion


func shake(intensity: float, duration: float) -> void:
	_shake_intensity = intensity
	_shake_duration = duration
	_shake_time_left = duration


func _unhandled_input(event: InputEvent) -> void:
	if player != null and player.interaction_locked:
		return

	if event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_V:
		_toggle_view()
		get_viewport().set_input_as_handled()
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
