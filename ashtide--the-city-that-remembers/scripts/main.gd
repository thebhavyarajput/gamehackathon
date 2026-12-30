extends Node3D

var campaign := preload("res://scripts/story/campaign.gd").new()
var conversation: Camera3D
var return_camera: Camera3D
var hidden_during_talk: Array[Node] = []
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
@onready var kabir: NPCCharacter = $Kabir
@onready var dr_sen: NPCCharacter = $DrSen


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

	for npc: NPCCharacter in [mira, kabir, dr_sen]:
		npc.observer = player
		dialogue_ui.line_displayed.connect(npc.react_to_line)
		npc.talked_to.connect(_on_npc_talked_to)

	add_child(campaign)
	var night := preload("res://scripts/visuals/night.gd").new()
	add_child(night)
	night.install(self)
	campaign.setup(self)


func _on_npc_talked_to(npc: NPCCharacter, interactor: PlayerController) -> void:
	_set_all_npcs_talking(null)
	npc.set_talking(true)
	_frame_speaker(npc)
	dialogue_ui.open_dialogue(npc.npc_id, interactor)


func _frame_speaker(npc: NPCCharacter) -> void:
	if conversation:
		return
	return_camera = get_viewport().get_camera_3d()
	for item in [player.body_mesh,player.get_node("InteractionHUD"),journal_ui,pause_menu,mira.name_label,kabir.name_label,dr_sen.name_label]:
		if item.visible:
			hidden_during_talk.append(item)
			item.hide()
	conversation = Camera3D.new()
	npc.add_child(conversation)
	conversation.fov = 25.5
	conversation.near = 0.84
	conversation.set_cull_mask_value(8, false)
	var focus := npc.head_mesh.position + Vector3(0,-0.021,-0.06)
	conversation.position = focus + Vector3(0.248,0.143,-1.36)
	conversation.look_at(npc.to_global(focus))
	conversation.h_offset = 0.281
	conversation.make_current()
	var key := OmniLight3D.new()
	conversation.add_child(key)
	var focus_plane := MeshInstance3D.new()
	var quad := QuadMesh.new()
	quad.size = Vector2(2,2)
	focus_plane.mesh = quad
	focus_plane.position.z = -0.5
	focus_plane.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var lens := ShaderMaterial.new()
	lens.shader = preload("res://scripts/visuals/focus.gdshader")
	lens.render_priority = -100
	focus_plane.material_override = lens
	conversation.add_child(focus_plane)
	key.position = Vector3(-0.76,0.54,-0.98)
	key.light_color = Color("ffe1c9")
	key.light_energy = 0.41
	key.omni_range = 1.65


func _on_dialogue_closed() -> void:
	if conversation:
		return_camera.make_current()
		conversation.queue_free()
		conversation = null
		for item in hidden_during_talk:
			item.show()
		hidden_during_talk.clear()
	_set_all_npcs_talking(null)


func _set_all_npcs_talking(active: NPCCharacter) -> void:
	for npc: NPCCharacter in [mira, kabir, dr_sen]:
		npc.set_talking(npc == active)


func _on_memory_emitter_activated(_interactor: PlayerController) -> void:
	campaign.activate()


func _on_memory_collected(memory_id: String) -> void:
	var message := "Memory Found: %s" % GameState.get_memory_title(memory_id)
	if memory_emitter.can_interact():
		message += "\nPress [E] at the Central Pillar to play the recording."
	else:
		match memory_id:
			"wet_photo":
				message += "\nShow the photo to Mira in the yellow raincoat [E]."
			"melted_badge":
				message += "\nShow the badge to Kabir, the guard [E]."
			"clean_pass":
				message += "\nShow the pass to Dr. Sen [E]."
			"disaster_log":
				message += "\nReturn to the Central Pillar for the Cracked Voice Recorder."
			"voice_recorder":
				message += "\nCheck your journal [J] for missing memories."
	GameState.show_hud_message(message)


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
		GameState.show_hud_message("The street remembers the flood! Board the boat and sail straight north to the balcony.")
