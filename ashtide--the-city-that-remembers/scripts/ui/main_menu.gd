extends Control

@onready var play_button: Button = $CenterContainer/Panel/Margin/VBox/PlayButton


func _ready() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	play_button.pressed.connect(_on_play_pressed)
	play_button.grab_focus()


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_accept"):
		_on_play_pressed()


func _on_play_pressed() -> void:
	GameState.reset_all()
	var err: Error = get_tree().change_scene_to_file("res://scenes/main.tscn")
	if err != OK:
		push_error("Failed to load main.tscn (code %d)" % err)
