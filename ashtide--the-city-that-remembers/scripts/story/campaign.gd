extends CanvasLayer

const Style = preload("res://scripts/ui/harbour_style.gd")

const Story = preload("res://scripts/story/last_ferry.gd")
const District = preload("res://scripts/story/district.gd")
const West = preload("res://scripts/story/west_line.gd")
const Outer = preload("res://scripts/story/outer_district.gd")
const Crossing = preload("res://scripts/story/crossing.gd")
var film
const ORIGIN := Vector3(230,0,0)
var world
var player: PlayerController
var zone: District
var map_view := preload("res://scripts/story/city_map.gd").new()
var shade := ColorRect.new()
var heading := Label.new()
var story_text := Label.new()
var actions := VBoxContainer.new()
var objective := preload("res://scripts/ui/field_hud.gd").new()
var panel := PanelContainer.new()
var district := -1
var target := Vector3.ZERO
var task := ""
var ending := false
var destination_name := ""
var state_before := 0
var restoring := false


func setup(main) -> void:
	world = main
	player = main.player
	layer = 26
	_style()
	GameState.memory_collected.connect(func(_id): checkpoint())
	GameState.trust_changed.connect(func(_id,_trust): checkpoint())
	world.street.state_changed.connect(func(_id): checkpoint())
	if GameState.resuming:
		GameState.resuming = false
		var saved := GameState.destination
		var restored := GameState.last_state
		restoring = true
		world.street.set_state(restored)
		# Opening a manual slot must not overwrite a newer autosave.
		if saved != -1:
			travel(saved)
		restoring = false
		refresh()
		if GameState.replay_switch and district == 3:
			GameState.replay_switch = false
			player.global_position = ORIGIN + Vector3(0,12.12,-22.5)
			final_choice()
		else:
			GameState.show_hud_message("Checkpoint restored   •   [J] Review the investigation")
	else:
		screen(-1,close)
		refresh()


func _style() -> void:
	add_child(objective)
	objective.setup(self)
	add_child(shade)
	shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	shade.color = Color(0.01,0.028,0.056,0.64)
	shade.hide()
	var center := CenterContainer.new()
	shade.add_child(center)
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	center.add_child(panel)
	panel.custom_minimum_size = Vector2(720,0)
	var bg := StyleBoxFlat.new()
	bg.bg_color = Color("08151cf5")
	bg.border_color = Style.GOLD
	bg.border_width_top = 3
	bg.content_margin_left = 38
	bg.content_margin_right = 38
	bg.content_margin_top = 26
	bg.content_margin_bottom = 28
	panel.add_theme_stylebox_override("panel",bg)
	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation",16)
	panel.add_child(column)
	column.add_child(heading)
	heading.add_theme_font_size_override("font_size",23)
	heading.add_theme_color_override("font_color",Style.GOLD)
	column.add_child(story_text)
	story_text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	story_text.add_theme_font_size_override("font_size",18)
	story_text.add_theme_constant_override("line_spacing",4)
	map_view.custom_minimum_size = Vector2(0,385)
	map_view.campaign = self
	column.add_child(map_view)
	map_view.hide()
	column.add_child(actions)
	actions.add_theme_constant_override("separation",7)


func card(title: String,body: String) -> void:
	player.interaction_locked = true
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	shade.show()
	objective.hide()
	heading.text = title
	story_text.text = body
	for button in actions.get_children():
		actions.remove_child(button)
		button.queue_free()


func option(text: String,callback: Callable) -> void:
	var button := Button.new()
	button.text = text
	Style.action(button,39)
	button.pressed.connect(callback)
	actions.add_child(button)
	if actions.get_child_count()==1:
		button.grab_focus()


func pages(list: Array,index: int,done: Callable) -> void:
	card(list[index][0],list[index][1])
	if index+1 < list.size():
		option("Continue",pages.bind(list,index+1,done))
	else:
		option("Continue",done)


func close() -> void:
	map_view.hide()
	story_text.show()
	shade.hide()
	player.interaction_locked = false
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	refresh()


func checkpoint() -> void:
	if ending or restoring:
		return
	GameState.destination = district
	GameState.last_state = world.street.current_state if district == -1 else state_before
	GameState.save_checkpoint()
	refresh()


func activate() -> void:
	if GameState.tape_heard:
		routes()
	else:
		pages(Story.TAPE,0,unlock_tram)


func unlock_tram() -> void:
	GameState.tape_heard = true
	checkpoint()
	routes()


func routes() -> void:
	card("NIGHT TRAM    /    04:17","Transmissions recovered    %d / 3       •       Wishes honoured    %d / 3\nSelect a stop. Your investigation is saved at each discovery." % [GameState.solved.size(),honoured()])
	for i in 3:
		var status := "  /  restored" if i in GameState.solved else ""
		if GameState.wishes.has(str(i)):
			status += "    •    " + ("wish honoured" if GameState.wishes[str(i)] else "wish declined")
		option("0%d     %s%s" % [i+1,Story.NAMES[i],status],travel.bind(i))
	if not GameState.solved.is_empty():
		option("West Line    /    "+("Incoming call from Mira" if west_count()==0 else "%d of 4 stops restored" % west_count()),west_routes)
	if GameState.solved.size()==3:
		option("04     Beacon Nine   /   Final crossing",travel.bind(3))
	if district >= 0:
		option("Return to the Central Pillar",travel.bind(-1))
	option("Keep exploring",close)


func honoured() -> int:
	return GameState.wishes.values().count(true)


func travel(id: int) -> void:
	if district == -1:
		state_before = world.street.current_state
	if zone:
		zone.get_parent().remove_child(zone)
		zone.queue_free()
		zone = null
	district = id
	player.velocity = Vector3.ZERO
	world.get_node("Player/InteractionDetector").message_panel.hide()
	player.camera_pivot.rotation = Vector3(-0.20,0,0)
	world.street.visible = id == -1
	world.journal_ui.hud_hint_label.text = "[J] Signals   %d / 3" % GameState.solved.size() if id >= 0 else "[J] Memory Journal (5/5)"
	for actor in [world.mira,world.kabir,world.dr_sen]:
		actor.visible = id == -1
	if id == -1:
		player.global_position = Vector3(0,0.12,-5)
		world.ambience_player.play_for_state(state_before)
		checkpoint()
		close()
		return
	zone = Outer.new() if id>=4 else District.new()
	world.add_child(zone)
	zone.position = ORIGIN
	zone.build(id,visit)
	for side in 4:
		preload("res://scripts/visuals/port.gd").horizon(zone,98,side*PI/2)
	# A hidden street also hides its sun. Give the active district its own key light.
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-50,-29,0)
	sun.light_color = Color(Story.COLORS[id]).lerp(Color.WHITE,0.65)
	sun.light_energy = 0.86
	sun.shadow_enabled = true
	sun.directional_shadow_max_distance = 60.0
	sun.shadow_opacity = 0.75
	zone.add_child(sun)
	world.ambience_player.play_for_state([1,2,3,0,0,2,1,3][id])
	player.global_position = ORIGIN + Vector3(0,0.1,54 if id>=4 else 29)
	for code in 5:
		if key(code) in GameState.evidence:
			zone.mark(code)
	if id>=4 and missing()==3:
		zone.unseal(true)
	if id in GameState.solved:
		zone.mark(3)
		if zone.train:
			zone.train.position.z = -67
	checkpoint()
	if key(9) in GameState.evidence:
		close()
	elif id>=4:
		screen(id,west_arrival)
	elif id == 3:
		pages(Story.TOWER,0,arrived)
	else:
		card(Story.NAMES[id].to_upper(),Story.CASES[id].arrival)
		option("Step off the tram",arrived)


func arrived() -> void:
	if key(9) not in GameState.evidence:
		GameState.evidence.append(key(9))
	checkpoint()
	close()


func key(code: int) -> String:
	return "%d/%d" % [district,code]


func visit(code: int) -> void:
	if code==5:
		if district>=4:
			west_routes()
		else:
			routes()
		return
	if district>=4:
		west_visit(code)
		return
	if code==6:
		final_choice()
		return
	var data: Dictionary = Story.CASES[district]
	if code < 3:
		if key(code) not in GameState.evidence:
			GameState.evidence.append(key(code))
			zone.mark(code)
			checkpoint()
		card(data.sites[code][0].to_upper(),data.sites[code][1])
		option("File in journal",close)
	elif code == 4:
		card(data.secret[0].to_upper(),data.secret[1])
		option(data.request,wish.bind(true))
		option(data.other,wish.bind(false))
		option("Decide later",close)
	elif district in GameState.solved:
		reveal()
	elif missing() < 3:
		card(data.console,"Three parts of the record are required. Follow the compass at the top of the screen to the remaining evidence.")
		option("Return",close)
	elif district == 0:
		ring_bell("")
	elif district == 2:
		treatment("")
	else:
		card(data.console.to_upper(),data.question+"\n\n[J] Review your notes after closing this panel.")
		for i in 3:
			option(data.answers[i],answer.bind(i))
		option("Check the evidence",close)


func missing() -> int:
	for code in 3:
		if key(code) not in GameState.evidence:
			return code
	return 3


func answer(index: int) -> void:
	var data: Dictionary = Story.CASES[district]
	if index != data.answer:
		card("SIGNAL LOST",data.hint)
		option("Try again",visit.bind(3))
		option("Return",close)
		return
	if district not in GameState.solved:
		GameState.solved.append(district)
		world.journal_ui.hud_hint_label.text = "[J] Signals   %d / 3" % GameState.solved.size()
		zone.mark(3)
		if zone.train:
			create_tween().bind_node(zone).tween_property(zone.train,"position:z",-67.0,4.5)
		checkpoint()
	reveal()


func reveal() -> void:
	var data: Dictionary = Story.CASES[district]
	card("CHANNEL  0%d    /    %s" % [district+1,Story.NAMES[district].to_upper()],data.reveal)
	option("Keep exploring",close)
	option("Call the night tram",routes)
	if west_count()==0:
		option("Answer an incoming call from nineteen-year-old Mira",west_routes)


func wish(accept: bool) -> void:
	var data: Dictionary = Story.CASES[district]
	var previous: int = 0
	if GameState.wishes.has(str(district)):
		previous = 1 if GameState.wishes[str(district)] else -1
	GameState.wishes[str(district)] = accept
	GameState.change_trust(data.role,(1 if accept else -1)-previous)
	if key(4) not in GameState.evidence:
		GameState.evidence.append(key(4))
		zone.mark(4)
	checkpoint()
	card(data.person.to_upper()+"    /    PRIVATE CHANNEL",data.reply if accept else data.decline)
	option("Return",close)


func final_choice() -> void:
	card("BEACON NINE    /    ONE TRANSMISSION","Below you, the street is still waiting for 04:18.\n\nAren’s hand hovers over the switch. This time you have all the time you need.\n\nWishes honoured   %d / 3    •    %s" % [honoured(),"Individual receivers available" if GameState.open_channel() else "Visit the three gold recordings to unlock the open channel."])
	option("Broadcast the full night to everyone",finish.bind(0))
	option("Erase the night for good",finish.bind(1))
	if GameState.open_channel():
		option("Give every household a choice",finish.bind(2))
	if west_count()==4:
		option("Cut the replay and answer the kitchens",breakfast)
	else:
		story_text.text += "\nWest Line   •   Restore all four stops for a fourth choice."
	option("Step away from the switch",close)
	option("Return to the tram network",routes)


func finish(index: int) -> void:
	ending = true
	var ep: Array = Story.EPILOGUES[index]
	var lines: Array = [[ep[0],ep[1]]]
	if index == 0:
		var coda := "Mira’s toy key is " + ("entered into evidence. Her name is cleared." if GameState.wishes.get("0",false) else "missing from the record. The rumours follow her home.")
		coda += "\n\n" + ("The family call stays sealed." if GameState.wishes.get("1",false) else "A little boy’s voice goes out across the harbour. Kabir turns off his radio.")
		coda += "\n\n" + ("Dr. Sen signs her name beside yours." if GameState.wishes.get("2",false) else "The inquiry lists the wipe as a machine fault.")
		lines.append(["THE PUBLIC RECORD",coda])
	lines.append([ep[0],ep[2]])
	world.ambience_player.play_for_state([0,3,1][index])
	panorama(index,lines)


func credits(index: int) -> void:
	GameState.record_ending(index)
	var lines: PackedStringArray = []
	for i in 4:
		var name: String = Story.EPILOGUES[i][0] if i < 3 else "IV   /   A PLACE AT THE TABLE"
		if i == index:
			lines.append("NOW PLAYING      "+name)
		elif i in GameState.outcomes:
			lines.append("RECOVERED        "+name)
		else:
			lines.append("—    Unheard transmission")
	var note := "Every ending recovered. The city clock reads 04:19." if GameState.outcomes.size()==4 else "Your discoveries are safe. Revisit the switch or take the tram back to any unfinished stop."
	card("ASHTIDE    /    %d OF 4 ENDINGS" % GameState.outcomes.size(),"THE CITY THAT REMEMBERS\n\n"+"\n".join(lines)+"\n\n"+note)
	option("Revisit the final choice",revisit)
	option("Return to main menu",world.ending_ui._on_restart)


func revisit() -> void:
	# Reload the environment to clear the finale camera, score and changed sky.
	GameState.destination = 3
	GameState.last_state = state_before
	GameState.resuming = true
	GameState.replay_switch = true
	get_tree().reload_current_scene()


func refresh() -> void:
	if district == 3:
		destination_name = "BEACON NINE"
		task = "Follow the gold ramps to the switch"
		target = ORIGIN + Vector3(-12,0,20)
	elif district >= 0:
		destination_name = Story.NAMES[district].to_upper()
		var code := missing()
		if district>=4:
			world.journal_ui.hud_hint_label.text = "[J] West Line   %d / 4" % west_count()
			if key(3) in GameState.evidence:
				code = 5 if key(4) in GameState.evidence else 4
			elif code==3 and player.global_position.z>ORIGIN.z-48:
				task = "Pass through the central gate"
				target = ORIGIN+Vector3(0,0,-49)
				return
		elif district in GameState.solved:
			code = 5 if GameState.wishes.has(str(district)) else 4
		for spot in zone.spots:
			if spot.get_meta("code")==code:
				target = spot.global_position
				task = ("Optional   •   " if code==4 else "") + spot.prompt_text
	else:
		destination_name = "LOW TIDE"
		var route := ["WetPhoto","Mira","MeltedBadge","Kabir","CleanPass","DrSen","DisasterLog","VoiceRecorder","MemoryEmitter"]
		var names := ["Find the Wet Photo","Show the photo to Mira","Sail to the northwest balcony","Show the badge to Kabir","Search the east alley","Show the pass to Dr. Sen","Search the west power room","Take the recorder","Use the Central Pillar"]
		var step := 8
		for i in 5:
			if not GameState.has_memory(GameState.MEMORY_DATA.keys()[i]):
				step = i*2
				if i > 0 and i < 4 and world.street.current_state != i:
					step -= 1
				break
		task = names[step]
		target = world.get_node(route[step]).global_position


func _process(_delta: float) -> void:
	if player == null:
		return
	objective.visible = not player.interaction_locked
	if not objective.visible:
		return
	if player.global_position.y < -6.0:
		recover()
	if district == -1 and world.street.current_state == 1 and GameState.has_memory("wet_photo") and not GameState.has_memory("melted_badge"):
		var pier: Vector3 = world.get_node("MeltedBadge").global_position
		var near_pier: bool = world.boat.global_position.distance_to(Boat.LANDING) < 3.25 if player.is_in_boat else player.global_position.distance_to(pier) < 3.5
		if player.is_in_boat:
			target = pier
			task = "Press E to step onto the balcony" if near_pier else "Sail north along the street to the balcony"
		elif near_pier and player.global_position.y > 1.24:
			target = pier
			task = "Walk onto the balcony and take the badge"
		else:
			target = world.boat.global_position
			task = "Board the boat with E"
	if district == 3:
		var p := player.global_position - ORIGIN
		# Clear the rail ends before sending the player across each landing.
		if p.y < 0.3 and (absf(p.x+12)>2.6 or p.z>20):
			target = ORIGIN + Vector3(-12,0,22)
		elif p.y < 3.95 or (p.y < 4.2 and p.x < -9 and p.z > -22):
			target = ORIGIN + Vector3(-12,4,-24)
		elif p.y < 4.2 and p.z <= -20 and absf(p.x) > 1.3:
			target = ORIGIN + Vector3(0,4,-24)
		elif p.y < 7.95 or (p.y < 8.2 and p.x < 3 and p.z < 22):
			target = ORIGIN + Vector3(0,8,24)
		elif p.y < 8.2 and p.z >= 20 and absf(p.x-12) > 1.3:
			target = ORIGIN + Vector3(12,8,24)
		elif p.y < 11.95 or (p.x > 9 and p.z > -22):
			target = ORIGIN + Vector3(12,12,-24)
		else:
			target = ORIGIN + Vector3(0,12,-24)
	if district>=4 and task=="Pass through the central gate" and player.global_position.z<=-48:
		refresh()


func recover() -> void:
	if player.is_in_boat:
		world.boat.exit_boat()
	player.velocity = Vector3.ZERO
	if district < 0:
		player.global_position = Vector3(-1.85,0.15,14)
		world.boat.reset_berth()
	else:
		player.global_position = ORIGIN + Vector3(0,0.15,54 if district>=4 else 29)
	player.camera_pivot.rotation = Vector3(-0.2,0,0)
	close()
	GameState.show_hud_message("Back at the stop. Your discoveries are safe.")


func _input(event: InputEvent) -> void:
	if ending or player == null:
		return
	if event is InputEventKey and event.pressed and not event.echo and event.keycode==KEY_M:
		if map_view.visible and shade.visible:
			close()
		elif not player.interaction_locked:
			card(destination_name+"     /     DISTRICT MAP","")
			story_text.hide()
			map_view.show()
			map_view.queue_redraw()
			option("Close map    [M]",close)
			option("Return to district entrance" if district >= 0 else "Return to the street and reset the boat",recover)
		else:
			return
		get_viewport().set_input_as_handled()


# Physical controls at the quay and orchard use sequences the player can reconstruct.
func ring_bell(sequence: String) -> void:
	if sequence.length()==3:
		answer(1 if sequence=="SLS" else 0)
		return
	var beats := ""
	for beat in sequence:
		beats += "SMALL     " if beat=="S" else "LARGE     "
	card("PIER BELL    /    %d OF 3" % sequence.length(),"Send Isha’s call across the water.\n\n"+beats+"—")
	option("Strike the small bell",ring_bell.bind(sequence+"S"))
	option("Strike the large bell",ring_bell.bind(sequence+"L"))
	option("Step back",close)


func treatment(sequence: String) -> void:
	if sequence.length()==3:
		answer(0 if sequence=="WBG" else 1)
		return
	var questions := ["Which ampoule could give Isha back to the city?","What did Aren sign for?","What did Sen give the city instead?"]
	card("ROOT ARCHIVE    /    %d OF 3" % (sequence.length()+1),questions[sequence.length()]+"\n\nReconstruct the three entries in the medical chart.")
	for color in ["Green","White","Blue"]:
		option(color,treatment.bind(sequence+color.left(1)))
	option("Step back",close)


func panorama(index: int,lines: Array) -> void:
	var score = preload("res://scripts/story/score.gd")
	world.ambience_player.cinematic(true)
	var finale := score.play(self,[score.TENSION,score.NIGHT,score.HOME][index],2,7)
	# A short, skippable view of the city responding to the chosen broadcast.
	var camera := Camera3D.new()
	zone.add_child(camera)
	camera.position = Vector3(0,17,-28)
	for spot in zone.spots:
		spot.get_meta("badge").hide()
	camera.look_at(ORIGIN+Vector3(0,9,30))
	camera.fov = 60
	camera.make_current()
	for canvas in [world.journal_ui,world.pause_menu,player.get_node("InteractionHUD")]:
		canvas.hide()
	var env: Environment = world.street.world_environment.environment
	var sky: Color = [Color("883c33"),Color("101d3b"),Color("d78562")][index]
	var tween := create_tween().set_parallel()
	tween.tween_property(camera,"position",Vector3(0,18,-8),6.0).set_trans(Tween.TRANS_SINE)
	tween.tween_property(env,"background_color",sky,3.0)
	tween.tween_property(env,"fog_light_color",sky,3.0)
	tween.tween_property(env,"fog_density",0.009,2.0)
	var color: Color = [Color("ff9270"),Color("8bb8ed"),Color("fff5b5")][index]
	for k in 36:
		if index==2 and k%5==0:
			continue
		var block := MeshInstance3D.new()
		block.mesh = BoxMesh.new()
		block.scale = Vector3(2.2,0.62,0.2)
		block.position = Vector3((k%12-5.5)*3.8,9+floori(k/12.0)*2.1,42)
		block.material_override = zone.material(color,true)
		zone.add_child(block)
		block.visible = index==1
		tween.tween_callback(block.set_visible.bind(index!=1)).set_delay(0.35+k*(0.1 if index==2 else 0.032))
	shade.hide()
	var proceed := Button.new()
	proceed.text = "04:18     /     Continue"
	add_child(proceed)
	proceed.set_anchors_and_offsets_preset(Control.PRESET_CENTER_BOTTOM)
	proceed.offset_left = -140
	proceed.offset_right = 140
	proceed.offset_top = -90
	proceed.offset_bottom = -42
	proceed.pressed.connect(func():
		world.ambience_player.cinematic(false)
		finale.stop()
		finale.queue_free()
		proceed.queue_free()
		pages(lines,0,credits.bind(index))
	)
	proceed.grab_focus()


func screen(kind: int,done: Callable) -> void:
	film = Crossing.new()
	add_child(film)
	film.play(self,kind,done)


func west_count() -> int:
	var n := 0
	for i in range(4,8):
		if "%d/3" % i in GameState.evidence:
			n += 1
	return n


func west_routes() -> void:
	var n := west_count()
	var line := "MIRA    I’m on the other side of the glass. Take the westbound tram. I’ll keep talking until you find me."
	if n==4:
		line = "Sixty-three kitchens are listening. Recover the three main signals and climb Beacon Nine to answer them."
	elif n>0:
		line = "The next call comes from "+Story.NAMES[n+4]+". Gold recordings change what comes home with you."
	card("WEST LINE    /    %d OF 4" % n,line)
	for i in range(4,mini(8,5+n)):
		option(Story.NAMES[i]+("    /    restored" if "%d/3" % i in GameState.evidence else "    /    live"),travel.bind(i))
	option("Main line and Beacon Nine",routes)
	option("Stay here",close)


func west_arrival() -> void:
	card(Story.NAMES[district].to_upper(),West.FILES[district-4].arrival)
	option("Follow the signal",arrived)


func west_visit(code: int) -> void:
	var data: Dictionary = West.FILES[district-4]
	if code<3:
		if key(code) not in GameState.evidence:
			GameState.evidence.append(key(code))
			zone.mark(code)
			if missing()==3:
				zone.unseal(false)
			checkpoint()
		card(data.places[code].to_upper(),data.notes[code])
		option("Go through the central gate" if missing()==3 else "File in journal",close)
	elif code==4:
		card(data.places[4].to_upper(),data.private)
		for choice in 2:
			option(data.choices[choice],keepsake.bind(choice))
		option("Decide later",close)
	elif key(3) in GameState.evidence:
		west_result()
	elif missing()<3:
		card("CIRCUIT OPEN","Recover the three records first.")
		option("Return",close)
	else:
		machine(0)


func keepsake(choice: int) -> void:
	if key(4) not in GameState.evidence:
		GameState.evidence.append(key(4))
		zone.mark(4)
	GameState.evidence.erase(key(8))
	if choice==1:
		GameState.evidence.append(key(8))
	checkpoint()
	close()


func machine(step: int) -> void:
	var data: Dictionary = West.FILES[district-4]
	var seq: Array = data.sequence if data.has("sequence") else [data.correct]
	if step==seq.size():
		GameState.evidence.append(key(3))
		zone.mark(3)
		checkpoint()
		west_result()
		return
	card(data.places[3].to_upper(),data.prompt+("\n\nStroke %d of 3" % (step+1) if seq.size()>1 else ""))
	for i in 3:
		option(data.answers[i],machine.bind(step+1) if i==seq[step] else retry_machine)
	option("Step away",close)


func retry_machine() -> void:
	card("CONNECTION LOST",West.FILES[district-4].hint)
	option("Reset",machine.bind(0))
	option("Review the journal outside   [J]",close)


func west_result() -> void:
	card("LIVE    /    "+Story.NAMES[district].to_upper(),West.FILES[district-4].result)
	option("Take the westbound tram",west_routes)
	option("Keep exploring",close)


func breakfast() -> void:
	ending = true
	screen(-2,homecoming)


func homecoming() -> void:
	var lines := [
		["IV    /    A PLACE AT THE TABLE","You pull the replay fuse. For the first time in eleven years, the recording stops before Isha asks for help.\n\nYou say into the pipe, “I opened the gate. I knew about the coolant.”\n\nSomeone asks you to repeat it. You do. Then a third time, for a man who’s gone to get a pencil."],
		["THURSDAY    /    FLAT 6B","Your legs give way as you step out of the chair. Mira catches you. For a terrible second you look past her, searching for the child in yellow.\n\n“I know,” she says. “You got old too.”\n\nShe gives you the chipped cup. There’s a fresh crack where the handle used to be."]]
	var echoes: PackedStringArray = []
	for i in range(4,8):
		if "%d/4" % i in GameState.evidence:
			echoes.append(West.FILES[i-4].echo[int("%d/8" % i in GameState.evidence)])
	if not echoes.is_empty():
		lines.append(["WHAT YOU BROUGHT HOME","\n\n".join(echoes)])
	lines.append(["ONE YEAR LATER    /    04:17","The inquiry has taken your licence. Every Thursday you make breakfast for the people who testified against you. This morning there are sixty-four places.\n\nA girl at the door asks if the empty chair is for the captain.\n\n“It was,” you say. You pull it out for her.\n\nOut on the water the ferry sounds three notes. The whole kitchen answers."])
	pages(lines,0,credits.bind(3))
