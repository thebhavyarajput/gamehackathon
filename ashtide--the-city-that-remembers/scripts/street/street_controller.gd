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
const WATER_HIDDEN_Y: float = -0.2
const WATER_FLOOD_Y: float = 1.05
const DOOR_CLOSED_Y: float = 1.7
const DOOR_OPEN_Y: float = 4.9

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
		"fog_density": 0.032,
	},
	StreetState.FIRE: {
		"water_visible": false,
		"water_y": WATER_HIDDEN_Y,
		"light_color": Color(1.0, 0.52, 0.24),
		"light_energy": 1.35,
		"bg_color": Color(0.18, 0.06, 0.03),
		"ambient_color": Color(0.45, 0.18, 0.1),
		"fog_color": Color(0.24, 0.09, 0.05),
		"fog_density": 0.028,
	},
	StreetState.UNTOUCHED: {
		"water_visible": false,
		"water_y": WATER_HIDDEN_Y,
		"light_color": Color(1.0, 0.96, 0.88),
		"light_energy": 1.15,
		"bg_color": Color(0.14, 0.18, 0.28),
		"ambient_color": Color(0.42, 0.45, 0.52),
		"fog_color": Color(0.16, 0.19, 0.26),
		"fog_density": 0.006,
	},
}

var current_state: StreetState = StreetState.NORMAL
var _transition_tween: Tween

@onready var directional_light: DirectionalLight3D = $Lighting/DirectionalLight3D
@onready var world_environment: WorldEnvironment = $Lighting/WorldEnvironment
@onready var flood_water: MeshInstance3D = $FloodWater
@onready var east_alley_wall: CSGBox3D = $EastLabAlcove/EastAlleyWall
@onready var east_alley_rubble: Node3D = $EastLabAlcove/EastAlleyRubble
@onready var fire_effects: Node3D = $FireEffects
@onready var west_power_door: CSGBox3D = $WestLabAlcove/WestPowerDoor
@onready var door_status_light: OmniLight3D = $WestLabAlcove/DoorStatusLight
@onready var untouched_lights: Node3D = $UntouchedLights


func _ready() -> void:
	flood_water.visible = false
	flood_water.position.y = WATER_HIDDEN_Y
	east_alley_rubble.visible = false
	fire_effects.visible = false
	untouched_lights.visible = false
	door_status_light.light_color = Color(1.0, 0.2, 0.2)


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

	var is_fire: bool = (state == StreetState.FIRE)
	var is_untouched: bool = (state == StreetState.UNTOUCHED)

	# Fire collapsed wall
	east_alley_wall.visible = not is_fire
	east_alley_wall.use_collision = not is_fire
	east_alley_rubble.visible = is_fire
	fire_effects.visible = is_fire

	# Untouched streetlamps and power door
	untouched_lights.visible = is_untouched
	west_power_door.use_collision = not is_untouched
	door_status_light.light_color = Color(0.2, 1.0, 0.35) if is_untouched else Color(1.0, 0.2, 0.2)
	var target_door_y: float = DOOR_OPEN_Y if is_untouched else DOOR_CLOSED_Y

	_transition_tween = create_tween()
	_transition_tween.set_parallel(true)

	_transition_tween.tween_property(
		flood_water, "position:y", settings["water_y"], TRANSITION_DURATION
	)
	_transition_tween.tween_property(
		west_power_door, "position:y", target_door_y, 0.8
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
