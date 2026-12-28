class_name Interactable
extends Area3D

signal interacted(interactor: Node3D)

@export var prompt_text: String = "Interact"


func get_prompt_text() -> String:
	return prompt_text


func can_interact() -> bool:
	return true


func interact(interactor: Node3D) -> void:
	if can_interact():
		interacted.emit(interactor)
