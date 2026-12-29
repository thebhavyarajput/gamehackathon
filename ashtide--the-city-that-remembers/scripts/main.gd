extends Node3D

@onready var street: StreetController = $Street
@onready var player: PlayerController = $Player
@onready var boat: Boat = $Boat
@onready var dialogue_ui: DialogueUI = $DialogueUI
@onready var journal_ui: JournalUI = $JournalUI
@onready var ending_ui: EndingUI = $EndingUI
@onready var memory_emitter: MemoryEmitter = $MemoryEmitter
@onready var ai_client: AIClient = $AIClient
@onready var voice_player: VoicePlayer = $VoicePlayer
@onready var ambience_player: AmbiencePlayer = $AmbiencePlayer
@onready var mira: NPCCharacter = $Mira
@onready var voss: NPCCharacter = $Voss
@onready var dr_kael: NPCCharacter = $DrKael


func _ready() -> void:
	journal_ui.setup(player)
	dialogue_ui.setup(ai_client, voice_player)
	street.state_changed.connect(_on_street_state_changed)
	dialogue_ui.street_state_requested.connect(street.set_state)
	ending_ui.ending_chosen.connect(street.set_state)
	memory_emitter.activated.connect(_on_memory_emitter_activated)

	for npc: NPCCharacter in [mira, voss, dr_kael]:
		npc.talked_to.connect(_on_npc_talked_to)


func _on_npc_talked_to(npc: NPCCharacter, interactor: PlayerController) -> void:
	dialogue_ui.open_dialogue(npc.npc_id, interactor)


func _on_memory_emitter_activated(interactor: PlayerController) -> void:
	ending_ui.open_choice(interactor)


func _on_street_state_changed(new_state: StreetController.StreetState) -> void:
	var flooded: bool = (new_state == StreetController.StreetState.FLOOD)
	boat.set_flooded(flooded)
	journal_ui.set_street_state(new_state)
	dialogue_ui.set_street_state(new_state)
	ambience_player.play_for_state(new_state)
