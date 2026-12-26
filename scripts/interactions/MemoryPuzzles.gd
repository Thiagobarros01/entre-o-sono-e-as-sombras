extends Node3D
## O ponteiro de cada caldeira procura a faixa dourada.
## No teatro a ordem se repete até o primeiro toque.
const DIALS=[95.,99.,103.]
const TOYS=[131.,134.,137.]
const SCORE=[1,0,2,0]
var game
var gauges=[]
var lamps=[]
var stands=[]
var shutters=[]
var stops=[]
var turns=[3,1,2]
var progress=0
var demo=0.0
var pulse=0.0
var selected=-1
var previous=-1
var cleared=[false,false]
var silence=0.0

func setup(g):
	game=g
	var room=g.room
	for x in DIALS:
		gauges.append(room.place("Boiler",x,0,-1.22))
	for i in 3:
		var x=TOYS[i]
		room.place("Carousel",x,0,-.73)
		var prop=room.place(["Train","Rabbit","Clock"][i],x,[1.18,1.08,1.5][i],-.7,[1.07,1.36,.56][i])
		stands.append(prop)
	for x in DIALS+TOYS:
		var l=OmniLight3D.new()
		add_child(l)
		l.position=Vector3(x,2.33 if x<110 else 1.43,-.05)
		l.omni_range=2.4
		l.light_energy=0
		lamps.append(l)
	for x in [107.,140.]:
		shutters.append(room.place("Portcullis",x,0,0))
		stops.append(g.solid(Vector3(x,2,0),Vector3(.28,4,3)))

func reset(cp):
	turns=[3,1,2] if cp<4 else [4,4,4]
	progress=4 if cp>=5 else 0
	cleared=[cp>=4,cp>=5]
	demo=0
	pulse=0
	silence=0
	selected=-1
	previous=-1
	for i in 2:
		shutters[i].position.y=4.72 if cleared[i] else 0.0
		stops[i].position.y=shutters[i].position.y+2
	for i in 3:
		gauges[i].get_node("Needle").rotation.z=-turns[i]*PI/2
		gauges[i].get_node("Wheel").rotation.z=-turns[i]*PI/2
		lamps[i+3].light_energy=0

func operate(p,x):
	p.reach=.51
	p.face=1 if x>p.position.x else -1
	game.cue("metal",Vector3(x,1,-.62))

func solve(i):
	cleared[i]=true
	game.cam.impact=.079
	game.cue("heavy",shutters[i].position)

func tick(dt):
	var p=game.player
	var x=p.position.x
	var use=Input.is_action_just_pressed("use") and p.is_on_floor()
	for i in 2:
		if cleared[i]:
			shutters[i].position.y=move_toward(shutters[i].position.y,4.72,dt*2.32)
			stops[i].position.y=shutters[i].position.y+2
	if x<112 or cleared[0]:
		for i in 3:
			if not cleared[0] and use and absf(DIALS[i]-x)<1.27:
				operate(p,DIALS[i])
				turns[i]+=1
				if turns.all(func(v):return v%4==0):solve(0)
			for node in ["Needle","Wheel"]:
				var part=gauges[i].get_node(node)
				part.rotation.z=move_toward(part.rotation.z,-turns[i]*PI/2,dt*5)
			lamps[i].light_color=Color("85ffd9" if turns[i]%4==0 else "ff722e")
			lamps[i].light_energy=1.12 if turns[i]%4==0 else .36
	if x<125 or x>146:
		for i in 3:lamps[i+3].light_energy=0
		return
	pulse=maxf(0,pulse-dt)
	silence=maxf(0,silence-dt)
	if not cleared[1]:
		if progress==0 and pulse<=0 and x>128.1:
			demo=fmod(demo+dt,5.5)
			var beat=int(demo/.93)
			selected=SCORE[beat] if beat<4 and fmod(demo,.93)<.64 else -1
			if selected!=previous and selected>=0:game.cue("chime"+str(selected),stands[selected].position)
			previous=selected
		elif pulse<=0:selected=-1
		for i in 3:
			if absf(x-TOYS[i])<1.19 and use:
				p.reach=.43
				p.face=1 if TOYS[i]>x else -1
				selected=i
				pulse=.57
				silence=9
				if SCORE[progress]==i:
					game.cue("chime"+str(i),stands[i].position)
					progress+=1
					if progress==4:solve(1)
				else:
					progress=0
					game.cue("voice",Vector3(x-2,1,0))
					game.cam.impact=.09
					demo=4.2
					previous=-1
		if silence<=0 and progress>0:
			progress=0
			demo=0
			previous=-1
	for i in 3:
		var lit=selected==i or cleared[1]
		var l=lamps[i+3]
		l.light_color=Color("ffba55" if not cleared[1] else "80ffe2")
		l.light_energy=lerpf(l.light_energy,2.64 if lit else .023,1-exp(-dt*14))
		stands[i].rotation.y=lerpf(stands[i].rotation.y,.53 if lit else -.16,1-exp(-dt*8))
