extends "res://scripts/story/district.gd"

const West = preload("res://scripts/story/west_line.gd")
const SITES := [
	[[-36,36],[34,12],[-29,-27],[0,-53],[38,-42]],
	[[33,33],[-37,13],[28,-33],[0,-52],[-40,-43]],
	[[-39,30],[38,-11],[-32,-32],[0,-54],[41,37]],
	[[20,28],[-21,-3],[20,-32],[0,-54],[-20,-43]]
]
var footprints: Array[Rect2] = []
var gate: Node3D
var rotor: Node3D


func build(id: int, visit: Callable) -> void:
	area_id = id
	tint = Color(Story.COLORS[id])
	add_child(walls)
	var deck := id == 7
	var width := 54 if deck else 104
	var half := width * 0.5
	box(0,-0.6,0,width,1.2,128,STEEL,true)
	for s in [-1,1]:
		box(half*s,0.65,0,0.4,1.4,128,NIGHT,true)
		box(half*s,1.4,0,0.45,0.09,128,tint,false,true)
		box(0,0.65,64*s,width,1.4,0.4,NIGHT,true)
	var water := MeshInstance3D.new()
	water.mesh = PlaneMesh.new()
	water.mesh.size = Vector2(170,180)
	water.position.y = -1.6
	var ocean := ShaderMaterial.new()
	ocean.shader = preload("res://scenes/street/flood_water.gdshader")
	ocean.set_shader_parameter("ripple",preload("res://assets/textures/aggregate.png"))
	water.material_override = ocean
	add_child(water)
	for k in range(-62,64,4):
		for s in [-1,1]:
			box(s*3.9,0.04,k,0.12,0.06,3.65,tint,false,true)
			box(s*4.4,0.04,k,0.32,0.06,1.6,CONCRETE)
		box(0,0.013,k,width,0.02,0.08,NIGHT)
	for z in [-48,-22,0,24,48]:
		for s in [-1,1]:
			var light := OmniLight3D.new()
			add_child(light)
			light.position = Vector3(9*s,5,z)
			light.omni_range = 22
			light.light_energy = 4.3
			light.light_color = tint if s==1 else Color("7598ff")
			box(9*s,2.6,z,0.23,5.2,0.23,NIGHT,true)
			box(9*s,5.46,z,.26,.81,.26,light.light_color,false,true)
			box(9*s,5.91,z,.84,.09,.84,NIGHT)
			box(9*s,.71,z,.46,1.42,.46,CONCRETE)
	match id:
		4: homes()
		5: bazaar()
		6: pumps()
		7: ship()
	for s in [-1,1]:
		box(s*5,4,-48,0.55,8,0.55,NIGHT,true)
		box(s*5,2.4,60,0.5,4.8,0.5,NIGHT,true)
	box(0,8,-48,11,0.7,1,NIGHT)
	box(0,4.8,60,11,0.5,1,NIGHT)
	sign_text("WEST LINE",Vector3(0,3.8,60),tint,0.012)
	sign_text(Story.NAMES[id].to_upper(),Vector3(0,6.7,-48),tint,0.019)
	gate = Node3D.new()
	add_child(gate)
	gate.position = Vector3(0,0,-48)
	for k in 5:
		part(gate,Vector3(0,0.5+k*0.82,0),Vector3(9.5,0.14,0.26),tint)
	var body := StaticBody3D.new()
	gate.add_child(body)
	solid(body,Vector3(0,2,0),Vector3(9.5,4,0.28))
	# The signal barrier spans the deck, leaving a central door.
	for s in [-1,1]:
		box(s*(half+5)/2,1.1,-48,half-5,2.2,0.5,NIGHT,true)
		box(s*(half+5)/2,2.25,-48,half-5,0.1,0.5,tint,false,true)
	for i in 5:
		var xy: Array = SITES[id-4][i]
		terminal(Vector3(xy[0],0,xy[1]),West.FILES[id-4].places[i],i,visit)
	terminal(Vector3(0,0,60),"Night tram",5,visit)
	preload("res://scripts/visuals/district_details.gd").new().install(self)
	bake()


func unseal(immediate: bool) -> void:
	if immediate:
		gate.position.y = 5
	else:
		create_tween().tween_property(gate,"position:y",5.0,1.8).set_trans(Tween.TRANS_SINE)


func block(x: int,z: int,w: int,h: int,d: int,c: Color) -> void:
	footprints.append(Rect2(x-w*0.5,z-d*0.5,w,d))
	box(x,h*0.5,z,w,h,d,c,true)
	box(x,h,z,w+0.5,0.3,d+0.5,tint,false,true)


func homes() -> void:
	for s in [-1,1]:
		for z in [42,18,-7,-35]:
			for x in [19,46]:
				block(x*s,z,10,23,13,NIGHT)
				for floor_id in 6:
					var y := 2.8+floor_id*3.5
					box(x*s,y-1.1,z,12,0.28,15,STEEL)
					for face in [-1,1]:
						box(x*s+5.8*face,y-0.28,z,0.08,0.09,15,CONCRETE)
						box(x*s,y-0.28,z+7.4*face,12,0.09,0.08,CONCRETE)
		for z in [8,-22]:
			box(32*s,9,z,36,0.09,0.08,NIGHT)
			for j in 12:
				box((16+j*2.6)*s,8.1,z,1.4,1.9,0.09,Color("b55348") if j%2 else CONCRETE)
	for z in [-35,18]:
		box(0,12,z,30,1,3,STEEL)
		box(0,11.4,z,30,0.1,3,tint,false,true)


func bazaar() -> void:
	for x in [-43,-27,-13,13,27,43]:
		for z in [-23,-5,21,42]:
			block(x,z,7,1,5,Color("75414a"))
			for s in [-1,1]:
				box(x+3*s,2.2,z,0.18,4.4,0.18,NIGHT)
				box(x+s*2,4.5,z,4.3,0.28,7,Color("c85a59") if x%3 else Color("377e85"),false,false,-s*0.27)
			for j in 7:
				box(x+j-3,1.42,z,0.86,0.78,1.2,Color("725232"))
				box(x+j-3,1.83,z,0.89,0.06,1.2,CONCRETE)
				box(x+j-3,1.46,z+0.61,0.48,0.08,0.04,AMBER,false,true)
	for z in [-30,3,32]:
		box(0,8,z,102,0.08,0.1,NIGHT)
		for j in range(-48,50,4):
			box(j,7.3,z,0.65,1.25,0.65,Color("b95435") if j%3 else AMBER,false,true)
			for k in [-1,1]:
				box(j,7.3+k*0.61,z,0.72,0.13,0.72,NIGHT)
	for i in 5:
		box(0,11+i*0.8,-56,23-i*3,0.25,9,AMBER,false,true)


func pumps() -> void:
	for s in [-1,1]:
		for z in [-21,6,42]:
			block(s*23,z,14,5,12,Color("235468"))
			for j in 5:
				box(s*23,j+0.5,z,14.2,0.13,12.2,tint,false,true)
			for j in [-1,1]:
				box(23*s+j*4,10,z,2,20,2,CONCRETE)
				box(23*s+j*4,20,z,2.2,0.5,2.2,AMBER,false,true)
			box(0,13,z,48,1.3,1.3,STEEL)
			box(0,12.3,z,48,0.12,1.3,tint,false,true)
	rotor = Node3D.new()
	add_child(rotor)
	rotor.position = Vector3(0,17,-59)
	for i in 12:
		var a := i*PI/6
		part(rotor,Vector3(8*cos(a),8*sin(a),0),Vector3(11,0.65,1),tint).rotation.z = a
	for i in 64:
		var a := i*TAU/64
		box(13*cos(a),17+13*sin(a),-59,1.35,0.35,1,AMBER,false,true,a+PI/2)


func ship() -> void:
	for s in [-1,1]:
		for z in [-30,0,30]:
			block(s*12,z,7,6,19,Color("554754"))
			for j in range(-8,9,3):
				for side in [-1,1]:
					box(s*12+side*3.55,3.6,z+j,0.1,1.8,2,AMBER,false,true)
			box(0,7,z,34,0.4,3,CONCRETE)
			box(0,6.74,z,34,0.1,1,tint,false,true)
		for z in range(-60,61,5):
			box(s*26,1.6,z,0.22,3.2,0.22,AMBER,false,true)
		box(s*26,3.2,0,0.2,0.16,125,CONCRETE)
		box(s*17,18,-56,2,36,2,Color("a84737"),true)
		box(s*17,35,-56,2,1,2,AMBER,false,true)
	box(0,30,-56,36,2,2,Color("a84737"))
	box(0,10,-60,30,12,5,CONCRETE)
	for i in range(-13,14,3):
		box(i,12,-57.4,2.4,2,0.3,AMBER,false,true)


func part(parent: Node3D,p: Vector3,dims: Vector3,c: Color) -> MeshInstance3D:
	var m := MeshInstance3D.new()
	parent.add_child(m)
	m.mesh = BoxMesh.new()
	m.scale = dims
	m.position = p
	m.material_override = material(c,true)
	return m


func _process(delta: float) -> void:
	if rotor:
		rotor.rotation.z += delta*0.24
