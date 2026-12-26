extends Node3D
## CapÃ­tulo II. Coordenadas independentes do Ã¡trio e checkpoints 9 a 12.
var game
var built=false
var clock=0.
var gates=[]
var bars=[]
var buttons=[]
var indicators=[]
var dial=[0,0,0]
var solved=[false,false,false]
var hunter
var sentinel
var rabbit
var danger=0.
var ending=0.
var completed=false
var lamps=[]
var progress=0
const GOAL=[1,3,2]
func setup(g):
	game=g
func build():
	if built:return
	built=true
	var r=game.room
	game.solid(Vector3(652,-.25,0),Vector3(100,.5,3.5))
	for x in [603,701]:game.solid(Vector3(x,2,0),Vector3(.3,5,3))
	for x in range(606,701,6):r.place("Panel",x,0,-2.21)
	for x in [607,649,675,698]:r.place("RibArch",x,0,-.65,1.32)
	for x in [611,638,683]:r.place("CribTower",x,0,-1.33,1.05)
	for x in [621,642,671,690]:r.place("RootHand",x,0,-1.6,1.15,PI if x==642 else 0)
	for x in [618,659,687]:r.place("Bed",x,0,-1.2,.84)
	for x in [608,633,668,693]:r.place("Shroud",x,0,-1.38,1.18,sin(x))
	for x in [614,651,678]:r.place("LookingGlass",x,0,-1.91)
	for x in [612,643,664,692]:
		r.place("Shade",x,4.8,-.5)
		game.lights.point(x,3.5,.5,"8aaab7",2.2,6.5,true)
	for x in [632,662,696]:r.place("Wardrobe",x,0,-1.2)
	for i in 3:
		var x=629.+i*20
		gates.append(r.place("Portcullis",x,0,0))
		bars.append(game.solid(Vector3(x,2,0),Vector3(.28,4,3)))
		var station=r.place("Stand",x-4,0,-.4)
		buttons.append(station)
		var l=OmniLight3D.new()
		add_child(l);l.position=Vector3(x-4,1.3,.4);l.light_color=Color("dfa575");l.omni_range=2.5;lamps.append(l)
		if i==0:
			# Contagem de coelhos revela a ordem dos trÃªs mostradores.
			for j in 3:
				var d=r.place("Dial",618+j*3,1.5,-1.4,.64)
				indicators.append(d)
				for k in GOAL[j]:r.place("Rabbit",618+j*3+(k-GOAL[j]*.5)*.29,2.,-1.4,.5)
	hunter=r.place("Vigilia",677,0,-.3,1.4)
	r.props.erase(hunter)
	sentinel=r.place("Vigilia",647,.3,-1.2,1.8,PI)
	r.props.erase(sentinel)
	for x in [614.,638.,657.,678.,689.]:
		r.place("Chest",x,0,0,.8)
		game.solid(Vector3(x,.32,0),Vector3(.95,.64,2.))
	rabbit=r.place("Rabbit",697,0,0,1.1)
	for actor in [hunter,sentinel]:
		var aps=actor.find_children("*","AnimationPlayer",true,false)
		var ap=aps[0] if not aps.is_empty() else null
		if ap and not ap.get_animation_list().is_empty():
			var clip=ap.get_animation_list()[-1]
			ap.get_animation(clip).loop_mode=Animation.LOOP_LINEAR
			ap.play(clip)
func reset(cp):
	if cp<9:
		if built:
			hunter.visible=false;sentinel.visible=false;rabbit.visible=false
		return
	build()
	clock=0;danger=0;ending=0;completed=false
	dial=[0,0,0]
	solved=[cp>=10,cp>=11,cp>=12]
	progress=0
	for i in 3:
		gates[i].position.y=4.7 if solved[i] else 0
		bars[i].position.y=gates[i].position.y+2
	hunter.position=Vector3(661 if cp==12 else 677,0,-.3)
	hunter.visible=false;sentinel.visible=true
	rabbit.visible=true
func tick(dt):
	clock+=dt
	var p=game.player
	var x=p.position.x
	var use=Input.is_action_just_pressed("use") and p.is_on_floor()
	for i in 3:
		lamps[i].light_energy=1.4 if solved[i] else .5+.3*sin(clock*2+i)
		gates[i].position.y=move_toward(gates[i].position.y,4.7 if solved[i] else 0,dt*2.4)
		bars[i].position.y=gates[i].position.y+2
	for i in 3:
		indicators[i].rotation.z=lerp_angle(indicators[i].rotation.z,dial[i]*PI*.5,dt*5)
		if absf(x-618-i*3)<1.1 and use and not solved[0]:
			dial[i]=(dial[i]+1)%4
			game.cue("tick",p.position)
	if dial==GOAL and not solved[0]:
		solved[0]=true;game.cue("metal",gates[0].position)
	if x>630 and game.checkpoint==9:game.mark(10)
	# O Vigilante inspira e escuta. O tecido sobe antes da janela perigosa.
	var breath=fmod(clock,8.)
	sentinel.position.y=.3+.26*sin(breath*TAU/8)
	sentinel.visible=absf(x-647)<18
	var listening=breath>4 and breath<6.6
	sentinel.rotation.y=lerp_angle(sentinel.rotation.y,0. if listening else PI,dt*2)
	if x>634 and x<648:
		p.fear=move_toward(p.fear,.6 if listening else .12,dt)
		if listening and absf(p.velocity.x)>2.2:danger+=dt
		else:danger=maxf(0.,danger-dt*2)
		if danger>.65:game.capture();return
	if use and absf(x-645)<1.2 and not listening:
		solved[1]=true;game.cue("heavy",sentinel.position)
	if x>650 and game.checkpoint==10:game.mark(11)
	# Duas voltas na manivela, seguidas de fuga por cima de mÃ³veis.
	if use and absf(x-665)<1.2 and not solved[2]:
		progress+=1;game.cue("metal",p.position)
		if progress>=2:solved[2]=true
	if x>670 and game.checkpoint==11:
		game.mark(12);hunter.position.x=661;hunter.visible=true
	if game.checkpoint==12 and x<695:
		hunter.visible=true
		hunter.position.x=move_toward(hunter.position.x,x,dt*3.4)
		hunter.rotation.y=0
		p.fear=clampf(1-absf(x-hunter.position.x)/14,0,1)
		if absf(x-hunter.position.x)<.8:game.capture();return
	else:hunter.visible=false
	if x>695 and use and ending==0:
		ending=.01;p.frozen=true;p.velocity=Vector3.ZERO;game.cue("creak",rabbit.position)
	if ending>0:
		ending+=dt
		game.cam.closeup=.55*sin(minf(ending/5,1.)*PI)
		game.fx.material.set_shader_parameter("fade",smoothstep(4,6,ending))
		if ending>6 and not completed:
			completed=true
			if not game.testing:game.save.write("chapter_two_finished",true)
			game.restart(13);game.mark(13);game.player.position=Vector3(755,.01,0);game.player.frozen=false;game.fx.material.set_shader_parameter("fade",0.)
