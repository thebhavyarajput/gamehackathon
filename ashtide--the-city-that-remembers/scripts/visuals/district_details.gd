extends RefCounted

const Port = preload("res://scripts/visuals/port.gd")
const IRON := Color("35454a")
const BRASS := Color("967348")
const BULB := Color("ffc886")
var zone


func install(district) -> void:
	zone = district
	match zone.area_id:
		0: _pier()
		1: _concourse()
		2: preload("res://scripts/visuals/grove.gd").new().build(zone)
		3: _beacon()
		_: _west()
	if zone.area_id != 3:
		var span := 48 if zone.area_id >= 4 else 28
		for z in range(-span,span+1,16):
			var half := 14 if zone.area_id>=4 else 20
			if zone.area_id<4:
				for s in [-1,1]:
					zone.box(half*s,7.48,z,.16,2.4,.16,IRON)
					zone.box(21.55*s,6.38,z,3.25,.17,.2,IRON)
			_wire(half,8.6,z,2.5)


func _wire(half: float, height: float, z: float, sag: float) -> void:
	var step := half/16.0
	for i in range(-16,16):
		var x := step*(i+.5)
		var y := height-sag*(1.-x*x/(half*half))
		var angle := atan(2*sag*x/(half*half))
		zone.box(x,y,z,step/cos(angle)+.02,.044,.044,IRON,false,false,angle)
		if i%4 == 0:
			zone.box(x,y-.19,z,.054,.38,.054,IRON)
			zone.box(x,y-.39,z,.31,.065,.31,BRASS)
			zone.box(x,y-.51,z,.13,.2,.13,BULB,false,true)


func _pier() -> void:
	Port.panel(zone,Vector3(-16,1.96,14.15),Vector2(8.85,3.64),0,Port.SHIP,Vector4(.15,0,.69,.74),.78)
	for s in [-1,1]:
		for i in 22:
			var z := 31-i*3.
			zone.box(1.74*s,.082,z,.12,.1,.51,BRASS)
			for j in [-1,1]:
				zone.box(1.74*s,.14,z+.18*j,.06,.025,.06,IRON)
		for z in [-28,-12,4,20]:
			var x : float = s*19.
			zone.box(x,5.3,z,.34,10.6,.34,IRON)
			for j in [-1,1]:
				zone.box(x+j*.27,5.3,z,.07,10.6,.08,BRASS)
			zone.box(x,8.68,z,1.7,.18,.25,BRASS)
		for z in [-12,5]:
			for x in [6,14]:
				for end in [-1,1]:
					zone.box(s*x,1.05,z+end*4.93,.4,2.1,.38,IRON)
					zone.box(s*x,2.13,z+end*4.93,.44,.09,.43,BULB,false,true)
	for z in [-18,17]:
		zone.box(0,8.6,z,40,.18,.21,IRON)
		for s in [-1,1]:
			zone.box(16*s,6.47,z,7.3,.19,.2,IRON,false,false,-s*.61)
	zone.box(0,7.82,17,7.2,1.28,.21,IRON)
	zone.box(0,7.21,17.14,7.2,.04,.04,BRASS)
	var sign = zone.sign_text("S A L T W A T E R    •    0 1",Vector3(0,7.83,17.14),BULB,.0105)
	sign.billboard = BaseMaterial3D.BILLBOARD_DISABLED


func _concourse() -> void:
	# Repeated iron ribs, suspended clock and windowed carriages.
	for z in range(-28,29,10):
		for i in range(-12,12):
			var a := PI*(i+.5)/24
			zone.box(18*sin(a),5.3+9.2*cos(a),z,2.45,.23,.32,IRON,false,false,atan(-.51*tan(a)))
			if i%3 == 0:
				zone.box(18*sin(a),5.3+9.2*cos(a),0,.17,.21,72,BRASS)
		for s in [-1,1]:
			zone.box(15*s,6.5,z,8.6,.29,.3,IRON,false,false,-s*.78)
	zone.box(0,8.61,12,.12,2.0,.18,BRASS)
	_dial(Vector3(0,6.68,12),1.33)
	for k in 3:
		var z := k*8.0
		for s in [-1,1]:
			Port.panel(zone.train,Vector3(s*2.092,2,z),Vector2(7.79,3.68),s*PI/2,Port.SHIP,Vector4(.03,0,.84,1),.64)
	Port.panel(zone.train,Vector3(0,2,20.01),Vector2(4,3.67),0,Port.SHIP,Vector4(.33,0,.34,1),.66)


func _dial(p: Vector3,r: float) -> void:
	var face := MeshInstance3D.new()
	var disk := CylinderMesh.new()
	disk.top_radius = r
	disk.bottom_radius = r
	disk.height = .24
	face.mesh = disk
	face.rotation.x = PI/2
	face.position = p
	face.material_override = zone.material(Color("e3bc81"),true)
	zone.add_child(face)
	for i in 60:
		var a := TAU*i/60
		zone.box(p.x+sin(a)*r,p.y+cos(a)*r,p.z,r*.12,.11,.35,IRON,false,false,-a)
		zone.box(p.x+sin(a)*r*.83,p.y+cos(a)*r*.83,p.z+.14,.04,.27 if i%5==0 else .10,.05,IRON,false,false,-a)
	for hand in [Vector2(17./60,.76),Vector2(4.283/12,.48)]:
		var a : float = hand.x*TAU
		var length : float = hand.y*r
		zone.box(p.x+sin(a)*length*.5,p.y+cos(a)*length*.5,p.z+.18,.086,length,.06,IRON,false,false,-a)


func _beacon() -> void:
	for i in 5:
		for side in [-1,1]:
			zone.box(19*side,11,-28+14*i,.45,22,.45,IRON)
			zone.box(19*side,21,-28+14*i,.68,.37,.68,BULB,false,true)
	for s in [-1,1]:
		zone.box(s*8,13,-32,.7,26,.7,IRON)
		zone.box(s*8,26,-32,.8,.3,.8,BULB,false,true)


func _west() -> void:
	for z in [-48,-32,-16,0,16,32,48]:
		for s in [-1,1]:
			zone.box(14*s,4.4,z,.19,8.8,.19,IRON)
			zone.box(14*s,8.7,z,.35,.11,.36,BRASS)
	if zone.area_id == 4:
		for s in [-1,1]:
			for z in [42,18,-7,-35]:
				for f in range(6):
					var y := 2.8+f*3.5
					Port.panel(zone,Vector3(13.96*s,y,z),Vector2(12.9,3.26),-s*PI/2,Port.WALL,Vector4(0,0,1,.51),.81)
					for j in 9:
						zone.box(13.21*s,y-.7,z-6.85+1.71*j,.043,.9,.045,IRON)
