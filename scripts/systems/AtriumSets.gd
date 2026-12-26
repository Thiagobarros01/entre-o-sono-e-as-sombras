extends RefCounted
const SIGNS=["Sun","Moon","Star"]
const BASE=[316.,398.,480.]
const DOORS=[248.,258.,268.]
var g
var room
var bulbs=[]
var switches=[]
var dials=[]
var marks=[]
var weights=[]
var masses=[]
var beam
var rings=[]
var keys=[]
var clues=[]
var gates=[]
var bars=[]
var doors=[]
var shrouds=[]
var reward=[]
var pins=[]

func prop(id,x,y,z,size=1.,manual=false):
	var obj=room.place(id,x,y,z,size)
	if manual:room.props.erase(obj)
	return obj

func glow(x,y,z,color,r):
	var l=OmniLight3D.new()
	room.add_child(l)
	l.position=Vector3(x,y,z)
	l.light_color=Color(color)
	l.omni_range=r
	l.light_energy=0
	return l

func portal(x,id):
	var door=prop("Portal",x,0,-1.73)
	prop(SIGNS[id],x,3.05,-1.31)
	g.lights.point(x,2.69,-.6,"ffbe7a",1.66,4,true)
	doors.append(door)

func gate(x):
	gates.append(prop("Portcullis",x,0,0))
	bars.append(g.solid(Vector3(x,2,0),Vector3(.28,4.,3)))

func corridor(a,b):
	g.solid(Vector3((a+b)*.5,-.25,0),Vector3(b-a+1,.5,3.5))
	for x in [a,b]:g.solid(Vector3(x,2,0),Vector3(.28,4,3))
	for j in range(floori((a-6)/6.),ceili((b+6)/6.)):
		prop("Panel",j*6+3,0,-2.21)

func setup(game):
	g=game
	room=g.room
	corridor(239,292)
	for i in 3:
		portal(DOORS[i],i)
		var code=prop(SIGNS[[1,2,0][i]],DOORS[i],1.88,-1.31,.59,true)
		clues.append(code)
		var x=276+i*3
		prop("Stand",x,0,-.73)
		prop(SIGNS[i],x,3.25,-1.13,.87)
		var wheel=[]
		for j in 3:wheel.append(prop(SIGNS[j],x,1.61,-.59,.71,true))
		rings.append(wheel)
		pins.append(glow(x,1.54,.04,"ffb561",2.7))
		make_wing(i)
	gate(286)
	for x in [242,253,263,273,289]:
		prop("Chandelier",x,4.18,-.21,.82)
		g.lights.point(x,3.62,-.4,"ffc582",2.4,5.8,true)
		prop("Portrait",x,2.42,-1.92)
		prop("Thread",x,0,0)
	for x in [245,251,255,261,265,271,284]:
		var doll=prop("Shroud",x,0,-1.12,.89)
		shrouds.append(doll)
	for x in [246,257,269,279,286]:
		g.lights.point(x,1.4,1.35,"6995ab",.82,5)
	prop("Door",289,0,-1.72,1.13)
	for i in 5:
		var x=333+2*i
		var stand=prop("Stand",x,0,-.69)
		switches.append(stand.get_node("Botao"))
		prop("Sun",x,1.61,-.52,.67)
		bulbs.append(glow(x,1.58,-.06,"ffbc68",2.17))
		if i<4:
			var link=prop("Thread",x+1,1.51,-1.31,.338)
			link.scale.y=.57
	for i in 3:
		var x=416+3*i
		prop("Stand",x,0,-.87)
		var face=prop("Dial",x,1.64,-.62,.94)
		dials.append(face.get_node("Dial"))
		prop(SIGNS[i],x,3.14,-1.3,.71)
		marks.append(glow(x,1.72,.05,"68ffc5",2.1))
		var clue_x=403+i*4
		prop(SIGNS[i],clue_x,3.39,-1.31,.71)
		var clue=prop("Dial",clue_x,2,-1.42)
		clue.get_node("Dial").rotation.z=-[1.,3.,2.][i]*PI*.5
		g.lights.point(clue_x,2.39,-.27,"b3cabf",1.42,3.6)
	beam=prop("Scale",501,1.0,-1.63).get_node("Beam")
	for i in 5:
		var x=497+2*i
		var stand=prop("Stand",x,0,-.97,.92)
		var lever=prop("Key",x,.72,-.59,.85)
		weights.append(lever)
		var mass=prop("Weight",x,1.78,-.73,.89)
		masses.append(mass)
		var amount=[1,2,3,4,6][i]
		for j in amount:
			prop("Star",x+(j%3-1)*.28,1.25+floorf(j/3.)*.24,-.65,.19)
		g.lights.point(x,1.41,.16,"ffb367",.87,3)
	g.lights.point(501,4.24,-.18,"f3d6ac",2.62,5,true)

func make_wing(i):
	var a=BASE[i]
	corridor(a-2,a+57)
	portal(a,i)
	for k in range(0,56,6):
		var x=a+k+2
		var color=["80c2a7","87b6df","c09a86"][i]
		g.lights.point(x,3.62,-.67,color,2.26,5.33,k%12==0)
		if k%12==0:g.lights.motes(x,false)
		if k in [0,12,30,42,48]:
			prop("Letters",x,0,.43)
		match i:
			0:
				var glass=prop("Conservatory",x,0,-1.94)
				for m in glass.find_children("*","MeshInstance3D"):
					if m.name.begins_with("Vidro"):m.material_override=room.dressing.glass
				prop("Briar",x,0,-1.67,1.05)
				if k!=18 and k!=24:prop("Fern",x-1.2,0,-1.05,1.54)
			1:
				if k>=24:prop("Longcase",x,0,-1.46)
				prop("Mobile",x,5.1,-.21,.74)
			2:
				if k<12 or k>24:prop("Library",x,0,-1.2,1.59)
				if k!=18:prop("Shade",x,3.99,-.31,.89)
	for off in [7,15,31,44,54]:
		if i==0:prop("Fern",a+off,-.35,1.81,.89)
		elif i==1:prop("Portrait",a+off,2.41,-1.87,.67)
		else:prop("Shroud",a+off,0,-1.42,.89+off*.008)
	var obstacles=[[10.,40.],[13.,37.5,43.],[39.]][i]
	for off in obstacles:
		prop("Chest",a+off,0,0,.85)
		g.solid(Vector3(a+off,.35,0),Vector3(1.09,.7,2))
	if i!=1:
		prop("Desk",a+34,0,0)
		g.solid(Vector3(a+34,1.68,0),Vector3(3.02,1.97,2))
	else:
		for j in 5:
			var clock=prop("Clock",a+32+j,2.3+sin(j)*.77,-1.38,.79)
			clock.rotation.z=.68*j
	if i==2:
		for j in 4:prop("Shroud",a+3+j*3,0,-.79,1.02+.11*j)
		prop("Belfry",a+9,0,-1.38)
		prop("Desk",a+8.4,0,0)
		g.solid(Vector3(a+8.4,1.68,0),Vector3(3.02,1.97,2))
	gate(a+29)
	var x=a+47
	prop("Thread",x,0,-.43)
	prop("Stand",x,0,-.65)
	prop(SIGNS[[1,2,0][i]],x,1.61,-.5,.74)
	keys.append(prop("Key",x,.66,-.22,.97,true))
	g.lights.point(x,1.18,.7,"ffcd70",1.78,3,true)
	prop("LookingGlass",a+53,0,-1.84,1.16)
	reward.append(prop("Rabbit",a+53,.61,-1.24,1.53,true))
	g.lights.point(a+53,1.63,-.38,"7ed0da",1.47,3)
	for off in [5,42,50]:
		g.lights.point(a+off,1.34,1.36,"75aab6",.85,4.5)
