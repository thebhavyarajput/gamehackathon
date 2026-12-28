class_name MemoryEmitter
extends Interactable

signal activated(interactor: PlayerController)


func get_prompt_text() -> String:
	return "Activate Memory Emitter (Final Choice)"


func can_interact() -> bool:
	return GameState.has_memory("voice_recorder")


func interact(interactor: Node3D) -> void:
	if not can_interact():
		return
	if interactor is PlayerController:
		activated.emit(interactor)
	super.interact(interactor)
