class_name WetPhoto
extends Area3D

signal interacted

@export var prompt_normal: String = "Press [E] - Inspect Wet Photo"
@export var prompt_active: String = "Press [E] - Leave Flood Memory"

var _player_in_range: bool = false

@onready var prompt_label: Label3D = $PromptLabel


func _ready() -> void:
	_setup_interact_action()
	prompt_label.visible = false
	prompt_label.text = prompt_normal
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)


func _unhandled_input(event: InputEvent) -> void:
	if _player_in_range and event.is_action_pressed("interact"):
		interacted.emit()


func set_memory_active(is_active: bool) -> void:
	prompt_label.text = prompt_active if is_active else prompt_normal


func _on_body_entered(body: Node3D) -> void:
	if body.is_in_group("player"):
		_player_in_range = true
		prompt_label.visible = true


func _on_body_exited(body: Node3D) -> void:
	if body.is_in_group("player"):
		_player_in_range = false
		prompt_label.visible = false


func _setup_interact_action() -> void:
	if not InputMap.has_action("interact"):
		InputMap.add_action("interact")
		var key_event: InputEventKey = InputEventKey.new()
		key_event.physical_keycode = KEY_E
		InputMap.action_add_event("interact", key_event)
