class_name DialogueUI
extends CanvasLayer

const Style = preload("res://scripts/ui/harbour_style.gd")

signal street_state_requested(state: StreetController.StreetState)
signal dialogue_closed
signal line_displayed(npc_id: String, words: String)

var _current_npc_id: String = ""
var _showing_objects: bool = false
var _player: PlayerController = null
var _ai_client: AIClient = null
var _voice_player: VoicePlayer = null
var _current_street_state: String = "normal"
var _awaiting_reply: bool = false
var _last_player_message: String = ""

@onready var overlay: Control = $Overlay
@onready var subtitle_panel: PanelContainer = $Overlay/SubtitlePanel
@onready var subtitle_label: Label = $Overlay/SubtitlePanel/SubtitleLabel
@onready var speaker_label: Label = $Overlay/Panel/Margin/VBox/Header/SpeakerLabel
@onready var trust_label: Label = $Overlay/Panel/Margin/VBox/Header/TrustLabel
@onready var body_label: Label = $Overlay/Panel/Margin/VBox/BodyLabel
@onready var chat_row: HBoxContainer = $Overlay/Panel/Margin/VBox/ChatRow
@onready var chat_input: LineEdit = $Overlay/Panel/Margin/VBox/ChatRow/ChatInput
@onready var send_button: Button = $Overlay/Panel/Margin/VBox/ChatRow/SendButton
@onready var choices_box: VBoxContainer = $Overlay/Panel/Margin/VBox/ChoicesBox


func _ready() -> void:
	for panel in [$Overlay/Panel,subtitle_panel]:
		panel.anchor_left = 0.5
		panel.offset_left = 0
		panel.offset_right = -28
	$Overlay/Panel.offset_bottom = -42
	$Overlay/Panel.offset_top = -420
	$Overlay/Panel.add_theme_stylebox_override("panel",Style.plate(Color("071116ed")))
	speaker_label.add_theme_color_override("font_color",Style.GOLD)
	speaker_label.add_theme_font_size_override("font_size",19)
	trust_label.add_theme_color_override("font_color",Style.MIST)
	trust_label.add_theme_font_size_override("font_size",14)
	body_label.add_theme_font_size_override("font_size",18)
	body_label.add_theme_constant_override("line_spacing",4)
	body_label.custom_minimum_size.y = 58
	body_label.add_theme_color_override("font_color",Style.PAPER)
	chat_input.placeholder_text = "Ask a question…"
	Style.action(send_button,34)
	subtitle_panel.add_theme_stylebox_override("panel",Style.plate())
	subtitle_panel.anchor_top = 0
	subtitle_panel.anchor_bottom = 0
	subtitle_panel.offset_top = 54
	subtitle_panel.offset_bottom = 106
	subtitle_panel.grow_vertical = Control.GROW_DIRECTION_END
	overlay.visible = false
	send_button.pressed.connect(_on_send_pressed)
	chat_input.text_submitted.connect(_on_text_submitted)


func setup(ai_client: AIClient, voice_player: VoicePlayer = null) -> void:
	_ai_client = ai_client
	_voice_player = voice_player
	if _ai_client != null:
		_ai_client.reply_received.connect(_on_ai_reply_received)
		_ai_client.request_failed.connect(_on_ai_request_failed)
	if _voice_player != null:
		_voice_player.subtitle_changed.connect(_on_subtitle_changed)


func set_street_state(state: StreetController.StreetState) -> void:
	match state:
		StreetController.StreetState.FLOOD:
			_current_street_state = "flood"
		StreetController.StreetState.FIRE:
			_current_street_state = "fire"
		StreetController.StreetState.UNTOUCHED:
			_current_street_state = "untouched"
		_:
			_current_street_state = "normal"


func open_dialogue(npc_id: String, player: PlayerController) -> void:
	if not DialogueData.CHARACTERS.has(npc_id):
		return

	_current_npc_id = npc_id
	_player = player
	_showing_objects = false

	_player.interaction_locked = true
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	overlay.visible = true
	chat_input.clear()
	_set_chat_busy(false)

	var trust: int = GameState.get_trust(npc_id)
	var greeting: String = DialogueData.get_greeting(npc_id, trust)
	var witness := ["child","guard","scientist"].find(npc_id)
	if witness in GameState.solved and trust > 0:
		greeting = [
			"You know the bell now. You can call her too.",
			"I did get them on that train. I couldn’t remember if I had. Thank you.",
			"When you see her on the recording, please tell me. I’ve forgotten what she sounded like."
		][witness]
	_show_main_menu(greeting)
	if witness not in GameState.solved:
		_play_voice("greeting", greeting)


func close_dialogue() -> void:
	overlay.visible = false
	_showing_objects = false
	_set_chat_busy(false)
	if _voice_player != null:
		_voice_player.stop_voice()
	if _player != null:
		_player.interaction_locked = false
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	dialogue_closed.emit()


func _show_main_menu(speech_text: String) -> void:
	_showing_objects = false
	var data: Dictionary = DialogueData.CHARACTERS[_current_npc_id]
	var trust: int = GameState.get_trust(_current_npc_id)

	speaker_label.text = "%s     /     %s" % [data["name"], data["role"].to_upper()]
	trust_label.text = "TRUST    %s" % DialogueData.get_trust_label(trust)
	body_label.text = speech_text
	line_displayed.emit(_current_npc_id, speech_text)
	chat_row.visible = (trust > 0)

	_clear_choices()

	if trust <= 0:
		_add_choice("Apologize and calm them down", _on_reassure_pressed)
		_add_choice("Leave", close_dialogue)
		return

	_add_choice("Ask about that night", _on_ask_night_pressed)

	if GameState.unlocked_memories.size() > 0:
		_add_choice("Show evidence", _show_object_choices)

	var target_state: StreetController.StreetState = data["unlock_state"]
	if GameState.is_street_state_unlocked(target_state):
		_add_choice(data["state_button"], func() -> void:
			street_state_requested.emit(target_state)
			_show_main_menu("The air around you shifts back to that memory.")
		)
		_add_choice("Return to the ruined street", func() -> void:
			street_state_requested.emit(StreetController.StreetState.NORMAL)
			_show_main_menu("The street settles back to how you first woke up.")
		)

	_add_choice("Leave", close_dialogue)


func _show_object_choices() -> void:
	_showing_objects = true
	chat_row.visible = false
	body_label.text = "Choose a memory object to show:"
	_clear_choices()

	for memory_id: String in GameState.unlocked_memories:
		var title: String = GameState.get_memory_title(memory_id)
		_add_choice("Show: %s" % title, func() -> void:
			_on_show_memory(memory_id)
		)

	_add_choice("Back", func() -> void:
		var trust: int = GameState.get_trust(_current_npc_id)
		_show_main_menu(DialogueData.get_greeting(_current_npc_id, trust))
	)


func _on_send_pressed() -> void:
	_submit_chat_message(chat_input.text)


func _on_text_submitted(submitted_text: String) -> void:
	_submit_chat_message(submitted_text)


func _submit_chat_message(raw_text: String) -> void:
	var clean_text: String = raw_text.strip_edges()
	if clean_text.is_empty():
		return
	if _ai_client == null or _ai_client.is_busy():
		return

	var data: Dictionary = DialogueData.CHARACTERS[_current_npc_id]
	_last_player_message = clean_text
	_set_chat_busy(true)
	body_label.text = "%s is thinking..." % data["name"]
	_ai_client.send_character_message(
		_current_npc_id,
		clean_text,
		GameState.get_trust(_current_npc_id),
		GameState.unlocked_memories,
		_current_street_state
	)


func _on_ai_reply_received(dialogue_text: String, emotion: String) -> void:
	if not _awaiting_reply:
		send_button.disabled = false
		return
	_set_chat_busy(false)
	chat_input.clear()
	_show_main_menu(dialogue_text)
	var data: Dictionary = DialogueData.CHARACTERS[_current_npc_id]
	speaker_label.text = "%s (%s)  [%s]" % [data["name"], data["role"], emotion]


func _on_ai_request_failed(error_message: String) -> void:
	if not _awaiting_reply:
		send_button.disabled = false
		return
	push_warning("AI request failed, using written fallback: %s" % error_message)
	_set_chat_busy(false)
	chat_input.clear()
	var fallback: Dictionary = DialogueData.get_fallback_reply(_current_npc_id, _last_player_message)
	_show_main_menu(fallback["dialogue"])
	var data: Dictionary = DialogueData.CHARACTERS[_current_npc_id]
	speaker_label.text = "%s (%s)  [%s]" % [data["name"], data["role"], fallback["emotion"]]


func _set_chat_busy(busy: bool) -> void:
	# Only the conversation that sent the request may consume its result.
	_awaiting_reply = busy
	chat_input.editable = not busy
	send_button.disabled = busy or (_ai_client != null and _ai_client.is_busy())


func _on_ask_night_pressed() -> void:
	var data: Dictionary = DialogueData.CHARACTERS[_current_npc_id]
	_show_main_menu(data["ask_night"])
	_play_voice("ask_night", data["ask_night"])


func _on_reassure_pressed() -> void:
	var data: Dictionary = DialogueData.CHARACTERS[_current_npc_id]
	GameState.change_trust(_current_npc_id, 1)
	_show_main_menu(data["reassure_reply"])
	_play_voice("reassure", data["reassure_reply"])


func _on_show_memory(memory_id: String) -> void:
	var data: Dictionary = DialogueData.CHARACTERS[_current_npc_id]
	var target_memory: String = data["target_memory"]
	var unlock_state: StreetController.StreetState = data["unlock_state"]

	if memory_id == target_memory:
		GameState.change_trust(_current_npc_id, 1)
		GameState.unlock_street_state(unlock_state)
		street_state_requested.emit(unlock_state)
		_show_main_menu(data["correct_reply"])
		_play_voice("correct", data["correct_reply"])
	elif memory_id == "disaster_log" or memory_id == "voice_recorder":
		_show_main_menu(data["truth_reply"])
		_play_voice("truth", data["truth_reply"])
	else:
		GameState.change_trust(_current_npc_id, -1)
		_show_main_menu(data["wrong_reply"])
		_play_voice("wrong", data["wrong_reply"])


func _play_voice(line_key: String, subtitle_text: String = "") -> void:
	if _voice_player != null:
		var data: Dictionary = DialogueData.CHARACTERS[_current_npc_id]
		var full_sub: String = "%s: \"%s\"" % [data["name"], subtitle_text] if not subtitle_text.is_empty() else ""
		_voice_player.play_line(_current_npc_id, line_key, full_sub)


func _on_subtitle_changed(text: String) -> void:
	subtitle_label.text = text
	subtitle_panel.visible = not text.is_empty() and not text.contains(body_label.text)


func _clear_choices() -> void:
	for child: Node in choices_box.get_children():
		choices_box.remove_child(child)
		child.queue_free()


func _add_choice(label_text: String, callback: Callable) -> void:
	var button: Button = Button.new()
	Style.action(button,36)
	button.text = label_text
	button.alignment = HORIZONTAL_ALIGNMENT_LEFT
	button.pressed.connect(callback)
	choices_box.add_child(button)
	if choices_box.get_child_count() == 1 and not chat_input.has_focus():
		button.grab_focus()


func _unhandled_input(event: InputEvent) -> void:
	if overlay.visible and event.is_action_pressed("ui_cancel"):
		if chat_input.has_focus():
			chat_input.release_focus()
		else:
			close_dialogue()
		get_viewport().set_input_as_handled()
