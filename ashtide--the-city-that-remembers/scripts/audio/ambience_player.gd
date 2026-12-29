class_name AmbiencePlayer
extends AudioStreamPlayer

const AMBIENCE_DIR: String = "res://assets/audio/ambience/"
const TARGET_VOLUME_DB: float = -8.0
const SILENT_VOLUME_DB: float = -40.0
const FADE_SECONDS: float = 1.0

const STATE_FILES: Dictionary = {
	StreetController.StreetState.NORMAL: "ambience_normal",
	StreetController.StreetState.FLOOD: "ambience_flood",
	StreetController.StreetState.FIRE: "ambience_fire",
	StreetController.StreetState.UNTOUCHED: "ambience_untouched",
}

var _current_state: StreetController.StreetState = StreetController.StreetState.NORMAL
var _fade_tween: Tween


func _ready() -> void:
	volume_db = SILENT_VOLUME_DB
	play_for_state(StreetController.StreetState.NORMAL)


func play_for_state(state: StreetController.StreetState) -> void:
	_current_state = state
	var base_name: String = STATE_FILES.get(state, "ambience_normal")
	var target_path: String = _find_audio_path(base_name)

	if _fade_tween and _fade_tween.is_valid():
		_fade_tween.kill()

	if target_path.is_empty():
		if playing:
			_fade_tween = create_tween()
			_fade_tween.tween_property(self, "volume_db", SILENT_VOLUME_DB, FADE_SECONDS)
			_fade_tween.chain().tween_callback(stop)
		return

	var new_stream: AudioStream = load(target_path) as AudioStream
	if new_stream == null:
		return

	if new_stream is AudioStreamMP3:
		(new_stream as AudioStreamMP3).loop = true
	elif new_stream is AudioStreamOggVorbis:
		(new_stream as AudioStreamOggVorbis).loop = true
	elif new_stream is AudioStreamWAV:
		var wav_stream: AudioStreamWAV = new_stream as AudioStreamWAV
		wav_stream.loop_mode = AudioStreamWAV.LOOP_FORWARD
		wav_stream.loop_begin = 0
		wav_stream.loop_end = int(wav_stream.get_length() * wav_stream.mix_rate)

	if playing:
		_fade_tween = create_tween()
		_fade_tween.tween_property(self, "volume_db", SILENT_VOLUME_DB, FADE_SECONDS * 0.5)
		_fade_tween.chain().tween_callback(func() -> void:
			_start_stream(new_stream)
		)
	else:
		_start_stream(new_stream)


func _start_stream(new_stream: AudioStream) -> void:
	stream = new_stream
	volume_db = SILENT_VOLUME_DB
	play()
	_fade_tween = create_tween()
	_fade_tween.tween_property(self, "volume_db", TARGET_VOLUME_DB, FADE_SECONDS)


func _find_audio_path(base_name: String) -> String:
	for ext: String in [".mp3", ".ogg", ".wav"]:
		var candidate: String = "%s%s%s" % [AMBIENCE_DIR, base_name, ext]
		if ResourceLoader.exists(candidate):
			return candidate
	return ""
