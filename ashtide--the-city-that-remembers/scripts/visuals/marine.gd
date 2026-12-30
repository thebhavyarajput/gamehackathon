extends RefCounted

const WOOD := Color("855139")
const IRON := Color("29373e")
const PAINT := Color("305765")
const RUST := Color("b05b31")
const BRASS := Color("daaa65")


static func build(boat: Node3D, docks: Node3D) -> void:
	boat.get_node("HullMesh").hide()
	boat.get_node("BowMesh").hide()
	var hull := SurfaceTool.new()
	hull.begin(Mesh.PRIMITIVE_TRIANGLES)
	# Transverse sections run from the pointed bow to the squared transom.
	var last := []
	for j in 25:
		var t := j/24.0
		var z := -2.05+t*3.72
		var w := 0.035+0.93*(1.0-pow(1.0-t,3.0))-0.2*pow(t,5.0)
		var h := 0.55+0.26*pow(1.0-t,5.0)+0.05*pow(t,4.0)
		var ring := [Vector2(0,-0.14),Vector2(w*0.73,0.0),Vector2(w*0.88,0.18),Vector2(w*0.94,0.35),Vector2(w*0.96,0.4),Vector2(w,h),Vector2(w+0.023,h),Vector2(w+0.023,h+0.055),Vector2(w-0.07,h+0.055),Vector2(w-0.07,h),Vector2(w*0.81,0.17),Vector2(0,0.17)]
		var colors := [IRON,PAINT,PAINT,BRASS,PAINT,IRON,IRON,WOOD,WOOD,WOOD,WOOD]
		for sign_x in [-1,1]:
			for k in colors.size():
				var a: Vector3 = Vector3(ring[k].x*sign_x,ring[k].y,z)
				var b: Vector3 = Vector3(ring[k+1].x*sign_x,ring[k+1].y,z)
				if j>0:
					var c: Vector3 = Vector3(last[k].x*sign_x,last[k].y,z-3.72/24)
					var d: Vector3 = Vector3(last[k+1].x*sign_x,last[k+1].y,z-3.72/24)
					if sign_x>0:
						quad(hull,a,b,d,c,colors[k])
					else:
						quad(hull,c,d,b,a,colors[k])
				if j==0 or j==24:
					quad(hull,a,b,Vector3(0,b.y,z),Vector3(0,a.y,z),WOOD)
		last = ring
	for z in [-1.04,0,0.97]:
		plank(hull,Vector3(0,0.346,z),Vector3(1.56,0.068,0.35),WOOD.lightened(0.12))
	for j in 8:
		for s in [-1,1]:
			var z := -0.91+j*0.32
			plank(hull,Vector3(s*0.8,0.35,z),Vector3(0.055,0.36,0.055),IRON)
	plank(hull,Vector3(0,0.41,1.66),Vector3(1.4,0.37,0.075),PAINT)
	plank(hull,Vector3(0,0.64,1.69),Vector3(0.44,0.38,0.32),IRON)
	plank(hull,Vector3(0,0.74,1.69),Vector3(0.46,0.06,0.34),RUST)
	commit(hull,boat)
	for dock in docks.get_children():
		if dock is CSGBox3D:
			var deck := SurfaceTool.new()
			deck.begin(Mesh.PRIMITIVE_TRIANGLES)
			var size: Vector3 = dock.size
			var count := ceili(size.z/0.24)
			var depth := size.z/count
			var y := size.y/2
			for i in count:
				var z := -size.z/2+(i+0.5)*depth
				plank(deck,Vector3(0,y+0.006,z),Vector3(size.x,0.04,depth-0.013),WOOD.darkened(0.08+0.05*(i*7%6)))
				for s in [-1,1]:
					if i%2==0:
						plank(deck,Vector3(s*(size.x*0.5-0.26),y+0.031,z),Vector3(0.12,0.012,depth-0.02),BRASS)
			for s in [-1,1]:
				plank(deck,Vector3(s*(size.x/2-0.06),y+0.035,0),Vector3(0.12,0.09,size.z),IRON)
				if size.y>1:
					for j in [-1,0,1]:
						plank(deck,Vector3(s*size.x/2,0,j*(size.z/2-0.13)),Vector3(0.14,size.y+0.1,0.14),IRON)
			commit(deck,dock)
			var plank_skin := ShaderMaterial.new()
			plank_skin.shader = preload("res://scripts/visuals/timber.gdshader")
			plank_skin.set_shader_parameter("timber",preload("res://assets/textures/evidence.png"))
			dock.get_child(-1).material_override = plank_skin


static func quad(tool: SurfaceTool,a: Vector3,b: Vector3,c: Vector3,d: Vector3,col: Color) -> void:
	for v in [a,b,c,a,c,d]:
		tool.set_color(col)
		tool.add_vertex(v)


static func plank(tool: SurfaceTool,p: Vector3,size: Vector3,col: Color) -> void:
	var mesh := BoxMesh.new()
	mesh.size = size
	tool.set_color(col)
	for v in mesh.get_faces():
		tool.add_vertex(p+v)


static func commit(tool: SurfaceTool,parent: Node3D) -> void:
	tool.generate_normals()
	var body := MeshInstance3D.new()
	body.mesh = tool.commit()
	var mat := StandardMaterial3D.new()
	mat.vertex_color_use_as_albedo = true
	mat.vertex_color_is_srgb = true
	mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	mat.roughness = 0.48
	mat.metallic = 0.19
	body.material_override = mat
	parent.add_child(body)
