class_name PauseMenu
extends CanvasLayer

var _player: PlayerController = null

@onready var overlay: Control = $Overlay
@onready var volume_slider: HSlider = $Overlay/Panel/Margin/VBox/VolumeRow/VolumeSlider
@onready var volume_value: Label = $Overlay/Panel/Margin/VBox/VolumeRow/VolumeValue
@onready var sens_slider: HSlider = $Overlay/Panel/Margin/VBox/SensRow/SensSlider
@onready var sens_value: Label = $Overlay/Panel/Margin/VBox/SensRow/SensValue
@onready var resume_button: Button = $Overlay/Panel/Margin/VBox/Buttons/ResumeButton
@onready var menu_button: Button = $Overlay/Panel/Margin/VBox/Buttons/MenuButton


func _ready() -> void:
	overlay.visible = false
	volume_slider.value = GameState.master_volume
	sens_slider.value = GameState.mouse_sensitivity
	_update_labels()

	volume_slider.value_changed.connect(_on_volume_changed)
	sens_slider.value_changed.connect(_on_sens_changed)
	resume_button.pressed.connect(close_menu)
	menu_button.pressed.connect(_on_main_menu_pressed)


func setup(player: PlayerController) -> void:
	_player = player


func _input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode == KEY_P or event.physical_keycode == KEY_P:
			if overlay.visible:
				close_menu()
				get_viewport().set_input_as_handled()
			elif _player != null and not _player.interaction_locked:
				open_menu()
				get_viewport().set_input_as_handled()


func open_menu() -> void:
	if _player == null:
		return
	_player.interaction_locked = true
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	volume_slider.value = GameState.master_volume
	sens_slider.value = GameState.mouse_sensitivity
	_update_labels()
	overlay.visible = true


func close_menu() -> void:
	overlay.visible = false
	if _player != null:
		_player.interaction_locked = false
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED


func _on_volume_changed(val: float) -> void:
	GameState.set_master_volume(val)
	_update_labels()


func _on_sens_changed(val: float) -> void:
	GameState.set_mouse_sensitivity(val)
	_update_labels()


func _update_labels() -> void:
	volume_value.text = str(int(round(GameState.master_volume * 100.0))) + "%"
	sens_value.text = "%.3f" % GameState.mouse_sensitivity


func _on_main_menu_pressed() -> void:
	GameState.reset_all()
	get_tree().change_scene_to_file("res://scenes/ui/main_menu.tscn")
