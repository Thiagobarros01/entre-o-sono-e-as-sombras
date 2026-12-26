extends RefCounted
enum State { IDLE,PATROL,SUSPICIOUS,INVESTIGATE,SEARCH,CHASE,CAPTURE,RETURN,LISTEN }
var state=State.IDLE
var actor
var target=22.0
var elapsed=0.0
var pace=0.0
var look=-1
var alert=0.0
var listened=false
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
	actor.rotation.y=PI
	pace=0
	momentum=0
	head_lag=0
	reach=0
	actor.get_node("Body").rotation.z=0
	actor.get_node("Body/Skirt").rotation.z=0
	alert=0
	forced=false
	listened=false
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
		game.lights.reveal=1.3
		game.cam.impact=.102
		forced=true
		actor.position.x=clampf(actor.position.x,28.25,30.55)
		switch(State.CHASE)
	if x>47.64:
		p.fear=move_toward(p.fear,0.0,dt*.56)
		if state!=State.SEARCH:switch(State.SEARCH)
		var walking=actor.position.x<46.91
		actor.position.x=move_toward(actor.position.x,46.92,dt*4)
		look=1
		pose(dt,2 if walking else 0)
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
		if not listened and p.hidden and absf(x-22)<.1 and absf(dx)<1.43 and state in [State.PATROL,State.INVESTIGATE,State.RETURN]:
			listened=true
			switch(State.LISTEN)
			game.cue("voice",actor.position)
		match state:
			State.LISTEN:
				if not p.hidden:
					switch(State.CHASE)
				elif elapsed>1.83:
					target=19.25
					switch(State.PATROL)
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
var breath_time=0.
var momentum=0.
var head_lag=0.
var reach=0.0
func pose(dt,speed):
	var prev=pace
	breath_time+=dt
	momentum=lerpf(momentum,speed,1-exp(-dt*5.5))
	pace+=dt*speed*lerpf(1.98,1.51,smoothstep(2.,5.9,speed))
	var footfall=int(prev/PI)!=int(pace/PI)
	if footfall:
		game.cue("heavy",actor.position)
		game.cam.impact=maxf(game.cam.impact,.048*game.player.fear)
	var b=actor.get_node("Body")
	var skirt=b.get_node("Skirt")
	var head=b.get_node("Head")
	var chase=state==State.CHASE
	var caught=state==State.CAPTURE
	var searching=state==State.SEARCH
	var listening=state in [State.LISTEN,State.SUSPICIOUS]
	var tension=clampf(momentum/4.9,0,1)
	var breath=sin(breath_time*1.94)+.16*sin(breath_time*4.1)
	var bend=.13+.024*breath
	if searching:bend=.77+.26*sin(elapsed*2.35)
	if listening:bend=.04
	if state==State.LISTEN:bend=.13+.96*smoothstep(.08,.86,elapsed)
	if chase:bend=.52
	if caught:bend=1.19
	reach=move_toward(reach,1.0 if caught else 0.0,dt*2.75)
	actor.rotation.y=lerp_angle(actor.rotation.y,PI if look<0 else 0,1-exp(-dt*5))
	b.rotation.z=lerpf(b.rotation.z,-bend+.036*sin(pace),1-exp(-dt*5.7))
	var transfer=sin(pace)*tension
	var hip=cos(pace)*tension
	b.position.z=lerpf(b.position.z,.085*transfer,1-exp(-dt*9))
	b.rotation.x=.042*transfer+.012*breath
	b.rotation.y=.088*hip
	var target_height=3.12-.069*cos(pace*2)*tension-.11*bend-.19*reach+.019*breath
	b.position.y=lerpf(b.position.y,target_height,1-exp(-dt*13))
	head_lag=lerpf(head_lag,b.rotation.z,1-exp(-dt*4.2))
	# Mantém a barra próxima ao chão enquanto a coluna dobra.
	skirt.rotation.z=-b.rotation.z+.049*sin(pace-.47)*tension
	skirt.rotation.y=sin(pace-.81)*.109*tension
	skirt.rotation.x=-b.rotation.x*.9
	skirt.position.z=-.052*transfer
	skirt.scale.y=b.position.y/3.09
	var snap=smoothstep(.21,.32,elapsed)*(1.0-smoothstep(.53,.79,elapsed))
	head.rotation.z=lerpf(head.rotation.z,-head_lag*.55-.27+.086*breath+.48*snap,1-exp(-dt*13))
	head.rotation.x=lerpf(head.rotation.x,.73 if listening else .108*sin(elapsed*1.64),1-exp(-dt*7))
	head.rotation.y=lerpf(head.rotation.y,(.82*sin(elapsed*2.1) if searching else -.31*snap)*look,1-exp(-dt*9))
	for s in [-1,1]:
		var side="R" if s>0 else "L"
		var leg=b.get_node("Leg"+side)
		var arm=b.get_node("Arm"+side)
		var elbow=arm.get_node("Elbow"+side)
		var hand=elbow.get_node("Hand"+side)
		var swing=cos(pace-.42)*s*tension
		var knee=leg.get_node("Knee"+side)
		var lift=maxf(0,-s*sin(pace))*tension
		leg.rotation.z=-b.rotation.z+.14*swing+.14*lift
		knee.rotation.z=-.28*lift
		knee.get_node("Foot"+side).rotation.z=-.14*swing+.05*lift
		var forward=.03-.36*swing+.07*breath
		if chase:forward=.83-.36*swing
		if searching:forward=.27+s*.22+.18*breath
		if state==State.LISTEN:forward=.12+.21*s+.36*smoothstep(.42,1.2,elapsed)
		if state==State.INVESTIGATE:forward+=.25+.13*s
		arm.rotation.x=lerpf(arm.rotation.x,-s*(.082+.06*tension),1-exp(-dt*4))
		if caught:forward=-.15+s*.08
		arm.rotation.z=lerpf(arm.rotation.z,-b.rotation.z+forward,1-exp(-dt*6))
		elbow.rotation.z=lerpf(elbow.rotation.z,.19+.127*sin(elapsed*2+s)-reach*.11,1-exp(-dt*8))
		var curl=.11+.18*sin(breath_time*2.7+s)+.59*reach-.21*cos(pace-.87)*s*tension
		hand.rotation.z=lerpf(hand.rotation.z,curl,1-exp(-dt*6))
		hand.rotation.x=.24*sin(breath_time*1.47+s)
