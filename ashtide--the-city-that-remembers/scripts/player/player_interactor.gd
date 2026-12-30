class_name PlayerInteractor
extends Area3D

const Style = preload("res://scripts/ui/harbour_style.gd")

var _current_target: Interactable = null
var _message_timer: float = 0.0

@onready var player: PlayerController = get_parent() as PlayerController
@onready var first_camera: Camera3D = $"../CameraPivot/FirstPersonCamera"
@onready var crosshair: Label = $"../InteractionHUD/Crosshair"
@onready var prompt_panel: PanelContainer = $"../InteractionHUD/PromptPanel"
@onready var prompt_label: Label = $"../InteractionHUD/PromptPanel/PromptLabel"
@onready var message_panel: PanelContainer = $"../InteractionHUD/MessagePanel"
@onready var message_label: Label = $"../InteractionHUD/MessagePanel/MessageLabel"


func _ready() -> void:
	prompt_panel.add_theme_stylebox_override("panel",Style.plate(Color("071219dc")))
	prompt_panel.offset_left = -144
	prompt_panel.offset_right = 144
	prompt_panel.offset_top = -78
	prompt_panel.offset_bottom = -36
	prompt_label.add_theme_color_override("font_color",Style.GOLD)
	message_panel.offset_top = 93
	message_panel.offset_bottom = 151
	message_panel.add_theme_stylebox_override("panel",Style.plate())
	message_label.add_theme_color_override("font_color",Style.PAPER)
	prompt_panel.visible = false
	message_panel.visible = false
	GameState.hud_message_requested.connect(_on_hud_message_requested)


func _physics_process(delta: float) -> void:
	if _message_timer > 0.0:
		_message_timer -= delta
		if _message_timer <= 0.0:
			message_panel.visible = false

	if player == null or player.interaction_locked:
		crosshair.visible = false
		_current_target = null
		prompt_panel.visible = false
		return

	if player.is_in_boat:
		crosshair.visible = false
		_current_target = null
		prompt_label.text = "E     /     Disembark"
		prompt_panel.visible = true
		return

	crosshair.visible = first_camera.current
	_current_target = _find_interaction_target()
	if _current_target != null:
		prompt_label.text = "E     /     %s" % _current_target.get_prompt_text()
		prompt_panel.visible = true
	else:
		prompt_panel.visible = false


func _unhandled_input(event: InputEvent) -> void:
	if player == null or player.interaction_locked:
		return

	if not event.is_action_pressed("interact"):
		return

	if player.is_in_boat and player.current_boat != null:
		player.current_boat.exit_boat()
	elif is_instance_valid(_current_target) and _current_target.is_inside_tree() and _current_target.can_interact():
		_current_target.interact(player)


func _find_interaction_target() -> Interactable:
	var best_target: Interactable = null
	var best_score: float = INF

	for area: Area3D in get_overlapping_areas():
		if area is Interactable and area.is_inside_tree() and area.can_interact():
			# The balcony badge overlaps the street below. Reach its platform first.
			if area is MemoryObject and area.memory_id == "melted_badge":
				if player.global_position.y < area.global_position.y - 0.05:
					continue
			var score := area.global_position.distance_squared_to(player.global_position)
			if first_camera.current:
				score = _aim_score(area)
			if score < best_score:
				best_score = score
				best_target = area

	return best_target


func _aim_score(area: Interactable) -> float:
	# The detection spheres are wider than the visible objects. Aim at the objects themselves.
	var origin := first_camera.global_position
	var forward := -first_camera.global_basis.z
	var point := area.global_position
	var tolerance := 12.0
	if area is MemoryObject:
		point = area.visual_mesh.global_position
	elif area is MemoryEmitter:
		# Keep the target above the solid pillar when its recorder disappears.
		point.y += 0.22
	elif area is NPCCharacter:
		# Allow aiming anywhere from the torso to the head.
		var height := (origin + forward * forward.dot(point - origin)).y - point.y
		point.y += clampf(height, 0.65 * area.visual_scale.y, 1.65 * area.visual_scale.y)
	elif area is BoatInteractZone:
		point.y += 0.25
		tolerance = 35.0
	var angle := forward.angle_to(point - origin)
	if angle > deg_to_rad(tolerance):
		return INF
	var ray := PhysicsRayQueryParameters3D.create(origin, point, 1, [player.get_rid()])
	var hit := get_world_3d().direct_space_state.intersect_ray(ray)
	if not hit.is_empty() and not (area is BoatInteractZone and hit.collider == area.boat):
		return INF
	return angle


func _on_hud_message_requested(text: String) -> void:
	message_label.text = text
	message_panel.visible = true
	_message_timer = 3.5
