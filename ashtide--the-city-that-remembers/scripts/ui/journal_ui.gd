class_name JournalUI
extends CanvasLayer

var _player: PlayerController = null
var _current_street_state: StreetController.StreetState = StreetController.StreetState.NORMAL

@onready var hud_hint_label: Label = $HudHintPanel/HudHintLabel
@onready var overlay: Control = $Overlay
@onready var state_label: Label = $Overlay/Panel/Margin/VBox/StateLabel
@onready var memories_label: RichTextLabel = $Overlay/Panel/Margin/VBox/MemoriesLabel
@onready var trust_label: Label = $Overlay/Panel/Margin/VBox/TrustLabel
@onready var close_button: Button = $Overlay/Panel/Margin/VBox/CloseButton


func _ready() -> void:
	overlay.visible = false
	close_button.pressed.connect(close_journal)
	GameState.memory_collected.connect(_on_state_updated)
	GameState.trust_changed.connect(_on_trust_updated)
	_refresh_hint()


func setup(player: PlayerController) -> void:
	_player = player


func set_street_state(new_state: StreetController.StreetState) -> void:
	_current_street_state = new_state
	_refresh_contents()


func _input(event: InputEvent) -> void:
	if event.is_action_pressed("journal") and not event.is_echo():
		if overlay.visible:
			close_journal()
			get_viewport().set_input_as_handled()
		elif _player != null and not _player.interaction_locked:
			open_journal()
			get_viewport().set_input_as_handled()


func open_journal() -> void:
	if _player == null:
		return
	_player.interaction_locked = true
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	_refresh_contents()
	overlay.visible = true


func close_journal() -> void:
	overlay.visible = false
	if _player != null:
		_player.interaction_locked = false
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED


func _refresh_hint() -> void:
	var count: int = GameState.unlocked_memories.size()
	hud_hint_label.text = "[J] Memory Journal (%d/5)" % count


func _refresh_contents() -> void:
	var state_names: Dictionary = {
		StreetController.StreetState.NORMAL: "Ruined Street (Normal)",
		StreetController.StreetState.FLOOD: "Flood Memory",
		StreetController.StreetState.FIRE: "Fire Memory",
		StreetController.StreetState.UNTOUCHED: "Untouched Illusion",
	}
	state_label.text = "Current Street: %s" % state_names.get(_current_street_state, "Unknown")

	var lines: PackedStringArray = []
	var order: Array[String] = ["wet_photo", "melted_badge", "clean_pass", "disaster_log", "voice_recorder"]
	for i: int in range(order.size()):
		var mem_id: String = order[i]
		if GameState.has_memory(mem_id):
			var data: Dictionary = GameState.MEMORY_DATA[mem_id]
			lines.append("[b]%d. %s[/b]\n%s\n" % [i + 1, data["title"], data["description"]])
		else:
			lines.append("[color=#8892a0]%d. ??? (Not yet discovered)[/color]\n" % (i + 1))

	memories_label.text = "\n".join(lines)

	trust_label.text = (
		"Trust  —  Mira: " + str(GameState.get_trust("child")) + "/3"
		+ "   |   Voss: " + str(GameState.get_trust("guard")) + "/3"
		+ "   |   Dr. Kael: " + str(GameState.get_trust("scientist")) + "/3"
	)


func _on_state_updated(_id: String) -> void:
	_refresh_hint()
	if overlay.visible:
		_refresh_contents()


func _on_trust_updated(_npc: String, _val: int) -> void:
	if overlay.visible:
		_refresh_contents()
