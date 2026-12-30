extends Control

var campaign
var origin: Vector2
var zoom: float
const INK := Color("101f32")
const BLUE := Color("80e3ee")
const WARM := Color("ffd27e")


func locate(v: Vector3) -> Vector2:
	return origin + Vector2(v.x,v.z)*zoom


func block(x: float,z: float,w: float,h: float,c: Color) -> void:
	var footprint := Rect2(origin+Vector2(x-w/2,z-h/2)*zoom,Vector2(w,h)*zoom)
	draw_rect(footprint,c)
	draw_rect(footprint,Color(BLUE,.28),false,1)


func label(p: Vector2,words: String,c: Color) -> void:
	draw_string(ThemeDB.fallback_font,p,words,HORIZONTAL_ALIGNMENT_LEFT,-1,15,c)


func pin(pos: Vector3,title: String,done := false) -> void:
	var p := locate(pos)
	var color := Color("93a5b8") if done else BLUE
	draw_circle(p,4,color)
	var width := ThemeDB.fallback_font.get_string_size(title,HORIZONTAL_ALIGNMENT_LEFT,-1,15).x
	var x := p.x+11 if pos.x>=0 else p.x-width-11
	label(Vector2(x,p.y+5),title,color)


func _draw() -> void:
	if not campaign:
		return
	var id: int = campaign.district
	origin = Vector2(size.x/2,192)
	zoom = 8.5 if id < 0 else (2.7 if id>=4 else 4.8)
	draw_rect(Rect2(Vector2.ZERO,size),Color("061016"))
	for i in range(-14,15):
		var x := origin.x+i*25
		draw_line(Vector2(x,0),Vector2(x,size.y),Color("a0d0e013"))
	for i in range(-7,8):
		var y := origin.y+i*25
		draw_line(Vector2(0,y),Vector2(size.x,y),Color("a0d0e013"))
	for r in [54,108,162]:
		draw_arc(origin,r,0,TAU,90,Color("a0d0e028"),1,true)
	var blue := Color("31526a")
	var grey := Color("22364b")
	var pos: Vector3 = campaign.player.global_position
	if id<0:
		block(0,0,8,40,blue)
		block(0,0,28,4,blue)
		block(-2.25,-14,3.5,5,grey)
		for node in ["Mira","Kabir","DrSen","Boat","MemoryEmitter","WetPhoto","CleanPass","DisasterLog","MeltedBadge"]:
			var item = campaign.world.get_node(node)
			if item is MemoryObject and GameState.has_memory(item.memory_id):
				continue
			var caption: String = item.display_name if item is MemoryObject else (item.npc_name if item is NPCCharacter else ("Central Pillar" if node=="MemoryEmitter" else node))
			pin(item.global_position,caption)
	else:
		pos -= campaign.ORIGIN
		if id>=4:
			var width := 54 if id==7 else 104
			block(0,0,width,128,grey)
			for rect in campaign.zone.footprints:
				var mid: Vector2 = rect.get_center()
				block(mid.x,mid.y,rect.size.x,rect.size.y,blue)
			block(0,-48,width,1.2,WARM)
			if campaign.missing()==3:
				block(0,-48,10,2,grey)
		else:
			block(0,0,48,76,grey)
		if id==0:
			for x in [-10,10]:
				for z in [-12,5]:
					block(x,z,9,10,blue)
		elif id==1:
			for x in [-8,8]:
				block(x,0,2,75,blue)
			if id not in GameState.solved:
				block(8,-6,4,24,Color("a96a4c"))
		elif id==2:
			for x in [-17,-7,7,17]:
				for z in [-27,-10,8,24]:
					block(x,z,4,4,Color("528975"))
		elif id==3:
			for x in [-12,0,12]:
				block(x,0,5,42,blue)
			block(-6,-24,17,8,blue)
			block(6,24,17,8,blue)
			block(6,-24,17,8,blue)
			label(origin+Vector2(-153,110),"Start  >",WARM)
		for spot in campaign.zone.spots:
			pin(spot.position,spot.prompt_text,spot.get_meta("badge").text.begins_with("[+]"))
	var p := locate(pos)
	var focus: Vector3 = campaign.target
	if id>=0:
		focus -= campaign.ORIGIN
	var goal := locate(focus)
	draw_arc(goal,9,0,TAU,36,WARM,1.8,true)
	draw_arc(goal,13,0,TAU,36,Color(WARM,.38),1,true)
	draw_circle(p,6,WARM)
	draw_line(p,p+Vector2.UP.rotated(-campaign.player.camera_pivot.rotation.y)*17,WARM,3)
	label(Vector2(15,28),"NORTH",BLUE)
	draw_circle(Vector2(16,358),5,WARM)
	label(Vector2(28,364),"You",WARM)
	draw_arc(Vector2(83,358),7,0,TAU,28,WARM,1.7,true)
	label(Vector2(96,364),"Objective",WARM)
	var meters := roundi(Vector2(pos.x-focus.x,pos.z-focus.z).length())
	label(Vector2(size.x-94,29),"%d m" % meters,WARM)
