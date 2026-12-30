extends Node3D

const NOISE = preload("res://assets/textures/aggregate.png")
const SURFACE = preload("res://scripts/visuals/surface.gdshader")
var rain := CPUParticles3D.new()
var splashes: Array[CPUParticles3D] = []
var contact: MeshInstance3D
var world
var groups := {}
var grade := CanvasLayer.new()


static func finish(c: Color, kind := 0) -> ShaderMaterial:
	var surface := ShaderMaterial.new()
	surface.shader = SURFACE
	surface.set_shader_parameter("grain",NOISE)
	surface.set_shader_parameter("asphalt",preload("res://assets/textures/quayside.png"))
	surface.set_shader_parameter("apartments",preload("res://assets/textures/tenement.png"))
	surface.set_shader_parameter("base",c)
	surface.set_shader_parameter("kind",kind)
	return surface


func install(main) -> void:
	world = main
	preload("res://scripts/visuals/marine.gd").build(main.boat,main.street.get_node("FloodStructures"))
	var street = main.street
	preload("res://scripts/visuals/port.gd").props(main)
	street.flood_water.material_override.set_shader_parameter("ripple",NOISE)
	street.get_node("StreetFloor").material = finish(Color("66717b"),1)
	for group in ["Walls","Buildings"]:
		for building in street.get_node(group).get_children():
			if building is CSGBox3D:
				building.material = finish(Color("687379"))
	for item in street.get_node("StreetDetails").get_children():
		if item is MeshInstance3D and item.mesh is BoxMesh:
			if item.mesh.size.y>15:
				item.material_override = finish(Color("263541"),2)
			elif item.material_override is StandardMaterial3D and item.material_override.emission_enabled:
				item.material_override.emission_energy_multiplier *= 0.46
	var env: Environment = street.world_environment.environment
	env.ambient_light_color = Color("648497")
	env.ambient_light_energy = 0.66
	env.background_color = Color("203744")
	env.fog_light_color = Color("233940")
	env.fog_density = 0.012
	street.directional_light.light_energy = 0.56
	street.directional_light.light_color = Color("afc8d3")
	street.directional_light.directional_shadow_max_distance = 55
	for lamp in street.get_node("NeonLights").get_children():
		lamp.light_color = Color("ffaf68") if lamp.position.x<0 else Color("77d6eb")
		lamp.light_energy = 1.52
	# Grade the scene before any in-game CanvasLayer draws text.
	add_child(grade)
	grade.layer = -2
	var frame := ColorRect.new()
	grade.add_child(frame)
	frame.mouse_filter = Control.MOUSE_FILTER_IGNORE
	frame.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var film := ShaderMaterial.new()
	film.shader = preload("res://scripts/visuals/grade.gdshader")
	frame.material = film
	preload("res://scripts/visuals/port.gd").street(street.get_node("StreetDetails"))
	dress(street.get_node("StreetDetails"))
	drizzle()
	for i in 2:
		var spray := CPUParticles3D.new()
		spray.emitting = false
		spray.one_shot = true
		spray.explosiveness = 1
		spray.amount = 11
		spray.lifetime = 0.28
		spray.direction = Vector3.UP
		spray.spread = 65
		spray.initial_velocity_min = 0.75
		spray.initial_velocity_max = 1.48
		spray.gravity = Vector3.DOWN * 10
		var drop := BoxMesh.new()
		drop.size = Vector3(0.009,0.025,0.009)
		var glint := StandardMaterial3D.new()
		glint.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		glint.albedo_color = Color("92bbc6")
		drop.material = glint
		spray.mesh = drop
		spray.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(spray)
		splashes.append(spray)
	main.player.footfall.connect(_splash)
	for person in [main.player,main.mira,main.kabir,main.dr_sen]:
		costume(person)
		var foot := MeshInstance3D.new()
		foot.mesh = PlaneMesh.new()
		foot.mesh.size = Vector2(1.28,0.95)
		foot.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		var shadow := ShaderMaterial.new()
		shadow.shader = preload("res://scripts/visuals/contact.gdshader")
		foot.material_override = shadow
		person.add_child(foot)
		foot.position.y = 0.025
		if person == main.player:
			contact = foot
	# A soft, character-only light keeps the coat readable against dark walls.
	var fill := OmniLight3D.new()
	main.player.camera_pivot.add_child(fill)
	fill.position = Vector3(1.32,1.16,1.45)
	fill.light_color = Color("b8e3fd")
	fill.light_energy = 1.18
	fill.omni_range = 4.4
	fill.light_cull_mask = 2
	for part in main.player.body_mesh.find_children("*","MeshInstance3D",true,false):
		part.layers = 2


func _splash(point: Vector3) -> void:
	if not rain.visible or absf(point.y) > 0.13:
		return
	var spray: CPUParticles3D = splashes.pop_front()
	splashes.append(spray)
	spray.global_position = point
	spray.restart()


func drizzle() -> void:
	add_child(rain)
	rain.amount = 620
	# Keep near-lens rain streaks out of dialogue close-ups.
	rain.layers = 1 << 7
	rain.lifetime = 1.05
	rain.preprocess = 1.0
	rain.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	rain.emission_box_extents = Vector3(10,1,10)
	rain.direction = Vector3(0.06,-1,0.015)
	rain.spread = 1.5
	rain.initial_velocity_min = 12
	rain.initial_velocity_max = 17
	rain.gravity = Vector3(0,-2,0)
	rain.local_coords = false
	rain.mesh = BoxMesh.new()
	rain.mesh.size = Vector3(0.008,0.24,0.008)
	rain.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var mat := StandardMaterial3D.new()
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.albedo_color = Color(0.72,0.87,0.94,0.26)
	rain.material_override = mat


func _process(_delta: float) -> void:
	contact.visible = not world.player.is_in_boat and world.player.is_on_floor()
	if contact.visible:
		var normal: Vector3 = world.player.get_floor_normal()
		var right := Vector3.FORWARD.cross(normal).normalized()
		contact.global_basis = Basis(right,normal,right.cross(normal))
	var camera := get_viewport().get_camera_3d()
	if camera:
		rain.global_position = camera.global_position + Vector3.UP*7-camera.global_basis.z*6
		rain.visible = world.campaign.district != -1 or world.street.current_state==0


func beam(p: Vector3,dims: Vector3,type: int,angle := 0.0) -> void:
	if not groups.has(type):
		groups[type] = []
	groups[type].append(Transform3D(Basis(Vector3.BACK,angle).scaled_local(dims),p))


func dress(parent: Node3D) -> void:
	for side in [-1,1]:
		for z in [-10,10]:
			# Cantilevered balconies and conduit outlines project beyond the window planes.
			for window in [-3.8,2.9]:
				for level in [3.45,6.1]:
					beam(Vector3(side*3.72,level,z+window),Vector3(0.58,0.095,3.25),0)
					for j in 11:
						beam(Vector3(side*3.46,level+0.39,z+window-1.5+j*0.3),Vector3(0.03,0.78,0.03),0)
					beam(Vector3(side*3.46,level+0.8,z+window),Vector3(0.06,0.06,3.23),0)
			for k in [-1,1]:
				var x: float = side*3.81
				var at: float = z+k*6.8
				beam(Vector3(x,3.65,at),Vector3(0.15,7.3,0.15),3)
				for j in 7:
					beam(Vector3(x,j+0.2,at),Vector3(0.2,0.08,0.2),0)
			for j in 30:
				beam(Vector3(side*3.57,2.8,z-5.8+j*0.4),Vector3(0.95,0.065,0.04),0)
			beam(Vector3(side*3.19,2.58,z),Vector3(0.055,0.06,11.9),2)
			for j in range(-5,6):
				beam(Vector3(side*3.21,0.021,z+j*1.3),Vector3(0.28,0.04,1.24),0)
				for k in 10:
					beam(Vector3(side*3.21,0.047,z+j*1.3-0.55+k*0.12),Vector3(0.3,0.016,0.034),3)
	# Sagging overhead lines.
	for z in [-13,-5,6,16]:
		for wire in 2:
			for j in 20:
				var x := j*0.4-3.8
				beam(Vector3(x,5.6+0.069*x*x+wire*0.31,z+wire*0.28),Vector3(0.46,0.028,0.028),0,atan(0.138*x))
	for id in groups:
		var batch := MultiMeshInstance3D.new()
		var mm := MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.mesh = BoxMesh.new()
		mm.instance_count = groups[id].size()
		for i in mm.instance_count:
			mm.set_instance_transform(i,groups[id][i])
		batch.multimesh = mm
		var mat := StandardMaterial3D.new()
		mat.albedo_color = Color(["14232c","243943","996237","4a5559"][id])
		mat.metallic = 0.42
		mat.roughness = 0.34
		if id==2:
			mat.emission_enabled = true
			mat.emission = Color("ffad58")
			mat.emission_energy_multiplier = 0.42
		batch.material_override = mat
		batch.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		parent.add_child(batch)
	groups.clear()


func costume(actor: Node3D) -> void:
	for mesh in actor.get_node("BodyMesh").find_children("*","MeshInstance3D",true,false):
		if mesh.name != &"Costume" and not mesh.name.ends_with("Shin") and not mesh.name.ends_with("Boot") and not mesh.name.ends_with("Forearm"):
			continue
		dress_mesh(mesh,mesh.get_parent().name==&"Head")


static func dress_mesh(mesh: MeshInstance3D, is_face: bool) -> void:
	var source = mesh.get_active_material(0)
	if source is StandardMaterial3D and source.albedo_texture:
		var fabric := ShaderMaterial.new()
		fabric.shader = preload("res://scripts/visuals/skin.gdshader") if is_face else preload("res://scripts/visuals/fabric.gdshader")
		fabric.set_shader_parameter("fabric",source.albedo_texture)
		fabric.set_shader_parameter("grain",NOISE)
		if is_face:
			fabric.set_shader_parameter("portraits",preload("res://assets/characters/faces.png"))
		else:
			fabric.set_shader_parameter("wardrobe",preload("res://assets/characters/wardrobe.png"))
			fabric.set_shader_parameter("coat_backs",preload("res://assets/characters/coat_backs.png"))
		mesh.material_override = fabric
