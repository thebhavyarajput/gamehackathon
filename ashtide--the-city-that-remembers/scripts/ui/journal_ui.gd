class_name JournalUI
extends CanvasLayer

const Style = preload("res://scripts/ui/harbour_style.gd")

var _player: PlayerController = null
var _current_street_state: StreetController.StreetState = StreetController.StreetState.NORMAL

@onready var hud_hint_label: Label = $HudHintPanel/HudHintLabel
@onready var overlay: Control = $Overlay
@onready var state_label: Label = $Overlay/Panel/Margin/VBox/StateLabel
@onready var memories_label: RichTextLabel = $Overlay/Panel/Margin/VBox/MemoriesLabel
@onready var trust_label: Label = $Overlay/Panel/Margin/VBox/TrustLabel
@onready var close_button: Button = $Overlay/Panel/Margin/VBox/CloseButton


func _ready() -> void:
	Style.dim(overlay)
	$Overlay/Panel.offset_left = -432
	$Overlay/Panel.offset_right = 432
	$Overlay/Panel.offset_top = -275
	$Overlay/Panel.offset_bottom = 275
	$Overlay/Panel.add_theme_stylebox_override("panel",Style.plate())
	var title := $Overlay/Panel/Margin/VBox/TitleLabel
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	title.text = "M E M O R Y    J O U R N A L"
	title.add_theme_color_override("font_color",Style.GOLD)
	title.add_theme_font_size_override("font_size",20)
	state_label.add_theme_color_override("font_color",Style.MIST)
	trust_label.add_theme_color_override("font_color",Style.MIST)
	memories_label.add_theme_constant_override("line_separation",4)
	Style.action(close_button)
	overlay.visible = false
	close_button.pressed.connect(close_journal)
	GameState.memory_collected.connect(_on_state_updated)
	GameState.trust_changed.connect(_on_trust_updated)
	_refresh_hint()


func setup(player: PlayerController) -> void:
	_player = player


func set_street_state(new_state: StreetController.StreetState) -> void:
	_current_street_state = new_state
	_refresh_contents()


func _input(event: InputEvent) -> void:
	if (event.is_action_pressed("journal") or (overlay.visible and event.is_action_pressed("ui_cancel"))) and not event.is_echo():
		if overlay.visible:
			close_journal()
			get_viewport().set_input_as_handled()
		elif _player != null and not _player.interaction_locked:
			open_journal()
			get_viewport().set_input_as_handled()


func open_journal() -> void:
	if _player == null:
		return
	_player.interaction_locked = true
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	_refresh_contents()
	overlay.visible = true
	close_button.grab_focus()


func close_journal() -> void:
	overlay.visible = false
	if _player != null:
		_player.interaction_locked = false
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED


func _refresh_hint() -> void:
	var count: int = GameState.unlocked_memories.size()
	hud_hint_label.text = "[J] Memory Journal (%d/5)" % count


func _refresh_contents() -> void:
	var state_names: Dictionary = {
		StreetController.StreetState.NORMAL: "Ruined street",
		StreetController.StreetState.FLOOD: "Flood Memory",
		StreetController.StreetState.FIRE: "Fire Memory",
		StreetController.StreetState.UNTOUCHED: "Untouched Illusion",
	}
	state_label.text = "LOW TIDE     /     %s      •      %d of 5 objects recovered" % [state_names.get(_current_street_state, "Unknown"), GameState.unlocked_memories.size()]

	var current = get_parent().campaign.district
	if current >= 0:
		state_label.text = preload("res://scripts/story/last_ferry.gd").NAMES[current].to_upper()+"    /    FIELD NOTES"
	var lines: PackedStringArray = []
	var order: Array[String] = ["wet_photo", "melted_badge", "clean_pass", "disaster_log", "voice_recorder"]
	for i: int in range(order.size()):
		var mem_id: String = order[i]
		if GameState.has_memory(mem_id):
			var data: Dictionary = GameState.MEMORY_DATA[mem_id]
			var image := ""
			if i == 0 or i == 4:
				var atlas := preload("res://assets/textures/evidence.png")
				var half := atlas.get_width()/2
				image = "[img=94x94 region=%d,0,%d,%d]res://assets/textures/evidence.png[/img]" % [0 if i==0 else half,half,half]
			var detail := "[color=#ffcf92][b]0%d    /    %s[/b][/color]\n%s" % [i+1,data["title"],data["description"]]
			lines.append(detail if image.is_empty() else "[table=2][cell]"+image+"[/cell][cell=expand]   "+detail+"[/cell][/table]")
		else:
			lines.append("[color=#8c9da6]0%d    /    Unrecovered[/color]\n" % (i + 1))

	var story := preload("res://scripts/story/last_ferry.gd")
	if GameState.tape_heard:
		var notes: PackedStringArray = []
		notes.append("[color=#83eff7]THE LAST FERRY     /     %d of 3 channels[/color]" % GameState.solved.size())
		for i in 3:
			var data: Dictionary = story.CASES[i]
			notes.append("[b]%s[/b]   •   %s" % [story.NAMES[i],"Recovered" if i in GameState.solved else "Open"])
			for j in [0,1,2,4]:
				if "%d/%d" % [i,j] in GameState.evidence:
					var item: Array = data.secret if j == 4 else data.sites[j]
					notes.append("[color=#ffcb89]%s[/color]\n%s" % [item[0],item[1]])
			if i in GameState.solved:
				notes.append(data.reveal)
			if GameState.wishes.has(str(i)):
				notes.append("Your decision  •  "+(data.request if GameState.wishes[str(i)] else data.other))
		var west := preload("res://scripts/story/west_line.gd")
		var chapters: PackedStringArray = []
		for i in range(4,8):
			if "%d/9" % i not in GameState.evidence:
				continue
			var file: Dictionary = west.FILES[i-4]
			chapters.append("[color=#83eff7]WEST LINE    /    %s[/color]" % story.NAMES[i])
			for j in 5:
				if "%d/%d" % [i,j] in GameState.evidence:
					var note: String = file.notes[j] if j<3 else (file.result if j==3 else file.private+"\n"+file.choices[int("%d/8" % i in GameState.evidence)])
					chapters.append("[color=#ffcb89]%s[/color]\n%s" % [file.places[j],note])
		lines = chapters + notes + lines
	memories_label.text = "\n\n".join(lines)

	trust_label.text = (
		"Trust  —  Mira: " + str(GameState.get_trust("child")) + "/3"
		+ "   |   Kabir: " + str(GameState.get_trust("guard")) + "/3"
		+ "   |   Dr. Sen: " + str(GameState.get_trust("scientist")) + "/3"
	)


func _on_state_updated(_id: String) -> void:
	_refresh_hint()
	if overlay.visible:
		_refresh_contents()


func _on_trust_updated(_npc: String, _val: int) -> void:
	if overlay.visible:
		_refresh_contents()
