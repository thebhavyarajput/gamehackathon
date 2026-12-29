extends Node3D

var _shown_flood_hook: bool = false

@onready var street: StreetController = $Street
@onready var player: PlayerController = $Player
@onready var camera_rig: Node3D = $Player/CameraPivot
@onready var boat: Boat = $Boat
@onready var dialogue_ui: DialogueUI = $DialogueUI
@onready var journal_ui: JournalUI = $JournalUI
@onready var ending_ui: EndingUI = $EndingUI
@onready var pause_menu: PauseMenu = $PauseMenu
@onready var memory_emitter: MemoryEmitter = $MemoryEmitter
@onready var ai_client: AIClient = $AIClient
@onready var voice_player: VoicePlayer = $VoicePlayer
@onready var ambience_player: AmbiencePlayer = $AmbiencePlayer
@onready var mira: NPCCharacter = $Mira
@onready var voss: NPCCharacter = $Voss
@onready var dr_kael: NPCCharacter = $DrKael


func _ready() -> void:
	journal_ui.setup(player)
	pause_menu.setup(player)
	dialogue_ui.setup(ai_client, voice_player)
	street.state_changed.connect(_on_street_state_changed)
	street.transformation_impact.connect(_on_transformation_impact)
	dialogue_ui.street_state_requested.connect(street.set_state)
	dialogue_ui.dialogue_closed.connect(_on_dialogue_closed)
	ending_ui.ending_chosen.connect(street.set_state)
	memory_emitter.activated.connect(_on_memory_emitter_activated)
	GameState.memory_collected.connect(_on_memory_collected)

	for npc: NPCCharacter in [mira, voss, dr_kael]:
		npc.talked_to.connect(_on_npc_talked_to)

	# First 30 seconds hook: guide player straight to Wet Photo -> Mira -> Flood
	GameState.show_hud_message("Find the glowing Wet Photo ahead on the street, then show it to Mira.")


func _on_npc_talked_to(npc: NPCCharacter, interactor: PlayerController) -> void:
	_set_all_npcs_talking(null)
	npc.set_talking(true)
	dialogue_ui.open_dialogue(npc.npc_id, interactor)


func _on_dialogue_closed() -> void:
	_set_all_npcs_talking(null)


func _set_all_npcs_talking(active: NPCCharacter) -> void:
	for npc: NPCCharacter in [mira, voss, dr_kael]:
		npc.set_talking(npc == active)


func _on_memory_emitter_activated(interactor: PlayerController) -> void:
	ending_ui.open_choice(interactor)


func _on_memory_collected(memory_id: String) -> void:
	if memory_id == "wet_photo":
		GameState.show_hud_message("Bring the Wet Photo to Mira (blue coat) and press [E] to show it.")
	elif memory_id == "disaster_log":
		GameState.show_hud_message("Return to the Central Pillar to unlock the Cracked Voice Recorder.")
	elif memory_id == "voice_recorder":
		GameState.show_hud_message("Activate the Memory Emitter at the Central Pillar [E] for the final choice.")


func _on_transformation_impact(intensity: float, duration: float) -> void:
	if camera_rig != null and camera_rig.has_method("shake"):
		camera_rig.shake(intensity, duration)


func _on_street_state_changed(new_state: StreetController.StreetState) -> void:
	var flooded: bool = (new_state == StreetController.StreetState.FLOOD)
	boat.set_flooded(flooded)
	journal_ui.set_street_state(new_state)
	dialogue_ui.set_street_state(new_state)
	ambience_player.play_for_state(new_state)

	if flooded and not _shown_flood_hook:
		_shown_flood_hook = true
		GameState.show_hud_message("The street remembers the flood! Take the boat up the dock ramp to the North-West Balcony.")
