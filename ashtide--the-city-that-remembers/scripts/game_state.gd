extends Node

signal memory_collected(memory_id: String)
signal trust_changed(npc_id: String, new_trust: int)
signal street_memory_unlocked(state_id: int)
signal hud_message_requested(text: String)

const MEMORY_DATA: Dictionary = {
	"wet_photo": {
		"title": "Wet Photo",
		"description": "Mira at the seawall. A brass key on a string. Someone has burnt the other face out.",
	},
	"melted_badge": {
		"title": "Melted Guard Badge",
		"description": "A security badge warped by intense heat, stamped 'SECTOR B - LOCKDOWN OVERRIDE'.",
	},
	"clean_pass": {
		"title": "Clean Lab Pass",
		"description": "A pristine pass signed by Dr. Sen after the disaster: 'STATUS: NO INCIDENT'.",
	},
	"disaster_log": {
		"title": "Burnt Disaster Log",
		"description": "04:15:30 • First alarm. 04:17 • Sea gate opened by Operator 01. Coolant lost. Second blast. The fingerprint is mine.",
	},
	"voice_recorder": {
		"title": "Cracked Voice Recorder",
		"description": "A woman laughs when I tap the recorder twice. The pillar can play the damaged track.",
	},
}

var unlocked_memories: Array[String] = []
var unlocked_street_states: Array[int] = [0]
var npc_trust: Dictionary = {
	"child": 2,
	"guard": 2,
	"scientist": 2,
}

# Player settings (persisted across scenes during the session)
var camera_motion := 0.45
var master_volume: float = 0.85
var mouse_sensitivity: float = 0.003


const PROFILE := "user://ashtide-profile.cfg"
var outcomes: Array[int] = []
var replay_switch := false


func _ready() -> void:
	var config := ConfigFile.new()
	if config.load(PROFILE) == OK:
		master_volume = clampf(float(config.get_value("options","volume",master_volume)),0.0,1.0)
		mouse_sensitivity = clampf(float(config.get_value("options","mouse",mouse_sensitivity)),0.001,0.008)
		camera_motion = clampf(float(config.get_value("options","motion",camera_motion)),0,1)
		for i in 4:
			if config.get_value("endings",str(i),false) == true:
				outcomes.append(i)
	apply_volume()


func save_profile() -> void:
	var config := ConfigFile.new()
	config.set_value("options","volume",master_volume)
	config.set_value("options","motion",camera_motion)
	config.set_value("options","mouse",mouse_sensitivity)
	for index in outcomes:
		config.set_value("endings",str(index),true)
	if config.save(PROFILE) != OK:
		show_hud_message("Could not save settings and endings on this device.")


func record_ending(index: int) -> void:
	if index not in outcomes:
		outcomes.append(index)
		save_profile()


func apply_volume() -> void:
	var bus_idx: int = AudioServer.get_bus_index("Master")
	if bus_idx == -1:
		return
	AudioServer.set_bus_mute(bus_idx, master_volume <= 0.005)
	AudioServer.set_bus_volume_db(bus_idx, linear_to_db(maxf(master_volume, 0.005)))


func set_master_volume(value: float) -> void:
	master_volume = clampf(value, 0.0, 1.0)
	apply_volume()


func set_mouse_sensitivity(value: float) -> void:
	mouse_sensitivity = clampf(value, 0.001, 0.008)


func collect_memory(memory_id: String) -> bool:
	if memory_id in unlocked_memories:
		return false
	if not MEMORY_DATA.has(memory_id):
		return false

	unlocked_memories.append(memory_id)
	memory_collected.emit(memory_id)
	return true


func has_memory(memory_id: String) -> bool:
	return memory_id in unlocked_memories


func get_memory_title(memory_id: String) -> String:
	if MEMORY_DATA.has(memory_id):
		return MEMORY_DATA[memory_id]["title"]
	return memory_id


func unlock_street_state(state_id: int) -> void:
	if state_id not in unlocked_street_states:
		unlocked_street_states.append(state_id)
		street_memory_unlocked.emit(state_id)


func is_street_state_unlocked(state_id: int) -> bool:
	return state_id in unlocked_street_states


func change_trust(npc_id: String, delta: int) -> void:
	var current: int = int(npc_trust.get(npc_id, 2))
	var updated: int = clampi(current + delta, 0, 3)
	npc_trust[npc_id] = updated
	trust_changed.emit(npc_id, updated)


func get_trust(npc_id: String) -> int:
	return int(npc_trust.get(npc_id, 2))


func show_hud_message(text: String) -> void:
	hud_message_requested.emit(text)


func reset_all() -> void:
	evidence.clear()
	solved.clear()
	wishes.clear()
	tape_heard = false
	destination = -1
	last_state = 0
	resuming = false
	replay_switch = false
	unlocked_memories.clear()
	unlocked_street_states = [0]
	npc_trust = {
		"child": 2,
		"guard": 2,
		"scientist": 2,
	}


const CHECKPOINT := "user://ashtide-crossing-v1.json"
var evidence: Array = []
var solved: Array = []
var wishes: Dictionary = {}
var tape_heard := false
var destination := -1
var last_state := 0
var resuming := false


func open_channel() -> bool:
	return wishes.get("0",false) and wishes.get("1",false) and wishes.get("2",false)


# Keep the original nine-field save format. Validate before replacing live state.
func save_checkpoint() -> void:
	if unlocked_memories.is_empty():
		return
	if not write_save(CHECKPOINT):
		show_hud_message("Checkpoint could not be saved. Check device storage.")


func slot_path(index: int) -> String:
	return CHECKPOINT if index == 0 else CHECKPOINT.get_basename() + "-slot%d.json" % index


func write_save(path: String) -> bool:
	var temp := path + ".tmp"
	var file := FileAccess.open(temp,FileAccess.WRITE)
	if file:
		file.store_string(JSON.stringify([unlocked_memories,unlocked_street_states,npc_trust,
			evidence,solved,wishes,tape_heard,destination,last_state]))
		file.flush()
		var ok := file.get_error() == OK
		file.close()
		if ok and DirAccess.rename_absolute(temp,path) == OK:
			return true
	return false


func valid_number(value: Variant,low: int,high: int) -> bool:
	return (value is float or value is int) and value >= low and value <= high and value == int(value)


func read_save(path: String) -> Array:
	if not FileAccess.file_exists(path):
		return []
	var parser := JSON.new()
	if parser.parse(FileAccess.get_file_as_string(path)) != OK:
		return []
	var data = parser.data
	if not data is Array or data.size() != 9:
		return []
	for i in [0,1,3,4]:
		if not data[i] is Array:
			return []
	if not data[2] is Dictionary or not data[5] is Dictionary or not data[6] is bool:
		return []
	if not valid_number(data[7],-1,7) or not valid_number(data[8],0,3):
		return []
	for id in data[0]:
		if not id is String or not MEMORY_DATA.has(id):
			return []
	for id in data[1]:
		if not valid_number(id,0,3):
			return []
	for id in data[4]:
		if not valid_number(id,0,2):
			return []
	for id in ["child","guard","scientist"]:
		if not valid_number(data[2].get(id),0,3):
			return []
	for entry in data[3]:
		if not entry is String:
			return []
	for id in data[5]:
		if id not in ["0","1","2"] or not data[5][id] is bool:
			return []
	return data


func load_checkpoint(path: String = CHECKPOINT) -> bool:
	var data := read_save(path)
	if data.is_empty():
		return false
	reset_all()
	for id in data[0]:
		if id not in unlocked_memories:
			unlocked_memories.append(id)
	for state in data[1]:
		if int(state) not in unlocked_street_states:
			unlocked_street_states.append(int(state))
	for id in npc_trust:
		npc_trust[id] = int(data[2][id])
	evidence = data[3]
	for id in data[4]:
		if int(id) not in solved:
			solved.append(int(id))
	wishes = data[5]
	tape_heard = data[6]
	destination = int(data[7])
	last_state = int(data[8])
	resuming = true
	return true
