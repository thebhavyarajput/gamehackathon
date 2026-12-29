class_name VoicePlayer
extends AudioStreamPlayer

const VOICE_DIR: String = "res://assets/audio/voices/"


func play_line(npc_id: String, line_key: String) -> void:
	var file_prefix: String = _npc_prefix(npc_id)
	var mp3_path: String = "%s%s_%s.mp3" % [VOICE_DIR, file_prefix, line_key]
	var ogg_path: String = "%s%s_%s.ogg" % [VOICE_DIR, file_prefix, line_key]

	var target_path: String = ""
	if ResourceLoader.exists(mp3_path):
		target_path = mp3_path
	elif ResourceLoader.exists(ogg_path):
		target_path = ogg_path
	else:
		return

	var stream_res: AudioStream = load(target_path) as AudioStream
	if stream_res == null:
		return

	stop()
	stream = stream_res
	play()


func stop_voice() -> void:
	stop()


func _npc_prefix(npc_id: String) -> String:
	match npc_id:
		"child":
			return "mira"
		"guard":
			return "voss"
		"scientist":
			return "kael"
		_:
			return npc_id
