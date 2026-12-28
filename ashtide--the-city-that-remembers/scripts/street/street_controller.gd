class_name StreetController
extends Node3D

signal state_changed(new_state: StreetState)

enum StreetState {
	NORMAL,
	FLOOD,
	FIRE,
	UNTOUCHED,
}

const TRANSITION_DURATION: float = 1.2
const WATER_HIDDEN_Y: float = -0.15
const WATER_FLOOD_Y: float = 0.85

const STATE_SETTINGS: Dictionary = {
	StreetState.NORMAL: {
		"water_visible": false,
		"water_y": WATER_HIDDEN_Y,
		"light_color": Color(1.0, 1.0, 1.0),
		"light_energy": 0.9,
		"bg_color": Color(0.08, 0.1, 0.15),
		"ambient_color": Color(0.3, 0.32, 0.38),
		"fog_color": Color(0.1, 0.12, 0.18),
		"fog_density": 0.015,
	},
	StreetState.FLOOD: {
		"water_visible": true,
		"water_y": WATER_FLOOD_Y,
		"light_color": Color(0.55, 0.82, 1.0),
		"light_energy": 1.2,
		"bg_color": Color(0.04, 0.14, 0.2),
		"ambient_color": Color(0.18, 0.38, 0.48),
		"fog_color": Color(0.08, 0.22, 0.28),
		"fog_density": 0.035,
	},
	StreetState.FIRE: {
		"water_visible": false,
		"water_y": WATER_HIDDEN_Y,
		"light_color": Color(1.0, 0.55, 0.25),
		"light_energy": 1.3,
		"bg_color": Color(0.18, 0.07, 0.04),
		"ambient_color": Color(0.45, 0.2, 0.12),
		"fog_color": Color(0.24, 0.1, 0.06),
		"fog_density": 0.03,
	},
	StreetState.UNTOUCHED: {
		"water_visible": false,
		"water_y": WATER_HIDDEN_Y,
		"light_color": Color(1.0, 0.96, 0.88),
		"light_energy": 1.1,
		"bg_color": Color(0.14, 0.17, 0.25),
		"ambient_color": Color(0.4, 0.42, 0.48),
		"fog_color": Color(0.16, 0.18, 0.24),
		"fog_density": 0.008,
	},
}

var current_state: StreetState = StreetState.NORMAL
var _transition_tween: Tween

@onready var directional_light: DirectionalLight3D = $Lighting/DirectionalLight3D
@onready var world_environment: WorldEnvironment = $Lighting/WorldEnvironment
@onready var flood_water: MeshInstance3D = $FloodWater


func _ready() -> void:
	flood_water.visible = false
	flood_water.position.y = WATER_HIDDEN_Y


func toggle_flood() -> void:
	if current_state == StreetState.FLOOD:
		set_state(StreetState.NORMAL)
	else:
		set_state(StreetState.FLOOD)


func is_flooded() -> bool:
	return current_state == StreetState.FLOOD


func set_state(new_state: StreetState) -> void:
	if new_state == current_state:
		return

	current_state = new_state
	_apply_state(new_state)
	state_changed.emit(new_state)


func _apply_state(state: StreetState) -> void:
	var settings: Dictionary = STATE_SETTINGS[state]

	if _transition_tween and _transition_tween.is_valid():
		_transition_tween.kill()

	var show_water: bool = settings["water_visible"]
	if show_water:
		flood_water.visible = true

	_transition_tween = create_tween()
	_transition_tween.set_parallel(true)

	_transition_tween.tween_property(
		flood_water, "position:y", settings["water_y"], TRANSITION_DURATION
	)
	_transition_tween.tween_property(
		directional_light, "light_color", settings["light_color"], TRANSITION_DURATION
	)
	_transition_tween.tween_property(
		directional_light, "light_energy", settings["light_energy"], TRANSITION_DURATION
	)

	var env: Environment = world_environment.environment
	if env:
		_transition_tween.tween_property(
			env, "background_color", settings["bg_color"], TRANSITION_DURATION
		)
		_transition_tween.tween_property(
			env, "ambient_light_color", settings["ambient_color"], TRANSITION_DURATION
		)
		_transition_tween.tween_property(
			env, "fog_light_color", settings["fog_color"], TRANSITION_DURATION
		)
		_transition_tween.tween_property(
			env, "fog_density", settings["fog_density"], TRANSITION_DURATION
		)

	if not show_water:
		_transition_tween.chain().tween_callback(func() -> void:
			flood_water.visible = false
		)
