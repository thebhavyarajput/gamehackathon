extends Node3D

const Story = preload("res://scripts/story/last_ferry.gd")
const STEEL := Color("253649")
const CONCRETE := Color("526071")
const NIGHT := Color("101b2c")
const AMBER := Color("ffb756")
var area_id: int
var tint: Color
var spots: Array[Interactable] = []
var batches: Dictionary = {}
var train: Node3D
var walls := StaticBody3D.new()


func build(id: int, visit: Callable) -> void:
	area_id = id
	tint = Color(Story.COLORS[id])
	add_child(walls)
	# The raised decks share a closed perimeter, with the tram at the south end.
	box(0,-0.5,0,48,1,76,STEEL,true)
	for s in [-1,1]:
		box(24*s,1,0,1,3,76,NIGHT,true)
		box(0,1,38*s,48,3,1,NIGHT,true)
		box(23.8*s,2.53,0,0.4,0.07,76,tint,false,true)
	for z in range(-32,35,4):
		box(0,0.016,z,0.12,0.025,2,tint,false,true)
	for s in [-1,1]:
		box(s*4,2.7,34,0.45,5.4,1,CONCRETE,true)
	box(0,5.3,34,9,0.6,1,NIGHT)
	sign_text("NIGHT TRAM",Vector3(0,4.25,34),tint,0.009)
	if id == 3:
		tower()
	else:
		match id:
			0: quay()
			1: station()
			2: orchard()
		var data: Dictionary = Story.CASES[id]
		var coords := [Vector3(-15,0,17),Vector3(15,0,1),Vector3(-12,0,-17),Vector3(0,0,-32),Vector3(20,0,-23)]
		for i in 5:
			var title: String = data.sites[i][0] if i < 3 else (data.console if i == 3 else data.secret[0])
			terminal(coords[i], title, i, visit)
	if id == 3:
		terminal(Vector3(0,12,-24),"Broadcast",6,visit)
	terminal(Vector3(0,0,34),"Night tram",5,visit)
	atmosphere()
	preload("res://scripts/visuals/district_details.gd").new().install(self)
	bake()


func terminal(p: Vector3, title: String, code: int, visit: Callable) -> void:
	var color := AMBER if code == 4 else tint
	var area := Interactable.new()
	add_child(area)
	area.position = p + Vector3.UP*1.25
	area.prompt_text = title
	area.set_meta("code",code)
	var shape := CollisionShape3D.new()
	shape.shape = SphereShape3D.new()
	shape.shape.radius = 0.7
	area.add_child(shape)
	area.interacted.connect(func(_player): visit.call(code))
	spots.append(area)
	box(p.x,p.y+0.5,p.z,0.8,1,0.72,NIGHT,true)
	box(p.x,p.y+1,p.z,0.85,0.09,0.75,color,false,true)
	var gem := MeshInstance3D.new()
	var ring := TorusMesh.new()
	ring.inner_radius = .37
	ring.outer_radius = .48
	ring.rings = 12
	ring.ring_segments = 12
	gem.mesh = ring
	gem.scale = Vector3.ONE * 0.38
	gem.rotation_degrees = Vector3(90,0,0)
	gem.position.y = 0.28
	gem.material_override = material(color,true)
	area.add_child(gem)
	gem.rotation.y = PI/6.0
	var badge := sign_text(title, p+Vector3.UP*2.35,color,0.006)
	badge.visibility_range_end = 10 if code == 4 else 32
	area.set_meta("badge",badge)
	area.set_meta("gem",gem)


func mark(code: int) -> void:
	for spot in spots:
		if spot.get_meta("code") == code:
			var label: Label3D = spot.get_meta("badge")
			label.text = "[+]  " + spot.prompt_text
			spot.get_meta("gem").scale = Vector3.ONE*0.17


func quay() -> void:
	# Flooded slips flank the timber causeway.
	for x in [-10,10]:
		for z in [5,-12]:
			box(x,0.15,z,9,0.3,10,CONCRETE,true)
			box(x,0.34,z,8.9,0.08,9.9,Color("217589"))
			for j in 12:
				box(x+sin(j*7.0)*2.7,0.395,z-4+j*0.7,1.5,0.02,0.06,tint,false,true)
			for s in [-1,1]:
				box(x+s*4,0.85,z,0.18,1.6,10,STEEL,true)
	for k in 34:
		box(0,0.021,-33+k*2,3.6,0.035,1.93,Color("463836"))
	for x in [-19,19]:
		for z in [21,9,-11,-31]:
			box(x,3,z,0.45,6,0.45,CONCRETE,true)
			box(x,6.27,z,.31,.58,.31,AMBER,false,true)
			box(x,6.6,z,.76,.08,.76,NIGHT)
	box(-16,1.9,13,9,3.8,2,Color("1f6875"),true)
	box(-16,2.1,14.05,7,1.4,0.1,AMBER,false,true)
	box(-16,4,14,11,0.35,5,STEEL)
	for x in [-5,5]:
		box(x,6,-29,0.7,12,0.7,CONCRETE,true)
		box(x,12,-29,1,0.5,1,AMBER,false,true)
	box(0,10,-29,11,0.6,1,STEEL)
	sign_text("FERRY   /   04 17",Vector3(0,8,-29),tint,0.013)
	for k in 63:
		box(-10+k%21,2.9+floori(k/21.0)*0.65,-36,0.23,0.28,0.23,AMBER,false,true)


func station() -> void:
	for x in [-8,8]:
		for s in [-1,1]:
			box(x+s*1.2,0.06,0,0.16,0.12,74,CONCRETE)
		for z in range(-36,37,2):
			box(x,0.02,z,3.6,0.04,0.38,NIGHT)
	for z in range(-28,29,10):
		for s in [-1,1]:
			box(18*s,5,z,0.8,10,0.8,Color("74392f"),true)
			box(17.5*s,5,z,0.18,8,0.18,AMBER,false,true)
		box(0,9.6,z,38,0.8,1,STEEL)
		box(0,9.1,z,18,0.08,0.25,AMBER,false,true)
	train = Node3D.new()
	add_child(train)
	train.position = Vector3(8,0,-14)
	for k in 3:
		var z := k*8.0
		car_part(Vector3(0,2,z),Vector3(4,3.8,7.8),Color("a04729"),false)
		car_part(Vector3(0,3.96,z),Vector3(4.2,0.3,7.8),NIGHT,false)
		for s in [-1,1]:
			for j in 3:
				car_part(Vector3(s*2.03,2.5,z-2.5+j*2.5),Vector3(0.08,1.3,2),AMBER,true)
		car_part(Vector3(0,2.5,z+3.92),Vector3(3,1.35,0.08),AMBER,true)
	var body := StaticBody3D.new()
	train.add_child(body)
	solid(body,Vector3(0,2,8),Vector3(4,4,24))
	sign_text("EAST   /   04 16",Vector3(0,7,-26),AMBER,0.016)


func car_part(p: Vector3, size: Vector3, color: Color, lit: bool) -> void:
	var m := MeshInstance3D.new()
	m.mesh = BoxMesh.new()
	m.position = p
	m.scale = size
	m.material_override = material(color,lit)
	m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	train.add_child(m)


func orchard() -> void:
	for x in [-17,-7,7,17]:
		for z in [-27,-10,8,24]:
			tree_at(x,z,1)
	tree_at(0,-25,2.3)
	for z in range(-34,35,8):
		for s in [-1,1]:
			box(s*21,6,z,0.24,12,0.34,CONCRETE,true)
			box(s*11,14,z,23,0.35,0.4,CONCRETE,false,false,s*-0.2)
			box(s*11,13.7,z,22,0.08,0.12,tint,false,true,s*-0.2)
	for x in [-12,12]:
		box(x,0.9,0,2.4,1.8,11,CONCRETE,true)
		box(x,1.8,0,2.5,0.1,11,tint,false,true)
	sign_text("WARD   09",Vector3(0,7,-20),tint,0.014)


func tree_at(x: float,z: float,h: float) -> void:
	solid(walls,Vector3(x,1.9*h,z),Vector3(h,3.8*h,h))
	for j in 6:
		var a := j*TAU/6
		var px := x+cos(a)*1.62*h
		var pz := z+sin(a)*1.62*h
		var level := (2.9+.48*sin(j*1.4+x))*h
		box(px,(5.3*h+level)*.5,pz,.018,5.3*h-level,.018,NIGHT)
		box(px,level,pz,.19,.065,.19,NIGHT)
		box(px,level-.14,pz,.114,.24,.114,AMBER,false,true)
		box(px,level-.27,pz,.15,.036,.15,NIGHT)


func tower() -> void:
	# Three four-metre rises. Pitch follows the direction of travel.
	for i in 3:
		var x := -12+i*12
		var s := 1 if i%2 == 0 else -1
		var y := i*4
		var ramp := Vector3(5,0.3,sqrt(40*40+16))
		var center := Vector3(x,y+1.85,0)
		var angle := s*atan(0.1)
		var tr := Transform3D(Basis(Vector3.RIGHT,angle),center)
		var deck := MeshInstance3D.new()
		deck.mesh = BoxMesh.new()
		deck.mesh.size = ramp
		deck.material_override = material(CONCRETE,false)
		add_child(deck)
		deck.transform = tr
		solid(walls,center,ramp,angle)
		for edge in [-2.48,2.48]:
			solid(walls,center+Vector3(edge,0.65,0),Vector3(0.15,1.2,ramp.z),angle)
			for k in 20:
				box(x+edge,y+1.2+k*0.2,19*s-k*2*s,0.14,0.12,1.95,AMBER,false,true)
		box(x-6 if i==2 else x+6,y+3.8,-24*s,17,0.4,8,CONCRETE,true)
		for k in [-19,19]:
			box(k,9,-16+i*16,1.5,18,1.5,NIGHT,true)
			box(k,18,-16+i*16,2,0.7,2,AMBER,false,true)
		sign_text(["01   /   ASCEND","02   /   RETURN","03   /   SIGNAL"][i],Vector3(x,y+2,20*s),AMBER,0.007)
	box(0,16,-32,2,32,2,NIGHT,true)
	for i in 6:
		box(0,18+i*2,-32,12-i*1.7,0.22,0.45,AMBER,false,true)


func sign_text(text: String,p: Vector3,c: Color,pixel: float) -> Label3D:
	var label := Label3D.new()
	label.text = text
	label.position = p
	label.font_size = 42
	label.pixel_size = pixel
	label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	label.modulate = c
	label.outline_size = 9
	add_child(label)
	return label


func solid(parent: StaticBody3D,p: Vector3,size: Vector3,pitch := 0.0) -> void:
	var shape := CollisionShape3D.new()
	shape.shape = BoxShape3D.new()
	shape.shape.size = size
	shape.position = p
	shape.rotation.x = pitch
	parent.add_child(shape)


func box(x: float,y: float,z: float,w: float,h: float,d: float,c: Color,collide := false,lit := false,roll := 0.0) -> void:
	var p := Vector3(x,y,z)
	var size := Vector3(w,h,d)
	var key := Vector2i(c.to_rgba32(),int(lit))
	if not batches.has(key):
		batches[key] = []
	batches[key].append(Transform3D(Basis(Vector3.BACK,roll).scaled_local(size),p))
	if collide:
		solid(walls,p,size)


func material(c: Color,lit: bool) -> StandardMaterial3D:
	var mat := StandardMaterial3D.new()
	mat.albedo_color = c
	if lit:
		mat.emission_enabled = true
		mat.emission = c
		mat.emission_energy_multiplier = 0.54
	return mat


func bake() -> void:
	for key in batches:
		var shapes: Array = batches[key]
		var batch := MultiMeshInstance3D.new()
		var mesh := MultiMesh.new()
		mesh.transform_format = MultiMesh.TRANSFORM_3D
		mesh.mesh = BoxMesh.new()
		mesh.instance_count = shapes.size()
		for i in shapes.size():
			mesh.set_instance_transform(i,shapes[i])
		batch.multimesh = mesh
		var color := Color.hex(key.x & 0xffffffff)
		if key.y==1:
			batch.material_override = material(color,true)
		else:
			var kind := 2 if color.is_equal_approx(NIGHT) else (1 if color.is_equal_approx(STEEL) else 0)
			if color.is_equal_approx(Color("463836")):
				kind = 3
			batch.material_override = preload("res://scripts/visuals/night.gd").finish(color,kind)
		batch.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON if key.y == 0 else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(batch)
	batches.clear()


func atmosphere() -> void:
	var floor_mesh := MeshInstance3D.new()
	var plane := PlaneMesh.new()
	plane.size = Vector2(48,76)
	floor_mesh.mesh = plane
	floor_mesh.position.y = 0.009
	floor_mesh.material_override = preload("res://scripts/visuals/night.gd").finish(Color("66717b"),1)
	add_child(floor_mesh)
	for s in [-1,1]:
		for z in [-22,0,22]:
			var lamp := OmniLight3D.new()
			lamp.position = Vector3(s*8,3,z)
			lamp.light_color = tint if s>0 else [Color("ff9567"),Color("6aaaff"),Color("bd8cff"),Color("669dff")][area_id]
			lamp.light_energy = 4.3
			lamp.omni_range = 16
			add_child(lamp)
			if area_id != 3:
				box(6*s,1.6,z,0.17,3.2,0.17,NIGHT)
				box(6*s,3.38,z,0.17,0.50,0.17,lamp.light_color,false,true)
				box(6*s,3.69,z,.48,.09,.48,NIGHT)
				box(6*s,.54,z,.33,1.08,.33,CONCRETE)
		for k in 14:
			var z := k*5-33
			box(23*s,3.2,z,1,6.4,0.6,CONCRETE)
			box(23*s,6.5,z,0.75,0.1,4.8,tint,false,true)
		for k in range(-32,33,4):
			box(3.5*s,0.04,k,0.065,0.034,1.25,tint,false,true)
			box(3.84*s,0.04,k,0.08,0.06,3.2,CONCRETE)
	if area_id==0:
		# Reuse the city's animated water in the four berths.
		for x in [-10,10]:
			for z in [-12,5]:
				var water := MeshInstance3D.new()
				water.mesh = plane
				water.scale = Vector3(0.184,1,0.129)
				water.position = Vector3(x,0.41,z)
				var surface := ShaderMaterial.new()
				surface.shader = preload("res://scenes/street/flood_water.gdshader")
				surface.set_shader_parameter("ripple",preload("res://assets/textures/aggregate.png"))
				water.material_override = surface
				add_child(water)
				for end in [-1,1]:
					box(x,0.62,z+end*4.95,9,1.24,0.16,STEEL,true)
					box(x,1.26,z+end*4.95,9,0.1,0.19,tint,false,true)
		for s in [-1,1]:
			for z in [23,24,26]:
				box(s*12,0.68,z,1.9,1.36,0.95,Color("79563a"),true)
				box(s*12,0.76,z,2,0.12,1,AMBER,false,true)
	if area_id==1:
		for k in range(-28,30,8):
			for x in [-13,13]:
				box(x,0.51,k,1,1,4,Color("7b4c31"),true)
				box(x,1.32,k,0.16,0.66,4,STEEL)
			for s in [-1,1]:
				box(5*s,0.04,k,0.13,0.04,7.9,AMBER,false,true)
	if area_id==2:
		for x in [-17,-7,7,17]:
			for z in [-27,-10,8,24]:
				box(x,0.28,z,3.7,0.56,3.7,Color("303858"),true)
				box(x,0.59,z,3.54,0.08,3.54,Color("549368"))
				for j in 8:
					var a := j*TAU/8
					box(x+cos(a)*1.35,1,z+sin(a)*1.35,0.1,0.75,0.1,tint,false,true)
	if area_id==3:
		for x in [-12,0,12]:
			for z in range(-16,20,6):
				var h := (2.0-z*0.1 if x==-12 else (6.0+z*0.1 if x==0 else 10.0-z*0.1))
				box(x,h*0.47,z,3,h*0.93,0.65,STEEL,true)
				box(x,h*0.42,z,3.1,0.14,0.7,tint,false,true)
		for k in range(30):
			var a := TAU*k/30
			box(7*cos(a),18+7*sin(a),-32,0.28,0.28,0.3,tint,false,true)
