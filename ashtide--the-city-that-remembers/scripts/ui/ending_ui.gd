class_name EndingUI
extends CanvasLayer

signal ending_chosen(street_state: StreetController.StreetState)

var _player: PlayerController = null

@onready var overlay: Control = $Overlay
@onready var title_label: Label = $Overlay/Panel/Margin/VBox/TitleLabel
@onready var body_label: Label = $Overlay/Panel/Margin/VBox/BodyLabel
@onready var choice_buttons: HBoxContainer = $Overlay/Panel/Margin/VBox/ChoiceButtons
@onready var truth_button: Button = $Overlay/Panel/Margin/VBox/ChoiceButtons/TruthButton
@onready var lie_button: Button = $Overlay/Panel/Margin/VBox/ChoiceButtons/LieButton
@onready var cancel_button: Button = $Overlay/Panel/Margin/VBox/CancelButton
@onready var restart_button: Button = $Overlay/Panel/Margin/VBox/RestartButton


func _ready() -> void:
	overlay.visible = false
	truth_button.pressed.connect(_on_truth_chosen)
	lie_button.pressed.connect(_on_lie_chosen)
	cancel_button.pressed.connect(_on_cancel)
	restart_button.pressed.connect(_on_restart)


func open_choice(player: PlayerController) -> void:
	_player = player
	_player.interaction_locked = true
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE

	title_label.text = "THE MEMORY EMITTER"
	body_label.text = (
		"Your own voice echoes from the Cracked Recorder.\n"
		+ "You overloaded the coolant tower—causing both the flood and the fire—and had Dr. Kael wipe everyone's minds.\n\n"
		+ "What will you broadcast to the city?"
	)

	choice_buttons.visible = true
	cancel_button.visible = true
	restart_button.visible = false
	overlay.visible = true


func _on_truth_chosen() -> void:
	ending_chosen.emit(StreetController.StreetState.NORMAL)
	title_label.text = "ENDING I: THE CITY THAT REMEMBERS"

	var allies: int = 0
	for npc_id: String in ["child", "guard", "scientist"]:
		if GameState.get_trust(npc_id) >= 2:
			allies += 1

	var reaction: String
	if allies >= 2:
		reaction = "Because you earned their trust, Mira, Voss, and Dr. Kael stand beside you in the ruins, ready to rebuild together."
	else:
		reaction = "They step back in quiet shock—angry at what you hid, yet finally free of the false night."

	body_label.text = (
		"You release the true memories across the street.\n\n"
		+ "The illusions fade. Mira realizes the flood wasn't her fault alone. Voss lowers his guard. Dr. Kael powers down the emitter.\n\n"
		+ reaction
		+ "\n\nThe truth hurts—but the city is finally awake."
	)
	_show_ending_footer()


func _on_lie_chosen() -> void:
	ending_chosen.emit(StreetController.StreetState.UNTOUCHED)
	title_label.text = "ENDING II: A KINDER LIE"
	body_label.text = (
		"You lock the Memory Emitter onto the peaceful illusion.\n\n"
		+ "Warm streetlamps glow over intact walls. Mira smiles without fear of the water. Voss patrols an unburned alley. Dr. Kael nods quietly, keeping your secret buried forever.\n\n"
		+ "Everyone is safe and gentle—and only you remember the ashes beneath the light."
	)
	_show_ending_footer()


func _show_ending_footer() -> void:
	choice_buttons.visible = false
	cancel_button.visible = false
	restart_button.visible = true


func _on_cancel() -> void:
	overlay.visible = false
	if _player != null:
		_player.interaction_locked = false
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED


func _on_restart() -> void:
	GameState.reset_all()
	get_tree().change_scene_to_file("res://scenes/ui/main_menu.tscn")
