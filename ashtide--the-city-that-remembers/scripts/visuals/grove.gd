extends RefCounted

# Bake the entire grove into a single two-sided, vertex-coloured mesh.
var surface := SurfaceTool.new()
var rng := RandomNumberGenerator.new()


func build(parent: Node3D) -> void:
	rng.seed = 417
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	for x in [-17,-7,7,17,0]:
		for z in ([-25] if x == 0 else [-27,-10,8,24]):
			var scale := 2.15 if x == 0 else rng.randf_range(0.92,1.19)
			var base := Vector3(x,0,z)
			var fork := base+Vector3(0.18,2.8,-0.1)*scale
			_limb(base,fork,0.52*scale,0.25*scale)
			for i in 8:
				var angle := i*2.4 + rng.randf()
				var out := Vector3(cos(angle),0,sin(angle))
				var elbow := fork+(out*1.07+Vector3.UP*rng.randf_range(.52,2.6))*scale
				_limb(fork,elbow,.22*scale,.11*scale)
				for j in 4:
					var tip := elbow+(out.rotated(Vector3.UP,j*.48-.72)*rng.randf_range(.63,1.73)+Vector3.UP*rng.randf_range(.7,2.36))*scale
					_limb(elbow,tip,.102*scale,.022*scale)
					var pigment := Color("3e8972").lerp(Color("a4ad64"),rng.randf()*.65)
					for k in 42:
						var t := rng.randf()
						var pos := elbow.lerp(tip,.55+.45*t)+Vector3(rng.randfn(0,.51),rng.randfn(0,.43),rng.randfn(0,.51))*scale
						var axis := Vector3(rng.randf_range(-1,1),rng.randf_range(-.8,.23),rng.randf_range(-1,1)).normalized()*.34*scale
						var side := axis.cross(Vector3.UP)*.58
						var mid := pos+Vector3.UP*.09
						var color := pigment.darkened(rng.randf_range(.0,.55))
						_triangle(pos-axis,mid+side,pos+axis,color)
						_triangle(pos-axis,pos+axis,mid-side,color)
	var canopy := MeshInstance3D.new()
	canopy.mesh = surface.commit()
	var mat := StandardMaterial3D.new()
	mat.vertex_color_use_as_albedo = true
	mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	mat.roughness = .72
	canopy.material_override = mat
	parent.add_child(canopy)


func _limb(start: Vector3, end: Vector3, base: float, tip: float) -> void:
	var axis := (end-start).normalized()
	var normal := axis.cross(Vector3.FORWARD).normalized()
	for i in 7:
		var a := normal.rotated(axis,TAU*i/7)
		var b := normal.rotated(axis,TAU*(i+1)/7)
		var color := Color("765445").darkened(rng.randf_range(.0,.4))
		_triangle(start+a*base,start+b*base,end+a*tip,color)
		_triangle(start+b*base,end+b*tip,end+a*tip,color)


func _triangle(a: Vector3,b: Vector3,c: Vector3,tint: Color) -> void:
	surface.set_color(tint)
	surface.set_normal((c-a).cross(b-a).normalized())
	surface.add_vertex(a)
	surface.add_vertex(b)
	surface.add_vertex(c)
