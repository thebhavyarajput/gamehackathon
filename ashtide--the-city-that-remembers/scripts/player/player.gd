class_name PlayerController
extends CharacterBody3D

@export var move_speed: float = 5.0
@export var gravity: float = 20.0
@export var turn_speed: float = 10.0

var is_in_boat: bool = false
var current_boat: Boat = null
var interaction_locked: bool = false
var _anim_time := 0.0
var _phase := 0.0
var head_motion := Vector2.ZERO
var _pace := 0.0
var _slope := 0.0
var _drive := 0.0
const WALK_SPEED := 1.8
var _speed := 0.0
var _stride := 0.0
var _seat := 0.0
var _bank := 0.0
signal footfall(point: Vector3)
var _coat: ShaderMaterial
var sprint_blend := 0.0
const RUN_SPEED := 6.8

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
	preload("res://scripts/cast_model.gd").fit(body_mesh, "player")
	$BodyMesh/RightArm/Costume/RightForearm/Photo.visible = GameState.has_memory("wet_photo")
	GameState.memory_collected.connect(_on_memory_collected)


func _on_memory_collected(id: String) -> void:
	if id == "wet_photo":
		$BodyMesh/RightArm/Costume/RightForearm/Photo.show()


func _process(delta: float) -> void:
	_animate_character(delta)


func _physics_process(delta: float) -> void:
	if interaction_locked:
		_speed = 0.0
		_drive = 0.0
		_bank = 0.0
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

	var direction := Vector3(input_dir.x, 0, input_dir.y).rotated(Vector3.UP, camera_pivot.global_rotation.y)
	var speed := RUN_SPEED if Input.is_action_pressed("sprint") else move_speed
	if Input.is_action_pressed("walk"):
		speed = WALK_SPEED
	var planar := Vector3(velocity.x, 0, velocity.z)
	var previous_speed := planar.length()
	var braking := direction.is_zero_approx() or direction.dot(planar) < 0
	planar = planar.move_toward(direction * speed, (43.0 if braking else 23.0) * delta)
	_drive = lerpf(_drive, clampf((planar.length()-previous_speed)/(23.0*delta),-1,1),1.0-exp(-10.0*delta))
	velocity.x = planar.x
	velocity.z = planar.z
	var turn := 0.0
	if not direction.is_zero_approx():
		turn = angle_difference(body_mesh.rotation.y, atan2(-direction.x, -direction.z))
		body_mesh.rotation.y += turn * (1.0 - exp(-turn_speed * delta))
	_bank = lerpf(_bank, clampf(turn, -1, 1), 1.0 - exp(-9.0 * delta))
	move_and_slide()
	# Only advance footfalls for actual ground travel, including sliding along walls.
	var travel := get_position_delta()
	var distance := Vector2(travel.x, travel.z).length()
	_speed = distance / delta
	var normal := get_floor_normal() if is_on_floor() else Vector3.UP
	_slope = lerpf(_slope, normal.dot(body_mesh.global_basis.z), 1.0-exp(-12.0*delta))
	var previous := _phase
	_phase = fmod(_phase + distance / _cycle_length(_speed), 1.0)
	if is_on_floor() and _speed > 1.0 and (previous > _phase or (previous < 0.5 and _phase >= 0.5)):
		var side := -0.12 if _phase < 0.5 else 0.12
		var contact := Vector3(side,0.03,-0.39)
		footfall.emit(global_position + Basis(Vector3.UP,body_mesh.rotation.y) * contact)


func _cycle_length(speed: float) -> float:
	var jog := smoothstep(WALK_SPEED, move_speed, speed)
	return lerpf(1.48,2.65,jog) + 0.61 * smoothstep(move_speed,RUN_SPEED,speed)


func set_in_boat(aboard: bool, boat: Boat = null) -> void:
	_speed = 0.0
	_drive = 0.0
	_bank = 0.0
	_slope = 0.0
	is_in_boat = aboard
	current_boat = boat
	collision_shape.disabled = aboard
	set_physics_process(not aboard)
	velocity = Vector3.ZERO


func _animate_character(delta: float) -> void:
	_anim_time += delta
	var speed := 0.0 if is_in_boat or interaction_locked else _speed
	var weight := 1.0 - exp(-14.0 * delta)
	_stride = lerpf(_stride, smoothstep(0.0, WALK_SPEED, speed), weight)
	_pace = lerpf(_pace, speed, weight)
	sprint_blend = lerpf(sprint_blend, smoothstep(move_speed, RUN_SPEED, speed), weight)
	_seat = lerpf(_seat, float(is_in_boat), weight)
	if is_in_boat and current_boat:
		body_mesh.global_rotation.y = current_boat.global_rotation.y
	var breath := sin(_anim_time * 1.84) * (1.0 - _stride)
	var jog := smoothstep(WALK_SPEED, move_speed, _pace)
	var lean := (-0.025 - 0.05*jog - 0.066*sprint_blend - 0.085*_drive - 0.32*_slope) * _stride
	var contact := lerpf(0.56,0.34,jog) - 0.046*sprint_blend
	var step_angle := TAU * (_phase - contact * 0.5)
	var sway := cos(step_angle) * _stride
	var bounce := 0.011 + 0.008*jog + 0.007*sprint_blend
	head_motion = Vector2(sway*0.022,-cos(step_angle*2.0)*bounce*_stride)
	body_mesh.rotation.x = lean
	body_mesh.rotation.z = (_bank * 0.09 * _stride) + sway * 0.015
	# Lean around the pelvis, keeping the hip above the supporting foot.
	body_mesh.position.z = -sin(lean) * left_leg.position.y
	body_mesh.position.x = -sway * lerpf(0.038,0.012,jog)
	var drop := lerpf(0.066,0.102,jog) + 0.019*sprint_blend
	var compression := lerpf(-0.029,0.028,jog) * cos(step_angle*2.0)
	body_mesh.position.y = -0.826*_seat + (compression - drop)*_stride
	$BodyMesh/Torso.position.y = breath * 0.004
	$BodyMesh/Torso.rotation.y = -sin(step_angle) * _stride * 0.088
	head_mesh.rotation.x = -lean * 0.78 + 0.014 * breath
	head_mesh.rotation.y = _bank * _stride * 0.23
	_pose(left_leg,left_arm,"Left",_phase,contact,breath,jog)
	_pose(right_leg,right_arm,"Right",fmod(_phase+0.5,1.0),contact,-breath,jog)
	if not _coat:
		_coat = $BodyMesh/Torso/Costume.material_override as ShaderMaterial
	if _coat:
		_coat.set_shader_parameter("motion", Vector3(step_angle, _stride * (0.4+0.6*jog) + sprint_blend * 0.3, _seat))


func _pose(leg: Node3D, arm: Node3D, side: String, phase: float, contact: float, breath: float, jog: float) -> void:
	var shin: Node3D = leg.get_node("Costume/"+side+"Shin")
	var boot: Node3D = shin.get_node(side+"Boot")
	# The planted foot travels backwards at character speed. Recover it in an arc.
	var swing := clampf((phase-contact)/(1.0-contact),0.0,1.0)
	var progress := phase/contact if phase <= contact else 1.0-smoothstep(0.0,1.0,swing)
	var reach := (0.5-progress)*_cycle_length(_pace)*contact*_stride
	var lift := sin(PI*swing) * _stride
	var height := lift * (0.078+0.17*jog+0.105*sprint_blend) * (1.0+0.36*cos(PI*swing))
	var upper := -shin.position.y
	var lower := -boot.position.y
	var down := upper+lower+body_mesh.position.y+0.826*_seat-height-reach*_slope
	var radius := clampf(Vector2(reach,down).length(),absf(upper-lower)+0.001,upper+lower)
	# Solve hip, knee and ankle from the two actual bone lengths.
	var knee := acos(clampf((radius*radius-upper*upper-lower*lower)/(2.0*upper*lower),-1,1))
	var hip := atan2(reach,down) + atan2(lower*sin(knee),upper+lower*cos(knee))
	leg.rotation.x = lerpf(hip-body_mesh.rotation.x,1.84,_seat)
	shin.rotation.x = lerpf(-knee,-2.13,_seat)
	boot.rotation.x = lerpf(knee-hip-lift*0.52+atan(_slope),0.22,_seat)
	var counter := sin(TAU*(phase-contact*0.5))*_stride
	arm.rotation.x = counter*(0.27+0.24*jog) - (0.14+0.14*jog)*_stride + breath*0.026 + _seat*0.32
	arm.get_node("Costume/"+side+"Forearm").rotation.x = (0.25+0.35*jog)*_stride + 0.39*sprint_blend + 0.65*_seat


func _setup_input_actions() -> void:
	var key_bindings: Dictionary = {
		"move_forward": KEY_W,
		"sprint": KEY_SHIFT,
		"walk": KEY_C,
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
