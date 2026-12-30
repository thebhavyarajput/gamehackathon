extends Control

signal resume_requested

const GOLD := Color("f2c283")
const PAPER := Color("ebeee9")
const MIST := Color("a5bec2")
const PLACES = preload("res://scripts/story/last_ferry.gd").NAMES

var in_game := false
var panel := Control.new()
var list := VBoxContainer.new()
var status := Label.new()
var section := Label.new()
var back_action: Callable
var changing := false


func _ready() -> void:
	if not in_game:
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	var sky := ColorRect.new()
	add_child(sky)
	sky.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	var sea := ShaderMaterial.new()
	sea.shader = preload("res://scripts/visuals/menu_sea.gdshader")
	sea.set_shader_parameter("harbour",preload("res://assets/textures/harbour.png"))
	sea.set_shader_parameter("paused_view",in_game)
	sky.material = sea
	add_child(panel)
	panel.size = Vector2(460,562)
	panel.draw.connect(_wordmark)
	_label(panel,"T H E   C I T Y   T H A T   R E M E M B E R S",13,GOLD,Vector2(3,95))
	panel.add_child(section)
	section.position = Vector2(2,161)
	_type(section,13,MIST)
	panel.add_child(list)
	list.position = Vector2(0,193)
	list.add_theme_constant_override("separation",4)
	panel.add_child(status)
	status.position = Vector2(2,487)
	status.size = Vector2(440,66)
	status.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_type(status,15,MIST)
	var footer := _label(self,"04:17     /     THE LAST FERRY",12,PAPER,Vector2.ZERO)
	footer.set_anchors_and_offsets_preset(PRESET_BOTTOM_RIGHT)
	footer.position -= Vector2(45,32)
	resized.connect(_layout)
	_layout()
	if not in_game:
		home()


func _layout() -> void:
	var factor := minf(size.y/648.0,size.x/550.0)
	panel.scale = Vector2.ONE * factor
	panel.position = Vector2(size.x*.079,(size.y-540*factor)*.5)


func _wordmark() -> void:
	# Hand-drawn monoline letterforms, with an open crossbar on the A.
	var paths := [
		[0,75,24,14,48,75], [9,55,30,55],
		[105,22,98,16,87,14,76,15,68,20,65,27,67,35,74,40,97,48,104,54,105,63,101,70,93,74,80,75,70,72,64,67],
		[127,14,127,75],[168,14,168,75],[127,44,168,44],
		[187,16,235,16],[211,16,211,75],[255,14,255,75],
		[281,16,298,16,311,19,319,26,324,37,324,52,320,63,312,70,299,73,281,73,281,14],
		[385,16,347,16,347,73,385,73],[347,44,377,44]]
	for path in paths:
		var points := PackedVector2Array()
		for index in range(0,path.size(),2):
			points.append(Vector2(path[index],path[index+1]))
		if path[0] == 105:
			var smooth := PackedVector2Array()
			for i in range(points.size()-1):
				for k in 6:
					smooth.append(points[i].cubic_interpolate(points[i+1],points[maxi(0,i-1)],points[mini(points.size()-1,i+2)],k/6.0))
			smooth.append(points[-1])
			points = smooth
		panel.draw_polyline(points,PAPER,4.0,true)
	panel.draw_line(Vector2(3,139),Vector2(385,139),Color("63818a88"),1)
	panel.draw_line(Vector2(3,139),Vector2(52,139),GOLD,2)


func _type(item: Control, font_size: int, tint: Color) -> void:
	item.add_theme_font_size_override("font_size",font_size)
	item.add_theme_color_override("font_color",tint)


func _label(parent: Control, caption: String, pixels: int, tint: Color, at: Vector2) -> Label:
	var label := Label.new()
	parent.add_child(label)
	label.text = caption
	label.position = at
	_type(label,pixels,tint)
	return label


func _page(title: String, hint: String, back: Callable) -> void:
	for item in list.get_children():
		list.remove_child(item)
		item.queue_free()
	section.text = title
	status.text = hint
	back_action = back


func _button(caption: String, action: Callable, enabled := true, small := false) -> Button:
	var button := Button.new()
	button.text = caption
	button.disabled = not enabled
	button.alignment = HORIZONTAL_ALIGNMENT_LEFT
	button.custom_minimum_size = Vector2(393,48)
	_type(button,16 if small else 21,PAPER)
	button.add_theme_color_override("font_disabled_color",Color("738489"))
	var normal := StyleBoxFlat.new()
	normal.bg_color = Color.TRANSPARENT
	normal.content_margin_left = 18
	var selected := normal.duplicate() as StyleBoxFlat
	selected.bg_color = Color("d5ae721f")
	selected.border_color = GOLD
	selected.border_width_left = 3
	for state in ["normal","disabled","hover","pressed"]:
		button.add_theme_stylebox_override(state,normal)
	button.add_theme_stylebox_override("focus",selected)
	for state in ["hover","focus","pressed"]:
		button.add_theme_color_override("font_"+state+"_color",GOLD)
	button.pressed.connect(action)
	button.mouse_entered.connect(func():
		if not button.disabled:
			button.grab_focus())
	list.add_child(button)
	return button


func home() -> void:
	if in_game:
		_page("P A U S E D","P   Resume      /      J   Journal      /      Q   Echo scan",resume_requested.emit)
		_button("Resume",resume_requested.emit).grab_focus()
		_button("Save Game",_slots.bind(true))
		_button("Load Game",_slots.bind(false))
		_button("Settings",_settings)
		_button("Main Menu",_leave)
		return
	var latest := -1
	var stamp := -1
	for i in 4:
		var path := GameState.slot_path(i)
		if not GameState.read_save(path).is_empty():
			var modified := FileAccess.get_modified_time(path)
			if modified > stamp:
				latest = i
				stamp = modified
	_page("M A I N   M E N U","WASD   Move     /     C   Walk     /     Shift   Sprint\nE   Interact     /     V   Camera     /     P   Pause and save",Callable())
	var resume := _button("Continue",_load.bind(latest),latest >= 0)
	var start := _button("New Game",_new_game)
	_button("Load Game",_slots.bind(false))
	_button("Settings",_settings)
	if latest >= 0:
		resume.grab_focus()
		status.text = _summary(GameState.read_save(GameState.slot_path(latest))) + "\n%d of 4 endings discovered" % GameState.outcomes.size()
	else:
		start.grab_focus()


func _summary(data: Array) -> String:
	var place := int(data[7])
	return "%s    /    %d of 5 memories" % ["Low Tide" if place == -1 else PLACES[place],data[0].size()]


func _slots(saving: bool) -> void:
	_page("S A V E   G A M E" if saving else "L O A D   G A M E","Progress resumes at the district entrance.\nSaves are stored on this device.",home)
	var first: Button
	for i in range(1 if saving else 0,4):
		var path := GameState.slot_path(i)
		var data := GameState.read_save(path)
		var exists := FileAccess.file_exists(path)
		var caption := "Auto" if i == 0 else "0%d" % i
		if data.is_empty():
			caption += "     Unavailable" if exists else "     Empty slot"
		else:
			var date := Time.get_datetime_string_from_unix_time(FileAccess.get_modified_time(path),true)
			caption += "     "+_summary(data)+"\n          "+date.left(16)+" UTC"
		var action := _save.bind(i) if saving else _load.bind(i)
		var button := _button(caption,action,saving or not data.is_empty(),true)
		if not button.disabled and first == null:
			first = button
	var back := _button("Back",home)
	(first if first else back).grab_focus()


func _save(index: int) -> void:
	if FileAccess.file_exists(GameState.slot_path(index)):
		_confirm("Replace the save in slot 0%d?" % index,_write.bind(index),_slots.bind(true))
	else:
		_write(index)


func _write(index: int) -> void:
	var ok := GameState.write_save(GameState.slot_path(index))
	_slots(true)
	status.text = "Saved to slot 0%d." % index if ok else "Save failed. Check device storage."


func _confirm(message: String, action: Callable, cancel: Callable) -> void:
	_page("C O N F I R M","",cancel)
	var question := _label(list,message,17,PAPER,Vector2.ZERO)
	question.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	question.custom_minimum_size = Vector2(393,72)
	_button("Confirm",action)
	_button("Cancel",cancel).grab_focus()


func _new_game() -> void:
	if FileAccess.file_exists(GameState.CHECKPOINT):
		_confirm("Your next discovery replaces the autosave. Manual saves and unlocked endings are kept.",_start,home)
	else:
		_start()


func _start() -> void:
	GameState.reset_all()
	_switch("res://scenes/main.tscn")


func _load(index: int) -> void:
	if in_game:
		_confirm("Load this save and leave the current investigation?",_restore.bind(index),_slots.bind(false))
	else:
		_restore(index)


func _restore(index: int) -> void:
	if GameState.load_checkpoint(GameState.slot_path(index)):
		_switch("res://scenes/main.tscn")
	else:
		status.text = "Save unavailable. Choose another slot."


func _leave() -> void:
	_confirm("Return to the title screen? Unsaved progress will be lost.",_switch.bind("res://scenes/ui/main_menu.tscn"),home)


func _switch(scene: String) -> void:
	if changing:
		return
	changing = true
	GameState.save_profile()
	get_tree().paused = false
	if get_tree().change_scene_to_file(scene) != OK:
		changing = false
		get_tree().paused = in_game
		status.text = "Could not open the scene."


func _settings() -> void:
	_page("S E T T I N G S","WASD   Move or sail    /    C   Walk    /    Shift   Sprint\nE   Interact    /    V   Camera    /    M   Map    /    Q   Scan",_apply)
	_slider("Master volume",0,1,.05,GameState.master_volume,GameState.set_master_volume).grab_focus()
	_slider("Mouse sensitivity",.001,.008,.0005,GameState.mouse_sensitivity,GameState.set_mouse_sensitivity)
	_slider("Camera motion",0,1,.05,GameState.camera_motion,func(value): GameState.camera_motion = value)
	_button("Back",_apply)


func _slider(caption: String, low: float, high: float, step: float, current: float, setter: Callable) -> HSlider:
	var label := _label(list,"",17,PAPER,Vector2.ZERO)
	var bar := HSlider.new()
	bar.custom_minimum_size = Vector2(393,34)
	bar.min_value = low
	bar.max_value = high
	bar.step = step
	bar.value = current
	list.add_child(bar)
	bar.value_changed.connect(func(v):
		setter.call(v)
		label.text = caption+"     "+(str(roundi(v*100))+"%" if high == 1 else "%.4f" % v))
	bar.value_changed.emit(current)
	return bar


func _apply() -> void:
	GameState.save_profile()
	home()


func _input(event: InputEvent) -> void:
	if visible and event.is_action_pressed("ui_cancel") and back_action.is_valid():
		get_viewport().set_input_as_handled()
		back_action.call()
