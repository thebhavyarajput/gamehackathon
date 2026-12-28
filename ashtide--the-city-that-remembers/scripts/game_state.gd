class_name GameState
extends RefCounted

signal memory_collected(memory_id: String)
signal trust_changed(npc_id: String, new_trust: int)
signal street_memory_unlocked(state_id: int)
signal hud_message_requested(text: String)

const MEMORY_DATA: Dictionary = {
	"wet_photo": {
		"title": "Wet Photo",
		"description": "A water-stained photo of a child holding a brass floodgate key beside a seawall.",
	},
	"melted_badge": {
		"title": "Melted Guard Badge",
		"description": "A security badge warped by intense heat, stamped 'SECTOR B - LOCKDOWN OVERRIDE'.",
	},
	"clean_pass": {
		"title": "Clean Lab Pass",
		"description": "A pristine pass signed by Dr. Kael after the disaster: 'STATUS: NO INCIDENT'.",
	},
	"disaster_log": {
		"title": "Burnt Disaster Log",
		"description": "Floodgate rupture and chemical fire occurred 90 seconds apart. Triggered by Operator 01 (you).",
	},
	"voice_recorder": {
		"title": "Cracked Voice Recorder",
		"description": "Your own erased voice: 'If they remember what I did, they will never forgive me. Wipe it all.'",
	},
}

static var _instance: GameState = null

var unlocked_memories: Array[String] = []
var unlocked_street_states: Array[int] = [0]
var npc_trust: Dictionary = {
	"child": 2,
	"guard": 2,
	"scientist": 2,
}


static func events() -> GameState:
	if _instance == null:
		_instance = GameState.new()
	return _instance


static func collect_memory(memory_id: String) -> bool:
	return events()._collect_memory(memory_id)


static func has_memory(memory_id: String) -> bool:
	return memory_id in events().unlocked_memories


static func get_memory_title(memory_id: String) -> String:
	if MEMORY_DATA.has(memory_id):
		return MEMORY_DATA[memory_id]["title"]
	return memory_id


static func unlock_street_state(state_id: int) -> void:
	events()._unlock_street_state(state_id)


static func is_street_state_unlocked(state_id: int) -> bool:
	return state_id in events().unlocked_street_states


static func change_trust(npc_id: String, delta: int) -> void:
	events()._change_trust(npc_id, delta)


static func get_trust(npc_id: String) -> int:
	return events().npc_trust.get(npc_id, 2)


static func show_hud_message(text: String) -> void:
	events().hud_message_requested.emit(text)


static func reset_all() -> void:
	var state: GameState = events()
	state.unlocked_memories.clear()
	state.unlocked_street_states = [0]
	state.npc_trust = {
		"child": 2,
		"guard": 2,
		"scientist": 2,
	}


func _collect_memory(memory_id: String) -> bool:
	if memory_id in unlocked_memories:
		return false
	if not MEMORY_DATA.has(memory_id):
		return false

	unlocked_memories.append(memory_id)
	memory_collected.emit(memory_id)
	var title: String = MEMORY_DATA[memory_id]["title"]
	hud_message_requested.emit("Memory Found: %s" % title)
	return true


func _unlock_street_state(state_id: int) -> void:
	if state_id not in unlocked_street_states:
		unlocked_street_states.append(state_id)
		street_memory_unlocked.emit(state_id)


func _change_trust(npc_id: String, delta: int) -> void:
	var current: int = npc_trust.get(npc_id, 2)
	var updated: int = clampi(current + delta, 0, 3)
	npc_trust[npc_id] = updated
	trust_changed.emit(npc_id, updated)
