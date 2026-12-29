class_name PlayerInteractor
extends Area3D

var _current_target: Interactable = null
var _message_timer: float = 0.0

@onready var player: PlayerController = get_parent() as PlayerController
@onready var prompt_panel: PanelContainer = $"../InteractionHUD/PromptPanel"
@onready var prompt_label: Label = $"../InteractionHUD/PromptPanel/PromptLabel"
@onready var message_panel: PanelContainer = $"../InteractionHUD/MessagePanel"
@onready var message_label: Label = $"../InteractionHUD/MessagePanel/MessageLabel"


func _ready() -> void:
	prompt_panel.visible = false
	message_panel.visible = false
	GameState.hud_message_requested.connect(_on_hud_message_requested)


func _physics_process(delta: float) -> void:
	if _message_timer > 0.0:
		_message_timer -= delta
		if _message_timer <= 0.0:
			message_panel.visible = false

	if player == null or player.interaction_locked:
		_current_target = null
		prompt_panel.visible = false
		return

	if player.is_in_boat:
		_current_target = null
		prompt_label.text = "[E] Stand Up"
		prompt_panel.visible = true
		return

	_current_target = _find_closest_interactable()
	if _current_target != null:
		prompt_label.text = "[E] %s" % _current_target.get_prompt_text()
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
	elif _current_target != null and _current_target.can_interact():
		_current_target.interact(player)


func _find_closest_interactable() -> Interactable:
	var best_target: Interactable = null
	var best_dist_sq: float = INF

	for area: Area3D in get_overlapping_areas():
		if area is Interactable and area.can_interact():
			# The balcony badge overlaps the street below. Reach its platform first.
			if area is MemoryObject and area.memory_id == "melted_badge":
				if player.global_position.y < area.global_position.y - 0.05:
					continue
			var dist_sq: float = area.global_position.distance_squared_to(player.global_position)
			if dist_sq < best_dist_sq:
				best_dist_sq = dist_sq
				best_target = area

	return best_target


func _on_hud_message_requested(text: String) -> void:
	message_label.text = text
	message_panel.visible = true
	_message_timer = 3.5
