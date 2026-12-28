extends Control

@onready var play_button: Button = $CenterContainer/Panel/Margin/VBox/PlayButton


func _ready() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	play_button.pressed.connect(_on_play_pressed)


func _on_play_pressed() -> void:
	GameState.reset_all()
	get_tree().change_scene_to_file("res://scenes/main.tscn")
