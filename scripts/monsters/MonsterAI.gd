extends RefCounted
enum State { IDLE,PATROL,SUSPICIOUS,INVESTIGATE,SEARCH,CHASE,CAPTURE,RETURN }
var state=State.IDLE
var actor
var target=22.0
var elapsed=0.0
var pace=0.0
var look=-1
var alert=0.0
var forced=false
var game
var last_seen=0.0
func setup(g):
	game=g
	actor=g.room.mother
func switch(next):
	state=next
	elapsed=0
	if next in [State.SUSPICIOUS,State.CHASE,State.CAPTURE]:game.cue("voice",actor.position)
func reset(cp):
	actor.position=Vector3(27 if cp==2 else 28.7,0,-.38)
	look=-1
	alert=0
	forced=false
	switch(State.IDLE)
func hear(x,power):
	if state in [State.PATROL,State.RETURN,State.SEARCH] and absf(x-actor.position.x)<power:
		target=clampf(x,19,31)
		switch(State.SUSPICIOUS)
func tick(dt):
	var p=game.player
	var x=p.position.x
	var dx=x-actor.position.x
	elapsed+=dt
	var moving=0.0
	if x>=32 and not forced:
		forced=true
		actor.position.x=clampf(actor.position.x,28.25,30.55)
		switch(State.CHASE)
	if x>47.64:
		if state!=State.SEARCH:switch(State.SEARCH)
		actor.position.x=move_toward(actor.position.x,46.92,dt*4)
		look=1
		pose(dt,2)
		return
	if state==State.IDLE:
		if x>18.45 and game.checkpoint<2:
			switch(State.PATROL)
			target=19.25
	elif state!=State.CAPTURE:
		var seen=not p.hidden and x>18.37 and (dx*look>0 or absf(dx)<1.4) and absf(dx)<(3.1 if p.crouch else 6.2)
		if seen:
			last_seen=x
			alert+=dt
		else:alert=maxf(0,alert-dt*1.6)
		if alert>.63 and state!=State.CHASE:switch(State.CHASE)
		match state:
			State.PATROL,State.RETURN:
				moving=1.57
				if absf(target-actor.position.x)<.04:
					switch(State.SEARCH)
			State.SUSPICIOUS:
				if elapsed>.77:switch(State.INVESTIGATE)
			State.INVESTIGATE:
				moving=2.13
				if absf(target-actor.position.x)<.06:switch(State.SEARCH)
			State.SEARCH:
				if elapsed>2.48:
					target=30.8 if actor.position.x<24 else 19.25
					switch(State.RETURN)
			State.CHASE:
				target=last_seen if p.hidden and not forced else x
				moving=5.69 if forced else 4.47
				if p.hidden and not forced and elapsed>1.1:
					switch(State.SEARCH)
				elif absf(dx)<.95 and (not p.hidden or forced):
					switch(State.CAPTURE)
					game.capture()
		if moving>0:
			look=1 if target>actor.position.x else -1
			actor.position.x=move_toward(actor.position.x,target,dt*moving)
	p.fear=clampf(1-absf(dx)/9,0,1)
	pose(dt,moving)
func pose(dt,speed):
	var prev=pace
	pace+=dt*speed*1.89
	if int(prev/PI)!=int(pace/PI):game.cue("heavy",actor.position)
	var b=actor.get_node("Body")
	actor.rotation.y=lerp_angle(actor.rotation.y,PI if look<0 else 0,dt*4)
	var bend=.09
	if state==State.SEARCH:bend=.65+.28*sin(elapsed*2)
	if state==State.CHASE:bend=.47
	if state==State.CAPTURE:bend=1.12
	b.rotation.z=lerpf(b.rotation.z,-bend*.48+.028*sin(pace),dt*5)
	b.position.y=3.15+.062*sin(pace*2)-bend*.29
	b.get_node("Head").rotation.z=bend*.57+sin(elapsed*2)*.134
	b.get_node("Head").rotation.x=.59 if state==State.SUSPICIOUS else .12*sin(elapsed)
	for s in [-1,1]:
		var side="R" if s>0 else "L"
		var k=sin(pace)*s*minf(.53,speed*.19)
		b.get_node("Leg"+side).rotation.z=k+bend
		var arm=b.get_node("Arm"+side)
		arm.rotation.z=lerpf(arm.rotation.z,bend-k+.13+(.75 if state in [State.CHASE,State.CAPTURE] else .0),dt*6)
		arm.get_node("Elbow"+side).rotation.z=.13+.119*sin(elapsed*2+s)
