class_name DialogueUI
extends CanvasLayer

signal street_state_requested(state: StreetController.StreetState)
signal dialogue_closed

var _current_npc_id: String = ""
var _showing_objects: bool = false
var _player: PlayerController = null

@onready var overlay: Control = $Overlay
@onready var speaker_label: Label = $Overlay/Panel/Margin/VBox/Header/SpeakerLabel
@onready var trust_label: Label = $Overlay/Panel/Margin/VBox/Header/TrustLabel
@onready var body_label: Label = $Overlay/Panel/Margin/VBox/BodyLabel
@onready var choices_box: VBoxContainer = $Overlay/Panel/Margin/VBox/ChoicesBox


func _ready() -> void:
	overlay.visible = false


func open_dialogue(npc_id: String, player: PlayerController) -> void:
	if not DialogueData.CHARACTERS.has(npc_id):
		return

	_current_npc_id = npc_id
	_player = player
	_showing_objects = false

	_player.interaction_locked = true
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	overlay.visible = true

	var trust: int = GameState.get_trust(npc_id)
	_show_main_menu(DialogueData.get_greeting(npc_id, trust))


func close_dialogue() -> void:
	overlay.visible = false
	_showing_objects = false
	if _player != null:
		_player.interaction_locked = false
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	dialogue_closed.emit()


func _show_main_menu(speech_text: String) -> void:
	_showing_objects = false
	var data: Dictionary = DialogueData.CHARACTERS[_current_npc_id]
	var trust: int = GameState.get_trust(_current_npc_id)

	speaker_label.text = "%s (%s)" % [data["name"], data["role"]]
	trust_label.text = "Trust: %s" % DialogueData.get_trust_label(trust)
	body_label.text = speech_text

	_clear_choices()

	if trust <= 0:
		_add_choice("Apologize and calm them down", _on_reassure_pressed)
		_add_choice("Leave", close_dialogue)
		return

	_add_choice("Ask about that night", _on_ask_night_pressed)

	if GameState.events().unlocked_memories.size() > 0:
		_add_choice("Show a Memory Object...", _show_object_choices)

	var target_state: StreetController.StreetState = data["unlock_state"]
	if GameState.is_street_state_unlocked(target_state):
		_add_choice(data["state_button"], func() -> void:
			street_state_requested.emit(target_state)
			_show_main_menu("The air around you shifts back to that memory.")
		)
		_add_choice("Return street to Ruined (Normal)", func() -> void:
			street_state_requested.emit(StreetController.StreetState.NORMAL)
			_show_main_menu("The street settles back to how you first woke up.")
		)

	_add_choice("Leave", close_dialogue)


func _show_object_choices() -> void:
	_showing_objects = true
	body_label.text = "Choose a memory object to show:"
	_clear_choices()

	for memory_id: String in GameState.events().unlocked_memories:
		var title: String = GameState.get_memory_title(memory_id)
		_add_choice("Show: %s" % title, func() -> void:
			_on_show_memory(memory_id)
		)

	_add_choice("Back", func() -> void:
		var trust: int = GameState.get_trust(_current_npc_id)
		_show_main_menu(DialogueData.get_greeting(_current_npc_id, trust))
	)


func _on_ask_night_pressed() -> void:
	var data: Dictionary = DialogueData.CHARACTERS[_current_npc_id]
	_show_main_menu(data["ask_night"])


func _on_reassure_pressed() -> void:
	var data: Dictionary = DialogueData.CHARACTERS[_current_npc_id]
	GameState.change_trust(_current_npc_id, 1)
	_show_main_menu(data["reassure_reply"])


func _on_show_memory(memory_id: String) -> void:
	var data: Dictionary = DialogueData.CHARACTERS[_current_npc_id]
	var target_memory: String = data["target_memory"]
	var unlock_state: StreetController.StreetState = data["unlock_state"]

	if memory_id == target_memory:
		GameState.change_trust(_current_npc_id, 1)
		GameState.unlock_street_state(unlock_state)
		street_state_requested.emit(unlock_state)
		_show_main_menu(data["correct_reply"])
	elif memory_id == "disaster_log" or memory_id == "voice_recorder":
		_show_main_menu(data["truth_reply"])
	else:
		GameState.change_trust(_current_npc_id, -1)
		_show_main_menu(data["wrong_reply"])


func _clear_choices() -> void:
	for child: Node in choices_box.get_children():
		child.queue_free()


func _add_choice(label_text: String, callback: Callable) -> void:
	var button: Button = Button.new()
	button.text = label_text
	button.alignment = HORIZONTAL_ALIGNMENT_LEFT
	button.pressed.connect(callback)
	choices_box.add_child(button)
