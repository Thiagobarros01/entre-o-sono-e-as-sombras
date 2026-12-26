extends RefCounted
## O ruído do trem atrai a Mãe para a esquerda. A grade sobe quando ela alcança o fio.
var game
var set_piece
var ai
var barrier
var lure=false
var open=false
var pursuing=false
var final_run=false
var safe=false
var noise=0.0

func setup(g,decor):
	game=g
	ai=g.ai
	set_piece=decor
	barrier=g.solid(Vector3(160,2,0),Vector3(.27,4,3))

func reset(cp):
	lure=cp>=6
	open=lure
	final_run=false
	pursuing=false
	safe=cp>=7
	noise=0
	set_piece.train.position.x=143.4 if lure else 148.
	set_piece.wall.position.y=4.7 if open else 0.
	barrier.position.y=set_piece.wall.position.y+2
	if cp>=3:
		ai.actor.position=Vector3(184.6 if safe else (159.3 if lure else 156.4),0,-.59)
		ai.look=-1
		ai.actor.rotation.y=PI
		if safe:ai.switch(ai.State.SEARCH)

func tick(dt):
	var p=game.player
	var x=p.position.x
	var mom=ai.actor
	var dist=absf(x-mom.position.x)
	var velocity=0.
	ai.elapsed+=dt
	p.fear=move_toward(p.fear,clampf(1-dist/10.,0,1),dt*1.5)
	if x<138 and not pursuing and not lure:return
	if x>185.69:safe=true
	if safe:
		if ai.state!=ai.State.SEARCH:ai.switch(ai.State.SEARCH)
		ai.look=1
		mom.position.x=move_toward(mom.position.x,184.5,dt*4.3)
		ai.pose(dt,0.)
		return
	if not lure and absf(x-148)<1.32 and Input.is_action_just_pressed("use"):
		lure=true
		p.reach=.5
		game.cue("chime1",set_piece.train.position)
		ai.switch(ai.State.SUSPICIOUS)
	if lure and not open:
		set_piece.train.position.x=move_toward(set_piece.train.position.x,143.4,dt*2.91)
		noise-=dt
		if noise<=0:
			game.cue("metal",set_piece.train.position)
			noise=.86
		if not pursuing and ai.elapsed>.72 and ai.state==ai.State.SUSPICIOUS:ai.switch(ai.State.INVESTIGATE)
		if not pursuing and ai.state==ai.State.INVESTIGATE:
			velocity=2.12
			mom.position.x=move_toward(mom.position.x,143.4,dt*velocity)
			if mom.position.x<144.1:
				open=true
				game.cue("heavy",set_piece.wall.position)
				ai.switch(ai.State.SEARCH)
	if open:
		set_piece.wall.position.y=move_toward(set_piece.wall.position.y,4.7,dt*2.4)
		barrier.position.y=set_piece.wall.position.y+2
	if game.checkpoint==6 and not final_run and x>=163:
		# O vulto alto se desfaz quando a Mãe reaparece.
		set_piece.veil.scale.y=1.83-1.57*smoothstep(163.,165.,x)
	if x>=165 and not final_run:
		final_run=true
		game.lights.reveal=1.3
		game.cam.impact=.115
		game.cue('thunder',Vector3(160,3,-1))
		mom.position.x=160.33
		mom.rotation.y=0
		pursuing=true
		ai.switch(ai.State.CHASE)
	if not pursuing and not final_run and game.checkpoint<6:
		if (not lure and x>150.6) or (lure and dist<3.26 and not p.crouch):
			pursuing=true
			ai.switch(ai.State.CHASE)
	if pursuing:
		velocity=5.71 if final_run else 6.14
		ai.look=1 if x>mom.position.x else -1
		mom.position.x=move_toward(mom.position.x,x,dt*velocity)
		if absf(mom.position.x-x)<.91:
			ai.switch(ai.State.CAPTURE)
			game.capture()
			return
	ai.pose(dt,velocity)
