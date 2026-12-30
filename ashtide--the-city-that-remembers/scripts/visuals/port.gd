extends RefCounted

const WALL = preload("res://assets/textures/tenement.png")
const SHIP = preload("res://assets/textures/ferry.png")
const SKY = preload("res://assets/textures/harbour.png")


static func panel(parent: Node3D,pos: Vector3,dims: Vector2,angle: float,tex: Texture2D,crop: Vector4,power: float) -> void:
	var plate := MeshInstance3D.new()
	plate.mesh = QuadMesh.new()
	plate.mesh.size = dims
	plate.position = pos
	plate.rotation.y = angle
	var skin := ShaderMaterial.new()
	skin.shader = preload("res://scripts/visuals/cladding.gdshader")
	skin.set_shader_parameter("panel",tex)
	skin.set_shader_parameter("region",crop)
	skin.set_shader_parameter("warmth",power)
	plate.material_override = skin
	plate.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(plate)


static func horizon(parent: Node3D,distance: float,angle: float) -> void:
	var plate := MeshInstance3D.new()
	plate.mesh = QuadMesh.new()
	plate.mesh.size = Vector2(distance*2.03,distance*3.0)
	plate.position = Vector3(0,distance*0.252,-distance).rotated(Vector3.UP,angle)
	plate.rotation.y = angle
	var sky := ShaderMaterial.new()
	sky.shader = preload("res://scripts/visuals/skyline.gdshader")
	sky.set_shader_parameter("skyline",SKY)
	plate.material_override = sky
	plate.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(plate)


static func vessel(ferry: Node3D) -> void:
	for s in [-1,1]:
		var a: float = 0.0 if s==1 else PI
		panel(ferry,Vector3(0,2.31,2.31*s),Vector2(12.04,1.92),a,SHIP,Vector4(0,0,1,0.55),0.9)
		panel(ferry,Vector3(0,0.49,2.51*s),Vector2(16.02,1.65),a,SHIP,Vector4(0,0.55,1,0.45),0.2)
		panel(ferry,Vector3(3,4.25,1.814*s),Vector2(4.02,1.5),a,SHIP,Vector4(0.33,0,0.34,0.52),1.05)
		panel(ferry,Vector3(6.02*s,2.32,0),Vector2(4.62,1.9),s*PI/2,SHIP,Vector4(0,0,0.34,0.55),1.0)
		panel(ferry,Vector3(3+2.02*s,4.25,0),Vector2(3.62,1.5),s*PI/2,SHIP,Vector4(0.33,0,0.34,0.52),0.8)


static func street(parent: Node3D) -> void:
	for s in [-1,1]:
		for end in [-1,1]:
			var h: float = (8 if end<0 else 10) if s<0 else (9 if end<0 else 7)
			var a: float = -s*PI/2
			var flip := Vector4(0,0,1,1) if end==1 else Vector4(1,0,-1,1)
			panel(parent,Vector3(3.977*s,h/2,end*10),Vector2(16,h),a,WALL,flip,0.86 if s<0 else 0.52)
			panel(parent,Vector3(6*s,h/2,end*1.982),Vector2(4,h),0,WALL,Vector4(0.31,0,0.25,1),0.42)
		panel(parent,Vector3(0,2,19.47*s),Vector2(15.96,4),0,WALL,Vector4(0,0.59,1,0.41),0.36)
		horizon(parent,55,0 if s<0 else PI)


const KIT = preload("res://assets/textures/evidence.png")


static func kit_material(x: float,y: float) -> ShaderMaterial:
	var skin := ShaderMaterial.new()
	skin.shader = preload("res://scripts/visuals/cladding.gdshader")
	skin.set_shader_parameter("panel",KIT)
	skin.set_shader_parameter("region",Vector4(x+0.004,y+0.004,0.492,0.492))
	skin.set_shader_parameter("warmth",0.18)
	return skin


static func props(main) -> void:
	var crate := kit_material(0,0.5)
	var plank := kit_material(0.5,0.5)
	for node in [main.get_node("WetPhotoPedestal"),main.get_node("CentralPillar")]:
		node.material = crate
	for mesh in main.street.get_node("StreetDetails").get_children():
		if mesh is MeshInstance3D and mesh.mesh is BoxMesh:
			var dims: Vector3 = mesh.mesh.size
			if dims.x>0.45 and dims.y>0.34 and dims.y<0.65:
				mesh.material_override = crate
			elif dims.x>0.35 and dims.z>1 and dims.y<0.18:
				mesh.material_override = plank if dims.z<13 else kit_material(0,0.5)
	for dock in main.street.get_node("FloodStructures").get_children():
		if dock is CSGBox3D:
			dock.material = plank
	for room in ["EastLabAlcove","WestLabAlcove"]:
		for wall in main.street.get_node(room).get_children():
			if wall is CSGBox3D:
				if wall.name in [&"EastAlleyWall",&"WestPowerDoor"]:
					wall.material = crate
				elif wall.size.y>1.0:
					wall.material = plank
	var photo: MeshInstance3D = main.get_node("WetPhoto/VisualMesh")
	photo.mesh = QuadMesh.new()
	photo.mesh.size = Vector2(0.39,0.39)
	photo.material_override = kit_material(0,0)
	photo.position.y = 0.179
	photo.rotation_degrees = Vector3(-25,-12,-4)
	main.get_node("WetPhoto/GlowLight").position = Vector3(0,0.8,0.73)
	main.get_node("WetPhoto/GlowLight").light_energy = 0.19
	main.get_node("WetPhoto/GlowLight").light_color = Color("ffdfad")
	var tape: MeshInstance3D = main.get_node("VoiceRecorder/VisualMesh")
	tape.mesh = BoxMesh.new()
	tape.mesh.size = Vector3(0.32,0.32,0.11)
	tape.rotation_degrees = Vector3(-19,8,0)
	tape.position.y = 0.17
	tape.material_override = crate
	panel(tape,Vector3(0,0,0.056),Vector2(0.32,0.32),0,KIT,Vector4(0.504,0.004,0.492,0.492),0.2)


static func pier_fire(parent: Node3D) -> void:
	for j in range(5,31,3):
		panel(parent,Vector3(j,0.04,-17.49),Vector2(3,0.65),0,KIT,Vector4(0.505,0.5,0.49,0.21),0.2)
	var plume := MeshInstance3D.new()
	plume.mesh = QuadMesh.new()
	plume.mesh.size = Vector2(16,12)
	plume.position = Vector3(18,6.2,-20)
	var flame := ShaderMaterial.new()
	flame.shader = preload("res://scripts/visuals/fire.gdshader")
	flame.set_shader_parameter("noise_tex",preload("res://assets/textures/aggregate.png"))
	plume.material_override = flame
	plume.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(plume)
	var glow := OmniLight3D.new()
	glow.light_color = Color("ff822e")
	glow.position = Vector3(18,2,-19.4)
	glow.omni_range = 20
	glow.light_energy = 14
	parent.add_child(glow)
