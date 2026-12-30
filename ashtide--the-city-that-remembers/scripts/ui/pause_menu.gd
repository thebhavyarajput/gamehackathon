class_name PauseMenu
extends CanvasLayer

var _player: PlayerController
var overlay: Control
var hidden_hud: Array[CanvasLayer] = []


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	overlay = preload("res://scenes/ui/main_menu.tscn").instantiate()
	overlay.in_game = true
	overlay.hide()
	add_child(overlay)
	overlay.resume_requested.connect(close_menu)


func setup(player: PlayerController) -> void:
	_player = player


func _input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo and (event.physical_keycode == KEY_P or event.keycode == KEY_P):
		if overlay.visible:
			close_menu()
		elif _player != null and not _player.interaction_locked:
			_player.interaction_locked = true
			get_tree().paused = true
			Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
			var world = get_parent()
			for ui in [world.campaign,world.journal_ui,_player.get_node("InteractionHUD")]:
				if ui.visible:
					hidden_hud.append(ui)
					ui.hide()
			$HudHintPanel.hide()
			overlay.show()
			overlay.home()
		else:
			return
		get_viewport().set_input_as_handled()


func close_menu() -> void:
	GameState.save_profile()
	overlay.hide()
	for ui in hidden_hud:
		ui.show()
	hidden_hud.clear()
	get_tree().paused = false
	_player.interaction_locked = false
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
