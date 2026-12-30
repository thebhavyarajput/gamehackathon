class_name StreetController
extends Node3D

signal state_changed(new_state: StreetState)
signal transformation_impact(intensity: float, duration: float)

enum StreetState {
	NORMAL,
	FLOOD,
	FIRE,
	UNTOUCHED,
}

const TRANSITION_DURATION: float = 1.25
const WATER_HIDDEN_Y: float = -0.2
const WATER_FLOOD_Y: float = 1.05
const DOOR_CLOSED_Y: float = 1.7
const DOOR_OPEN_Y: float = 4.9
const WALL_UP_Y: float = 2.0
const WALL_FALL_Y: float = -1.6
const SFX_DIR: String = "res://assets/audio/sfx/"

const STATE_SETTINGS: Dictionary = {
	StreetState.NORMAL: {
		"water_visible": false,
		"water_y": WATER_HIDDEN_Y,
		"light_color": Color(0.78, 0.84, 0.94),
		"light_energy": 0.95,
		"bg_color": Color(0.075, 0.115, 0.23),
		"ambient_color": Color(0.34, 0.40, 0.55),
		"fog_color": Color(0.14, 0.20, 0.35),
		"fog_density": 0.023,
		"sfx": "",
	},
	StreetState.FLOOD: {
		"water_visible": true,
		"water_y": WATER_FLOOD_Y,
		"light_color": Color(0.55, 0.82, 1.0),
		"light_energy": 1.2,
		"bg_color": Color(0.04, 0.14, 0.2),
		"ambient_color": Color(0.18, 0.38, 0.48),
		"fog_color": Color(0.07, 0.22, 0.28),
		"fog_density": 0.032,
		"sfx": "sfx_flood.wav",
	},
	StreetState.FIRE: {
		"water_visible": false,
		"water_y": WATER_HIDDEN_Y,
		"light_color": Color(1.0, 0.42, 0.14),
		"light_energy": 1.4,
		"bg_color": Color(0.17, 0.06, 0.04),
		"ambient_color": Color(0.46, 0.18, 0.1),
		"fog_color": Color(0.24, 0.1, 0.06),
		"fog_density": 0.028,
		"sfx": "sfx_fire.wav",
	},
	StreetState.UNTOUCHED: {
		"water_visible": false,
		"water_y": WATER_HIDDEN_Y,
		"light_color": Color(1.0, 0.88, 0.63),
		"light_energy": 1.2,
		"bg_color": Color(0.11, 0.15, 0.25),
		"ambient_color": Color(0.42, 0.45, 0.54),
		"fog_color": Color(0.13, 0.17, 0.24),
		"fog_density": 0.007,
		"sfx": "sfx_untouched.wav",
	},
}

var current_state: StreetState = StreetState.NORMAL
var _transition_tween: Tween
var _water_time: float = 0.0
var _is_transitioning: bool = false

@onready var directional_light: DirectionalLight3D = $Lighting/DirectionalLight3D
@onready var world_environment: WorldEnvironment = $Lighting/WorldEnvironment
@onready var flood_water: MeshInstance3D = $FloodWater
@onready var east_alley_wall: CSGBox3D = $EastLabAlcove/EastAlleyWall
@onready var east_alley_rubble: Node3D = $EastLabAlcove/EastAlleyRubble
@onready var fire_effects: Node3D = $FireEffects
@onready var west_power_door: CSGBox3D = $WestLabAlcove/WestPowerDoor
@onready var door_status_light: OmniLight3D = $WestLabAlcove/DoorStatusLight
@onready var untouched_lights: Node3D = $UntouchedLights
@onready var rain_particles: CPUParticles3D = $RainParticles
@onready var ember_particles: CPUParticles3D = $EmberParticles
@onready var transform_sfx: AudioStreamPlayer = $TransformSFX


func _ready() -> void:
	flood_water.visible = false
	flood_water.position.y = WATER_HIDDEN_Y
	east_alley_rubble.visible = false
	fire_effects.visible = false
	untouched_lights.visible = false
	rain_particles.emitting = false
	ember_particles.emitting = false
	door_status_light.light_color = Color(1.0, 0.2, 0.2)


func _process(delta: float) -> void:
	if current_state == StreetState.FLOOD and flood_water.visible and not _is_transitioning:
		_water_time += delta
		flood_water.position.y = WATER_FLOOD_Y + sin(_water_time * 1.4) * 0.035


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

	var is_flood: bool = (state == StreetState.FLOOD)
	var is_fire: bool = (state == StreetState.FIRE)
	var is_untouched: bool = (state == StreetState.UNTOUCHED)

	rain_particles.emitting = is_flood
	ember_particles.emitting = is_fire
	fire_effects.visible = is_fire
	east_alley_rubble.visible = is_fire
	east_alley_wall.use_collision = not is_fire

	untouched_lights.visible = is_untouched
	west_power_door.use_collision = not is_untouched
	door_status_light.light_color = Color(0.2, 1.0, 0.35) if is_untouched else Color(1.0, 0.2, 0.2)
	var target_door_y: float = DOOR_OPEN_Y if is_untouched else DOOR_CLOSED_Y

	_play_sfx(settings["sfx"])
	if is_fire:
		transformation_impact.emit(0.22, 0.55)
	elif is_flood:
		transformation_impact.emit(0.14, 0.45)
	elif is_untouched:
		transformation_impact.emit(0.08, 0.3)

	_is_transitioning = true
	_transition_tween = create_tween()
	_transition_tween.set_parallel(true)

	# Falling / rising East Alley wall animation
	if is_fire:
		east_alley_wall.visible = true
		_transition_tween.tween_property(east_alley_wall, "position:y", WALL_FALL_Y, 0.85)
		_transition_tween.tween_property(east_alley_wall, "rotation:z", -0.25, 0.85)
	else:
		east_alley_wall.visible = true
		_transition_tween.tween_property(east_alley_wall, "position:y", WALL_UP_Y, 0.7)
		_transition_tween.tween_property(east_alley_wall, "rotation:z", 0.0, 0.7)

	_transition_tween.tween_property(
		flood_water, "position:y", settings["water_y"], TRANSITION_DURATION
	)
	_transition_tween.tween_property(
		west_power_door, "position:y", target_door_y, 0.85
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

	_transition_tween.chain().tween_callback(func() -> void:
		_is_transitioning = false
		if not show_water:
			flood_water.visible = false
		if is_fire:
			east_alley_wall.visible = false
	)


func _play_sfx(filename: String) -> void:
	if filename.is_empty():
		return
	var path: String = "%s%s" % [SFX_DIR, filename]
	if not ResourceLoader.exists(path):
		return
	var stream_res: AudioStream = load(path) as AudioStream
	if stream_res == null:
		return
	transform_sfx.stop()
	transform_sfx.stream = stream_res
	transform_sfx.volume_db = -4.0
	transform_sfx.play()
