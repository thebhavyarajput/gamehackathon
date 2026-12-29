class_name AIClient
extends Node

signal reply_received(dialogue_text: String, emotion: String)
signal request_failed(error_message: String)

const WORKER_URL: String = "https://ashtide-ai-worker.ashtide-bhavya.workers.dev/chat"
const MAX_MESSAGE_LENGTH: int = 200
const REQUEST_COOLDOWN_MS: int = 2000
const MAX_SESSION_REQUESTS: int = 30
const ALLOWED_EMOTIONS: Array[String] = [
	"neutral",
	"nervous",
	"defensive",
	"calm",
	"sad",
	"suspicious",
	"relieved",
]

var _is_busy: bool = false
var _last_request_ms: int = -REQUEST_COOLDOWN_MS
var _session_requests: int = 0

@onready var http_request: HTTPRequest = $HTTPRequest


func _ready() -> void:
	http_request.timeout = 6.0
	http_request.accept_gzip = false
	http_request.request_completed.connect(_on_request_completed)


func is_busy() -> bool:
	return _is_busy


func send_character_message(
	npc_id: String,
	message: String,
	trust: int,
	unlocked_memories: Array[String],
	street_state: String
) -> void:
	if _is_busy:
		request_failed.emit("Please wait for the current reply.")
		return

	var clean_message: String = message.strip_edges()
	if clean_message.is_empty():
		request_failed.emit("Empty message.")
		return
	if clean_message.length() > MAX_MESSAGE_LENGTH:
		clean_message = clean_message.substr(0, MAX_MESSAGE_LENGTH)

	var now_ms: int = Time.get_ticks_msec()
	if now_ms - _last_request_ms < REQUEST_COOLDOWN_MS:
		request_failed.emit("Cooldown active.")
		return

	if _session_requests >= MAX_SESSION_REQUESTS:
		request_failed.emit("Session AI limit reached.")
		return

	_is_busy = true
	_last_request_ms = now_ms
	_session_requests += 1
	var headers: PackedStringArray = PackedStringArray(["Content-Type: application/json"])
	var payload: String = JSON.stringify({
		"npcId": npc_id,
		"message": clean_message,
		"trust": trust,
		"unlockedMemories": unlocked_memories,
		"streetState": street_state,
	})

	var err: Error = http_request.request(WORKER_URL, headers, HTTPClient.METHOD_POST, payload)
	if err != OK:
		_is_busy = false
		request_failed.emit("Failed to start request (code %d)" % err)


func _on_request_completed(
	result: int,
	response_code: int,
	_headers: PackedStringArray,
	body: PackedByteArray
) -> void:
	_is_busy = false

	if result != HTTPRequest.RESULT_SUCCESS:
		request_failed.emit("Connection failed (result %d)" % result)
		return

	var text_body: String = body.get_string_from_utf8()
	var parsed: Variant = JSON.parse_string(text_body)
	if not parsed is Dictionary:
		request_failed.emit("Invalid server response")
		return

	var data: Dictionary = parsed
	if response_code != 200 or not data.get("ok", false):
		var server_err: String = str(data.get("error", "HTTP %d" % response_code))
		request_failed.emit(server_err)
		return

	# Strictly validate structured reply; AI can never change street, trust, or ending.
	var raw_dialogue: Variant = data.get("dialogue", "")
	if not raw_dialogue is String:
		request_failed.emit("Invalid dialogue field")
		return

	var dialogue_text: String = (raw_dialogue as String).strip_edges()
	if dialogue_text.is_empty():
		request_failed.emit("Empty dialogue reply")
		return
	if dialogue_text.length() > 280:
		dialogue_text = dialogue_text.substr(0, 280)

	var raw_emotion: Variant = data.get("emotion", "neutral")
	var emotion: String = "neutral"
	if raw_emotion is String:
		var lowered: String = (raw_emotion as String).to_lower().strip_edges()
		if lowered in ALLOWED_EMOTIONS:
			emotion = lowered

	reply_received.emit(dialogue_text, emotion)
