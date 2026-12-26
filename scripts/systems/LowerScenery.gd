extends Node3D
var game
var echoes=[]
var veil
var hands=[]
var thread
var rabbit
var final_shadow
var shrouds=[]
var train
var wall
var caught_echo=false
var spectator
var bedside
var knocked=false
var seconds=0.

var player_nodes=[]
var twin_nodes=[]
var delay_line=[]
var index=0

func setup(g):
	game=g
	var room=g.room
	for j in range(13,35):
		room.place("Panel",j*6+3,0,-2.21)
	for x in [86,93,107.6,126,140.5,162,189,201]:
		room.place("Arch",x,0,0)
	for x in [87,91,105,110,127,142,151,159,169,175,181,190,201]:
		room.place("Door",x,0,-1.92,1.13)
	for x in [94,98,102,107,111]:
		room.place("Shade",x,4.27,-.31,.74)
	for x in [92,104,128,139,155,172,184,195]:
		room.place("Letters",x,0,.42,.91)
	for x in [112,116,120,124]:
		room.place("LookingGlass",x,0,-1.88)
		var child=room.place("Child",x,.48,-1.38,1.46,PI)
		room.props.erase(child)
		tint(child,Color("142332"))
		echoes.append(child)
		var parts=[]
		for path in ["Body","Body/Head","Body/ArmL","Body/ArmR","Body/LegL","Body/LegR","Body/LegL/KneeL","Body/LegR/KneeR","Body/ArmL/ElbowL","Body/ArmR/ElbowR"]:
			parts.append(child.get_node(path))
			if x==112:player_nodes.append(g.player.model.get_node(path))
		twin_nodes.append(parts)
		room.place("Shade",x,4.96,-.85,.63)
	for i in 48:delay_line.append([])
	spectator=room.place("Mother",124,.46,-1.39,.583,PI)
	spectator.scale.z=.113
	room.props.erase(spectator)
	tint(spectator,Color("090912"))
	for x in [128,140]:
		room.place("Organ",x,0,-1.45,.86)
	for x in [131,137,148,170,181]:
		room.place("Chandelier",x,4.98,-.83,.91)
	for x in [130,133,136,139]:
		room.place("Mobile",x,5.05,-1.49,.72)
	for x in [144,146,150,152,154,156,160,162,168,174,180,184]:
		var mask=room.place("Shroud",x,0,-1.23,1.06+.35*sin(x),x*.7)
		shrouds.append(mask)
		if x==160:veil=mask
	for x in [166,172,178,184,193]:
		var w=room.place("Window",x,0,-1.96)
		w.get_node("Chuva").material_override=room.dressing.glass
		g.lights.motes(x,true)
		g.lights.motes(x,false)
	for x in [170.,176.,182.]:
		room.place("Chest",x,0,0,.91)
		g.solid(Vector3(x,.37,0),Vector3(1.15,.74,2))
	room.place("Desk",187,0,0)
	g.solid(Vector3(187,1.68,0),Vector3(3.02,1.97,2))
	room.place("Belfry",148,0,-1.01)
	train=room.place("Train",148,0,-.39,1.29,PI)
	room.place("Thread",148,0,.04)
	wall=room.place("Portcullis",160,0,0)
	room.place("Wardrobe",191,0,-1.32)
	room.place("Bed",195,0,-1.18)
	room.place("Thread",196,0,.07)
	rabbit=room.place("Rabbit",195,.66,-.53,1.17,-.36)
	room.props.erase(rabbit)
	room.place("Mobile",195,4.35,-.55)
	room.place("Longcase",199,0,-1.28)
	bedside=OmniLight3D.new()
	add_child(bedside)
	bedside.position=Vector3(194.2,2.14,.35)
	bedside.light_color=Color("ffb978")
	bedside.omni_range=4.7
	bedside.light_energy=0.
	var clock=room.place("Clock",199,3.58,-.88,.85)
	for child in clock.get_children():
		if child.name.begins_with("Ponteiro"):
			var axle=Node3D.new()
			clock.add_child(axle)
			child.reparent(axle,true)
			hands.append(axle)
	final_shadow=room.place("Child",193,1.31,-1.62,1.81)
	room.props.erase(final_shadow)
	final_shadow.scale.z=.036
	tint(final_shadow,Color("060710"))
	# A luz vem de cima na oficina e de baixo no corredor dos reflexos.
	for x in [89,95,99,103,107]:
		g.lights.point(x,3.99,.31,"96d8bb",2.21,5,true)
	for x in [112,116,120,124]:
		g.lights.point(x,.39,-.96,"6eb7f8",1.92,4)
	for x in [128,134,140,148,169,181,195,199]:
		g.lights.point(x,3.44,.01,"ffb46e",2.44,5.2,true)
	for x in [144,151,155,159,163,166,172,178,184,189,193]:
		g.lights.point(x,3.15,-.84,"80bce2",3.12,5.6,true)
	for x in [137,142,153,164,175,186,197]:
		g.lights.point(x,1.52,1.22,"85969e",.91,4)
	g.solid(Vector3(144,-.25,0),Vector3(120,.5,3.4))
	for x in [86,201]:g.solid(Vector3(x,2,0),Vector3(.4,5,3))

func tint(obj,color):
	var ink=StandardMaterial3D.new()
	ink.albedo_color=color
	ink.roughness=.96
	for mesh in obj.find_children("*","MeshInstance3D"):
		mesh.material_override=ink
		mesh.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

func reset(_cp):
	seconds=0

	caught_echo=false
	knocked=false
	spectator.visible=false
	bedside.light_energy=0
	for i in 48:delay_line[i]=[]
	for hand in hands:hand.rotation.z=0
	for e in echoes:e.visible=false
	final_shadow.visible=false
	rabbit.visible=false
	index=0
	veil.scale=Vector3.ONE*1.83
	for s in shrouds:s.rotation.z=0

func tick(dt):
	seconds+=dt
	var p=game.player
	var x=p.position.x
	rabbit.visible=x>185
	final_shadow.visible=x>189
	if x>189:
		final_shadow.get_node("Body/Head").rotation.z=sin(seconds*.7)*.22
		final_shadow.get_node("Body/ArmR").rotation.z=1.3+.4*sin(seconds)
	for s in shrouds:
		if absf(x-s.position.x)<10:
			var unseen=s.position.x<x-1.6
			s.rotation.z=lerpf(s.rotation.z,-.21 if unseen else .024*sin(seconds+s.position.x),dt*3)
			s.rotation.y=lerp_angle(s.rotation.y,0.0 if unseen else PI,dt*2)
	spectator.visible=false
	if x<101 or x>135:
		for e in echoes:e.visible=false
		return
	var frame=[]
	for n in player_nodes:frame.append(n.rotation)
	delay_line[index]=frame
	for i in 4:
		var twin=echoes[i]
		var offset=clampf(x-twin.position.x,-1,1)
		twin.visible=absf(x-twin.position.x)<7.6
		twin.rotation.y=PI if p.face==1 else 0.0
		twin.get_node("Body").position.x=.24*offset
		var past=delay_line[posmod(index-i*13,48)]
		if not past.is_empty():
			for j in past.size():twin_nodes[i][j].rotation=past[j]
		if i==2 and x>119:
			twin.rotation.y=-PI*.5
			twin_nodes[i][2].rotation.z=2.58
			twin_nodes[i][3].rotation.z=2.58
		if i==3 and x>121.8:twin.visible=false
	if x>115 and not knocked:
		knocked=true
		game.cue("knock",Vector3(112,1.7,-1))
	if x>121.8 and x<127:
		spectator.visible=true
		spectator.get_node("Body/Head").rotation.z=-.32+.23*sin(seconds*3.)
		spectator.get_node("Body/ArmR").rotation.z=1.28+.24*sin(seconds*1.67)
	if x>121.8 and not caught_echo:
		caught_echo=true
		game.cue("voice",Vector3(118,1,-1))
		game.cam.impact=.102
		game.lights.reveal=1.3
	index=(index+1)%48
