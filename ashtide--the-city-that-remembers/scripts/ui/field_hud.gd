extends Control

const GOLD := Color("ffd393")
const WHITE := Color("f3f3ec")
const TEAL := Color("a6e4e5")
const INK := Color("061015db")
const DURATION := 4.0
var campaign
var player: PlayerController
var wave := MeshInstance3D.new()
var shader := ShaderMaterial.new()
var elapsed := DURATION
var origin := Vector3.ZERO
var radius := 0.0
var ping := AudioStreamPlayer.new()
var bearing := 0.0
var distance := 0.0


func setup(owner_campaign) -> void:
	campaign = owner_campaign
	player = campaign.player
	set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	mouse_filter = MOUSE_FILTER_IGNORE
	var quad := QuadMesh.new()
	quad.size = Vector2(2,2)
	wave.mesh = quad
	wave.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	shader.shader = preload("res://scripts/visuals/echo.gdshader")
	shader.render_priority = -100
	wave.material_override = shader
	wave.hide()
	player.add_child(wave)
	add_child(ping)
	ping.stream = _sonar()
	ping.volume_db = -14
	campaign.world.journal_ui.get_node("HudHintPanel").hide()
	campaign.world.pause_menu.get_node("HudHintPanel").hide()


func _sonar() -> AudioStreamWAV:
	var audio := AudioStreamWAV.new()
	audio.format = AudioStreamWAV.FORMAT_16_BITS
	audio.mix_rate = 22050
	var bytes := PackedByteArray()
	bytes.resize(audio.mix_rate*3)
	for i in bytes.size()/2:
		var t := float(i)/audio.mix_rate
		var tone := sin(TAU*(490*t-12*exp(-9*t))) + 0.31*sin(TAU*988*t)
		tone *= minf(1,t*85)*exp(-4.7*t)
		if t > 0.27:
			tone += 0.19*sin(TAU*490*t)*sin((t-0.27)*21)*exp(-4*(t-0.27))
		bytes.encode_s16(i*2,roundi(tone*21000))
	audio.data = bytes
	return audio


func _unhandled_input(event: InputEvent) -> void:
	if not visible or player.interaction_locked or elapsed < DURATION:
		return
	if event is InputEventKey and event.pressed and not event.echo and event.physical_keycode == KEY_Q:
		origin = player.global_position + Vector3.UP
		shader.set_shader_parameter("source",origin)
		elapsed = 0
		ping.play()
		get_viewport().set_input_as_handled()


func _process(delta: float) -> void:
	if not visible or not is_visible_in_tree() or player.interaction_locked:
		elapsed = DURATION
		wave.hide()
		return
	var diff: Vector3 = campaign.target - player.global_position
	diff.y = 0
	distance = diff.length()
	var local := diff.rotated(Vector3.UP,-player.camera_pivot.rotation.y)
	bearing = atan2(local.x,-local.z)
	elapsed = minf(DURATION,elapsed+delta)
	var camera := get_viewport().get_camera_3d()
	wave.visible = elapsed < 2.4 and camera != null
	if wave.visible:
		wave.global_position = camera.global_position - camera.global_basis.z
		radius = elapsed*(10.0+elapsed*27.0)
		shader.set_shader_parameter("radius",radius)
		shader.set_shader_parameter("strength",smoothstep(0,0.24,elapsed)*(1.0-smoothstep(1.42,2.4,elapsed)))
	queue_redraw()


func text(at: Vector2, words: String, px: int, color: Color, centered := false) -> void:
	var font := ThemeDB.fallback_font
	if centered:
		at.x -= font.get_string_size(words,HORIZONTAL_ALIGNMENT_LEFT,-1,px).x/2
	draw_string_outline(font,at.round(),words,HORIZONTAL_ALIGNMENT_LEFT,-1,px,4,Color("030a0ec9"))
	draw_string(font,at.round(),words,HORIZONTAL_ALIGNMENT_LEFT,-1,px,color)


func diamond(at: Vector2, r: float, color: Color) -> void:
	var corners := PackedVector2Array([at+Vector2.UP*r,at+Vector2.RIGHT*r,at+Vector2.DOWN*r,at+Vector2.LEFT*r,at+Vector2.UP*r])
	draw_colored_polygon(corners.slice(0,4),INK)
	draw_polyline(corners,color,1.5,true)
	draw_circle(at,2,color)


func _draw() -> void:
	if not player or player.interaction_locked:
		return
	var mid := size.x/2
	var lower := size.y-32
	var font := ThemeDB.fallback_font
	var task: String = campaign.task
	var px := 17 if font.get_string_size(task,HORIZONTAL_ALIGNMENT_LEFT,-1,17).x < mid-203 else 14
	var width := minf(mid-164,font.get_string_size(task,HORIZONTAL_ALIGNMENT_LEFT,-1,px).x+48)
	for i in 48:
		draw_rect(Rect2(0,i*2,size.x,2),Color(0.01,.035,.055,.69*pow(1.-i/48.,1.6)))
		draw_rect(Rect2(0,size.y-i*2-2,size.x,2),Color(0.01,.035,.055,.78*pow(1.-i/48.,1.6)))
	draw_line(Vector2(31,26),Vector2(31,64),GOLD,2)
	text(Vector2(45,37),campaign.destination_name.to_upper()+"     /     M   MAP",12,GOLD)
	if width >= mid-164:
		draw_multiline_string_outline(font,Vector2(45,60),task,HORIZONTAL_ALIGNMENT_LEFT,mid-210,px,2,4,INK)
		draw_multiline_string(font,Vector2(45,60),task,HORIZONTAL_ALIGNMENT_LEFT,mid-210,px,2,WHITE)
	else:
		text(Vector2(45,62),task,px,WHITE)
	# Bearings are measured relative to the camera, including in first person.
	var heading := -player.camera_pivot.rotation.y
	for k in 72:
		var x := wrapf(k*TAU/72-heading,-PI,PI)*141
		if absf(x)>150:
			continue
		var tint := Color(WHITE,1.0-smoothstep(94,152,absf(x)))
		if k%9 == 0:
			text(Vector2(mid+x,31),["N","NE","E","SE","S","SW","W","NW"][k/9],12,tint,true)
		draw_line(Vector2(mid+x,36),Vector2(mid+x,42 if k%3==0 else 39),tint,1)
	var marker := Vector2(mid+clampf(bearing*141,-149,149),50)
	diamond(marker,6,GOLD)
	text(marker+Vector2(0,22),str(roundi(distance))+" m",13,GOLD,true)
	if absf(bearing)>1.08:
		text(marker+Vector2(14*signf(bearing),5),"›" if bearing>0 else "‹",21,GOLD,true)
	var active := elapsed < DURATION
	text(Vector2(33,lower),"Q    "+("SCANNING" if active else "ECHO SCAN"),13,TEAL if active else GOLD)
	text(Vector2(165,lower),"J    JOURNAL      /      P    PAUSE",13,WHITE)
	var count := GameState.unlocked_memories.size() if campaign.district<0 else GameState.solved.size()
	var total := 5 if campaign.district<0 else 3
	var caption := "MEMORIES" if total == 5 else "SIGNALS"
	if campaign.district >= 4:
		caption = "WEST LINE"
		total = 4
		count = campaign.west_count()
	text(Vector2(size.x-158,36),caption,12,GOLD)
	text(Vector2(size.x-69,36),"%d / %d" % [count,total],13,WHITE)
	for i in total:
		var span := 126.0/total
		draw_rect(Rect2(size.x-158+i*span,46,span-4,3),GOLD if i<count else Color("b7d5db72"))
	if active:
		draw_rect(Rect2(33,lower+7,108*(1-elapsed/DURATION),2),TEAL)
		_pin()


func _pin() -> void:
	var camera := get_viewport().get_camera_3d()
	if camera == null or distance < 1.1:
		return
	var point: Vector3 = campaign.target + Vector3.UP*0.78
	var p := camera.unproject_position(point)
	if camera.is_position_behind(point) or absf(bearing) > 1.55:
		p = Vector2(0 if bearing<0 else size.x,size.y/2)
	p = p.clamp(Vector2(52,136),size-Vector2(52,147))
	var center := size/2
	var dir := center.direction_to(p)
	var alpha := smoothstep(0,.25,elapsed)*(1.-smoothstep(3.45,4.,elapsed))
	draw_set_transform(p)
	draw_arc(Vector2.ZERO,23+sin(elapsed*4)*2,0,TAU,48,Color(TEAL,alpha*.7),1.5,true)
	diamond(Vector2.ZERO,12,Color(GOLD,alpha))
	if p.x <= 52 or p.x >= size.x-52:
		draw_colored_polygon(PackedVector2Array([dir*39,dir*28+dir.orthogonal()*6,dir*28-dir.orthogonal()*6]),GOLD)
	text(Vector2(0,46),"%d m" % roundi(distance),15,Color(WHITE,alpha),true)
	draw_set_transform(Vector2.ZERO)
