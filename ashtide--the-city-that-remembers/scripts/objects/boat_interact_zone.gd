class_name BoatInteractZone
extends Interactable

@onready var boat: Boat = get_parent() as Boat


func get_prompt_text() -> String:
	if boat == null:
		return "Boat"
	if boat.is_flooded:
		return "Sail Boat"
	return "Boat (Needs Flood Water)"


func can_interact() -> bool:
	return boat != null and not boat.is_player_aboard()


func interact(interactor: Node3D) -> void:
	if boat == null:
		return
	if not boat.is_flooded:
		GameState.show_hud_message("The street is dry. Flood the street first to sail the boat.")
		return
	if interactor is PlayerController:
		boat.board_boat(interactor)
		super.interact(interactor)
