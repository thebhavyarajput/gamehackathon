class_name MemoryEmitter
extends Interactable

signal activated(interactor: PlayerController)


func get_prompt_text() -> String:
	return "Night tram" if GameState.tape_heard else "Play the sealed recording"


func can_interact() -> bool:
	for memory_id: String in GameState.MEMORY_DATA:
		if not GameState.has_memory(memory_id):
			return false
	return true


func interact(interactor: Node3D) -> void:
	if not can_interact():
		return
	if interactor is PlayerController:
		activated.emit(interactor)
	super.interact(interactor)
