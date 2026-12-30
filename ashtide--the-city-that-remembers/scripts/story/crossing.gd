extends CanvasLayer

const Style = preload("res://scripts/ui/harbour_style.gd")

const Score = preload("res://scripts/story/score.gd")
var track: AudioStreamPlayer
var previous_msaa: int
var witness: Node3D
var firelight: OmniLight3D
var campaign
var camera := Camera3D.new()
var previous: Camera3D
var set_root := Node3D.new()
var ocean: ShaderMaterial
var ferry := Node3D.new()
var caption := Label.new()
var slug := Label.new()
var fade := ColorRect.new()
var shots: Array
var elapsed := 0.0
var cut := 0
var after: Callable
var hidden: Array = []
var stopped := false
const PORT := Vector3(-230,0,0)


func play(owner_campaign,kind: int,done: Callable) -> void:
	campaign = owner_campaign
	after = done
	layer = 45
	var world = campaign.world
	world.ambience_player.cinematic(true)
	campaign.player.interaction_locked = true
	campaign.shade.hide()
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	previous = get_viewport().get_camera_3d()
	previous_msaa = get_viewport().msaa_3d
	if kind == -1 and previous_msaa == Viewport.MSAA_DISABLED:
		get_viewport().msaa_3d = Viewport.MSAA_2X
	world.add_child(camera)
	camera.make_current()
	camera.fov = 55
	for node in [world.journal_ui,world.pause_menu,campaign.player.get_node("InteractionHUD"),world.mira.name_label,world.kabir.name_label,world.dr_sen.name_label]:
		if node.visible:
			hidden.append(node)
			node.hide()
	if kind < 0:
		world.add_child(set_root)
		set_root.position = PORT
		harbour()
	else:
		set_root.free()
		ferry.free()
		for spot in campaign.zone.spots:
			var badge: Label3D = spot.get_meta("badge")
			hidden.append(badge)
			badge.hide()
	var origin: Vector3 = campaign.ORIGIN
	if kind == -1:
		shots = [
			[5.0,PORT+Vector3(-18,3.2,23),PORT+Vector3(-10,2.4,18),PORT+Vector3(-6,4,0),"ASHTIDE    /    ELEVEN YEARS EARLIER","Eleven years ago, the last ferry crossed this harbour."],
			[5.0,PORT+Vector3(11,2,13),PORT+Vector3(7,3,10),PORT+Vector3(0,2,0),"NIGHT FERRY    /    04:15:30","At the far bank, the captain turned her boat around."],
			[4.3,PORT+Vector3(15.25,2.08,-12.2),PORT+Vector3(16.57,2.04,-15.55),PORT+Vector3(17.6,2.02,-17.86),"CHANNEL NINE    /    LAST CONTACT","Someone on the burning pier was still waving."],
			[5.0,Vector3(0,7,17),Vector3(0,2.6,13),Vector3(-2.4,1,9.5),"LOW TIDE    /    04:17","Every morning at four seventeen, the empty harbour sounds her horn."],
			[4.7,Vector3(0.15,1.38,10.2),Vector3(-1.53,1.2,9.62),Vector3(-2.4,1.14,9.5),"MIRA    /    AGE EIGHT","Only the girl in the yellow coat answers."],
			[5.4,Vector3(-0.54,1.88,3.28),Vector3(-0.22,1.57,2.75),Vector3(0,1.29,2),"THE LAST FERRY    /    CHAPTER ONE","Look inside your cuff. In your own hand. Ask the girl about the photo."]]
	elif kind == -2:
		shots = [
			[5.2,PORT+Vector3(-19,4,14),PORT+Vector3(-9,3,13),PORT+Vector3(-5,2,0),"THE FIRST THURSDAY    /    04:18","MIRA     You missed the last ferry, Aren."],
			[6.0,PORT+Vector3(11,6,14),PORT+Vector3(16,9,20),PORT+Vector3(2,2,0),"THE FIRST THURSDAY    /    04:19","AREN     Good. I’ll stay for breakfast."]]
	else:
		var titles := ["Mira is calling from outside the reconstruction.","Somebody has put a price on the last three seconds.","A wheel turns against the tide.","The ferry has been waiting eleven years for a crew."]
		var lines := ["MIRA     Look at the windows. Find the one where you’re still awake.","KABIR     If you hear my boy, let him finish speaking.","SEN     We kept the pump running. Even after the tide went out.","MIRA     Mind the step. My feet remember it better than I do."]
		var i := kind-4
		shots = [
			[4.4,origin+Vector3(3,20,53),origin+Vector3(-2,10,36),origin+Vector3(0,4,-8),"WEST LINE    /    "+campaign.Story.NAMES[kind].to_upper(),titles[i]],
			[4.6,origin+Vector3(-3,5,-15),origin+Vector3(2,3,-29),origin+Vector3(0,6,-48),"INCOMING CALL    /    LIVE",lines[i]]]
	bars()
	match kind:
		-1: track = Score.play(self,Score.INTRO,0,29.4)
		-2: track = Score.play(self,Score.HOME,1.7,11.2)
		4: track = Score.play(self,Score.NIGHT,1,9)
		5: track = Score.play(self,Score.TENSION,0,9)
		6: track = Score.play(self,Score.TENSION,2.8,9)
		7: track = Score.play(self,Score.HOME,0.2,9)
	_process(0)


func bars() -> void:
	for bottom in [false,true]:
		var strip := ColorRect.new()
		add_child(strip)
		strip.color = Color("030812")
		strip.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE if bottom else Control.PRESET_TOP_WIDE)
		if bottom:
			strip.offset_top = -91
		else:
			strip.offset_bottom = 62
	add_child(slug)
	slug.position = Vector2(32,19)
	slug.add_theme_color_override("font_color",Style.GOLD)
	add_child(caption)
	caption.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
	caption.offset_top = -87
	caption.offset_bottom = -6
	caption.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	caption.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	caption.add_theme_font_size_override("font_size",21)
	caption.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	add_child(fade)
	fade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	fade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var skip := Button.new()
	add_child(skip)
	skip.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT)
	skip.offset_left = -191
	skip.offset_right = -25
	skip.offset_top = 12
	skip.offset_bottom = 49
	Style.action(skip,34)
	skip.add_theme_font_size_override("font_size",13)
	skip.text = "SPACE    /    SKIP"
	skip.pressed.connect(finish)


func _input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo and event.keycode in [KEY_SPACE,KEY_ENTER]:
		get_viewport().set_input_as_handled()
		finish()


func _process(delta: float) -> void:
	if stopped or shots.is_empty():
		return
	elapsed += delta
	var shot: Array = shots[cut]
	while elapsed >= shot[0]:
		cut += 1
		if cut == shots.size():
			finish()
			return
		elapsed -= shot[0]
		shot = shots[cut]
	var t: float = elapsed/shot[0]
	var p: Vector3 = shot[1]
	camera.global_position = p.lerp(shot[2],smoothstep(0,1,t))
	camera.fov = 55.0
	if witness and cut == 2:
		camera.fov = 42.0
	elif witness and cut == 4:
		camera.fov = 35.0
	camera.look_at(shot[3])
	slug.text = shot[4]
	caption.text = shot[5]
	fade.color = Color(0.006,0.012,0.028,1-smoothstep(0,0.36,minf(elapsed,shot[0]-elapsed)))
	if is_instance_valid(ferry):
		set_root.visible = cut < 3
		var time := (cut*5.0+elapsed) if cut<=2 else 14.3
		ferry.position = Vector3(-11+1.5*time,0.15*sin(1.6*time),0)
		ocean.set_shader_parameter("vessel",ferry.global_position.x)
		ferry.rotation.x = 0.035*sin(time)
		if witness:
			var cast := witness.get_node("Cast") as Node3D
			var beat := time*5.3+0.35*sin(2.0*time)
			cast.rotation.z = 0.024*sin(beat)
			cast.get_node("Head").rotation = Vector3(0.04*sin(beat),0.11*cos(2.2*time),-cast.rotation.z)
			cast.get_node("RightArm").rotation.z = 1.95+0.20*sin(beat)
			cast.get_node("RightArm/RightForearm").rotation.z = 0.77+0.35*sin(beat-0.48)
			cast.get_node("LeftArm").rotation.z = -1.81-0.24*sin(beat+1.2)
			cast.get_node("LeftArm/LeftForearm").rotation.z = -0.87-0.38*sin(beat+0.72)
			firelight.light_energy = 3.2+0.6*sin(time*15.0)+0.4*cos(time*23.0)


func finish() -> void:
	if stopped:
		return
	stopped = true
	get_viewport().msaa_3d = previous_msaa as Viewport.MSAA
	campaign.world.ambience_player.cinematic(false)
	if track:
		track.stop()
	for node in hidden:
		node.show()
	previous.make_current()
	camera.queue_free()
	if is_instance_valid(set_root):
		set_root.queue_free()
	hide()
	queue_free()
	after.call()


func hull(parent: Node3D,p: Vector3,dims: Vector3,c: String,lit := false) -> void:
	var m := MeshInstance3D.new()
	parent.add_child(m)
	m.mesh = BoxMesh.new()
	m.position = p
	m.scale = dims
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(c)
	mat.emission_enabled = lit
	mat.emission = Color(c)
	mat.emission_energy_multiplier = 0.46
	mat.metallic = 0.34
	mat.roughness = 0.39
	m.material_override = mat


func harbour() -> void:
	var port := preload("res://scripts/visuals/port.gd")
	for i in 4:
		port.horizon(set_root,82,i*PI/2)
	port_details()
	if not campaign.ending:
		port.pier_fire(set_root)
		firelight = set_root.get_child(-1)
		witness = preload("res://assets/characters/KabirSignal.glb").instantiate()
		set_root.add_child(witness)
		witness.position = Vector3(17.6,0.36,-17.86)
		witness.rotation.y = PI-0.38
		witness.get_node("Cast/Lids").hide()
		witness.get_node("Cast/Speech").hide()
		var cast := witness.get_node("Cast")
		for part in cast.get_children():
			preload("res://scripts/visuals/night.gd").dress_mesh(part,part.name==&"Head")
		for side in ["Left","Right"]:
			cast.get_node(side+"Forearm").reparent(cast.get_node(side+"Arm"),true)
		var fill := OmniLight3D.new()
		fill.position = Vector3(16.25,2.85,-16.42)
		fill.light_color = Color("ffe2cf")
		fill.omni_range = 4.0
		fill.light_energy = 1.55
		set_root.add_child(fill)

	var sea := MeshInstance3D.new()
	sea.mesh = PlaneMesh.new()
	sea.mesh.size = Vector2(140,112)
	var surface := ShaderMaterial.new()
	surface.shader = preload("res://scenes/street/flood_water.gdshader")
	surface.set_shader_parameter("ripple",preload("res://assets/textures/aggregate.png"))
	ocean = surface
	sea.material_override = surface
	set_root.add_child(sea)
	hull(set_root,Vector3(0,-0.6,0),Vector3(140,1,112),"072240")
	set_root.add_child(ferry)
	set_root.visible = true
	hull(ferry,Vector3.ZERO,Vector3(16,2.2,5),"192635")
	hull(ferry,Vector3(0,1.2,0),Vector3(16.6,0.42,5.5),"152438")
	hull(ferry,Vector3(0,2.25,0),Vector3(12,2,4.6),"638494")
	hull(ferry,Vector3(0,3.4,0),Vector3(13,0.32,5.1),"223446")
	hull(ferry,Vector3(3,4.2,0),Vector3(4,1.6,3.6),"3b4043")
	hull(ferry,Vector3(3,5.05,0),Vector3(4.6,0.2,4),"1b3141")
	funnel(4.7,0.8,3.0,"723b2b")
	funnel(6.25,0.87,0.35,"151a20")
	port.vessel(ferry)
	var lamp := OmniLight3D.new()
	ferry.add_child(lamp)
	lamp.position = Vector3(0,5,6)
	lamp.light_color = Color("8edfff")
	lamp.light_energy = 0.65
	lamp.omni_range = 17
	# A raised bow, pilot house, wire stays and guard rails give the ferry its silhouette.
	for j in 10:
		var w := 5.0-j*0.47
		hull(ferry,Vector3(8.1+j*0.27,0.35+j*0.05,0),Vector3(0.3,1.85-j*0.07,w),"223342")
		hull(ferry,Vector3(8.1+j*0.27,1.37+j*0.02,0),Vector3(0.31,0.23,w+0.24),"1a3548")
	for y in [1.7,2.06]:
		hull(ferry,Vector3(0,y,2.68),Vector3(16,0.048,0.05),"96aeb2")
	for x in range(-8,9):
		hull(ferry,Vector3(x,1.74,2.68),Vector3(0.05,0.72,0.05),"98aabb")
	for x in [-5,0,5]:
		var ring := MeshInstance3D.new()
		ring.mesh = TorusMesh.new()
		ring.mesh.outer_radius = 0.45
		ring.mesh.inner_radius = 0.24
		ring.rotation.x = PI/2
		ring.position = Vector3(x,1.6,2.77)
		var rubber := StandardMaterial3D.new()
		rubber.albedo_color = Color("eb532d")
		ring.material_override = rubber
		ferry.add_child(ring)
	for j in 5:
		hull(ferry,Vector3(1+j,4.3,1.83),Vector3(0.15,1.7,0.16),"19283c")
	hull(ferry,Vector3(3,3.69,1.83),Vector3(4.3,0.27,0.16),"26313b")
	hull(ferry,Vector3(-0.6,5.87,0),Vector3(0.11,5,0.12),"56718b")
	hull(ferry,Vector3(-0.6,8.37,0),Vector3(0.19,0.25,0.19),"ff3424",true)
	hull(ferry,Vector3(-0.6,7.36,0),Vector3(2.45,0.1,0.15),"182032")
	for s in [-1,1]:
		hull(ferry,Vector3(-0.6+s*3.1,5.8,0),Vector3(7.7,0.043,0.05),"16202d")
		ferry.get_child(-1).rotation.z = -s*0.62
	for j in 3:
		funnel(4.5+j*0.45,0.822,0.07,"191e22")
	# Three short pneumatic blasts from the same horn.
	var audio := AudioStreamPlayer.new()
	add_child(audio)
	var signal_wave := AudioStreamWAV.new()
	signal_wave.format = AudioStreamWAV.FORMAT_16_BITS
	signal_wave.mix_rate = 16000
	var samples := PackedByteArray()
	samples.resize(32000)
	for j in 16000:
		var t := j/16000.0
		var phase := TAU*(119.0*t + 0.19*exp(-20*t))
		var env := smoothstep(0,0.08,t)*exp(-7*maxf(0,t-0.36))*(1-smoothstep(0.92,1,t))
		var blast := sin(phase)+0.37*sin(phase*2.025)+0.23*sin(phase*3.01)
		samples.encode_s16(j*2,int(9200*env*blast))
	signal_wave.data = samples
	audio.stream = signal_wave
	audio.volume_db = -19
	var cue := create_tween()
	cue.tween_interval(0.65)
	for delay in [0.88,1.23,1.0]:
		cue.tween_callback(audio.play)
		cue.tween_interval(delay)


func port_details() -> void:
	hull(set_root,Vector3(0,0.03,-19),Vector3(118,0.65,3),"212a32")
	for j in range(-55,56,5):
		hull(set_root,Vector3(j,0.68,-17.5),Vector3(0.29,1.62,0.29),"202830")
		hull(set_root,Vector3(j,1.52,-17.5),Vector3(0.28,0.17,0.28),"ffc16b",true)
	for i in [-32,30]:
		var x: float = i
		for s in [-1,1]:
			hull(set_root,Vector3(x+1.3*s,6,-19),Vector3(0.54,10,0.63),"1b242c")
			set_root.get_child(-1).rotation.z = 0.21*s
		hull(set_root,Vector3(x,11.1,-19),Vector3(5,1.4,2),"4e3e35")
		hull(set_root,Vector3(x,13.1,-19),Vector3(0.27,5,0.35),"283239")
		hull(set_root,Vector3(x,15.66,-19),Vector3(0.29,0.24,0.28),"ff5031",true)
		hull(set_root,Vector3(x+3.5,14,-19),Vector3(14,0.55,0.65),"283239")
		set_root.get_child(-1).rotation.z = 0.47
		hull(set_root,Vector3(x+9.6,11.6,-19),Vector3(0.06,10.8,0.06),"121921")
		hull(set_root,Vector3(x+9.6,6.1,-19),Vector3(0.32,0.64,0.28),"c87b35")
		hull(set_root,Vector3(x+4.7,16.3,-19),Vector3(9.7,0.065,0.08),"17242b")
		set_root.get_child(-1).rotation.z = 0.16

func funnel(y: float,radius: float,height: float,paint: String) -> void:
	var stack := MeshInstance3D.new()
	stack.mesh = CylinderMesh.new()
	stack.mesh.top_radius = radius
	stack.mesh.bottom_radius = radius
	stack.mesh.height = height
	stack.position = Vector3(-3,y,0)
	stack.material_override = preload("res://scripts/visuals/night.gd").finish(Color(paint))
	ferry.add_child(stack)
