extends RefCounted
## As pistas ficam no espaço físico. A ordem das alas não muda as soluções.
const TARGET=[1,3,2]
const MASS=[1,2,3,4,6]
const CODE=[1,2,0]
var bulbs=10
var hours=[0,0,0]
var pans=[0,0,0,0,0]
var seal=[0,0,0]
var solved=[false,false,false]
var unlocked=false
var pieces
var game
var actions=0

func reset(mask):
	solved=[bool(mask&1),bool(mask&2),bool(mask&4)]
	bulbs=31 if solved[0] else 10
	hours=TARGET.duplicate() if solved[1] else [0,0,0]
	pans=[2,1,2,2,1] if solved[2] else [0,0,0,0,0]
	seal=[0,0,0]
	unlocked=false
	actions=0
	refresh()

func difference():
	var balance=0
	for i in 5:
		if pans[i]:balance+=MASS[i]*(1 if pans[i]==1 else -1)
	return balance

func turn(wing,i,mask):
	if wing<0:
		if not (mask&(1<<i)):return
		seal[i]=(seal[i]+1)%3
		unlocked=mask==7 and seal==CODE
	elif solved[wing]:return
	elif wing==0:
		bulbs^=(7<<i)>>1
		bulbs&=31
		solved[0]=bulbs==31
	elif wing==1:
		hours[i]+=1
		if i<2:hours[i+1]+=1
		solved[1]=true
		for j in 3:
			if hours[j]%4!=TARGET[j]:solved[1]=false
	else:
		pans[i]=(pans[i]+1)%3
		solved[2]=not pans.has(0) and difference()==0
	actions+=1
	game.player.reach=.52
	game.cue("tick" if wing==1 else "metal",game.player.position)
	refresh()
	if unlocked or (wing>=0 and solved[wing]):
		game.cue("heavy",game.player.position+Vector3(3,1,0))
		game.cam.impact=.067

func refresh():
	for i in 5:
		var on=bool(bulbs&(1<<i))
		pieces.bulbs[i].light_energy=2.85 if on else .042
		pieces.bulbs[i].light_color=Color("ffb953" if not solved[0] else "80ffe0")
		pieces.switches[i].rotation.z=.48 if on else -.48
		pieces.weights[i].rotation.z=[0.,.52,-.52][pans[i]]
	for i in 3:
		for j in 3:pieces.rings[i][j].visible=seal[i]==j
		pieces.marks[i].light_energy=1.2 if hours[i]%4==TARGET[i] else .03

func tick(dt):
	for i in 3:
		var dial=pieces.dials[i]
		dial.rotation.z=move_toward(dial.rotation.z,-hours[i]*PI*.5,dt*5.5)
	for i in 4:
		var opened=unlocked if i==3 else solved[i]
		var gate=pieces.gates[i]
		gate.position.y=move_toward(gate.position.y,4.7 if opened else 0.,dt*3.)
		pieces.bars[i].position.y=gate.position.y+2
	var beam=pieces.beam
	beam.rotation.z=lerpf(beam.rotation.z,-difference()*.026,1-exp(-dt*5.))
	for pan in beam.get_children():
		if pan.name in ["Left","Right"]:pan.rotation.z=-beam.rotation.z
	for i in 5:
		var target=Vector3(497+i*2,1.78,-.73)
		if pans[i]:
			var side="Right" if pans[i]==1 else "Left"
			var socket=beam.get_node(side)
			target=socket.global_position+Vector3((i-2)*.2,-1.19,.04)
		var obj=pieces.masses[i]
		obj.position=obj.position.lerp(target,1-exp(-dt*6.5))
