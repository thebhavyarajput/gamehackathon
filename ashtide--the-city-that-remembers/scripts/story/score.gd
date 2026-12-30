extends RefCounted

const INTRO = preload("res://assets/audio/cinema/prologue.mp3")
const NIGHT = preload("res://assets/audio/cinema/memory.mp3")
const TENSION = preload("res://assets/audio/cinema/suspense.mp3")
const HOME = preload("res://assets/audio/cinema/reunion.mp3")


# Each cue belongs to its scene. No global music player survives a skip or restart.
static func play(parent: Node, stream: AudioStream, start: float, length: float) -> AudioStreamPlayer:
	var track := AudioStreamPlayer.new()
	parent.add_child(track)
	track.stream = stream
	track.play(start)
	if stream != INTRO:
		track.volume_db = -32.0
		var ramp := track.create_tween()
		ramp.tween_property(track,"volume_db",-1.5,0.45)
		ramp.tween_interval(length-1.55)
		ramp.tween_property(track,"volume_db",-48.0,1.1)
		ramp.tween_callback(track.stop)
	return track
