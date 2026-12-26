extends RefCounted
## O que muda na volta depende da porta. A sombra olha, o tempo volta ou a sala escuta.
var game
var wing
var active=false
var elapsed=0.
var reaction=0.
var looped=false
var ahead=false

func setup(g):game=g

func reset():
	active=false
	elapsed=0.
	reaction=0.
	looped=false
	ahead=false
	game.room.mother.position.x=218.
	game.player.fear=0

func wake(id,origin):
	wing=id
	active=true
	var a=game.ai
	a.actor.position=Vector3(origin+54,0,-.83)
	a.look=-1
	a.actor.rotation.y=PI
	a.switch(a.State.SUSPICIOUS)
	game.acting.play("Mother","beckon")
	game.lights.reveal=1.27
	game.cam.impact=.08

func tick(dt,origin):
	if not active:return
	var p=game.player
	var rel=p.position.x-origin
	var ai=game.ai
	var m=ai.actor
	elapsed+=dt
	ai.elapsed+=dt
	var speed=0.
	var gap=m.position.x-p.position.x
	if gap<0 and not ahead:ai.look=1
	if elapsed<3.9:
		ai.pose(dt,0)
		return
	if wing==0:
		# A criatura só avança fora do olhar da criança.
		speed=0. if p.face==1 else (4.45 if gap>3.1 else 2.35)
		if p.face==1 and gap<8:
			m.position.x=move_toward(m.position.x,p.position.x+7,dt*1.8)
			ai.state=ai.State.LISTEN
		else:ai.state=ai.State.CHASE
	elif wing==1:
		if not looped and rel<17.:
			looped=true
			game.cue("tick",p.position)
			game.atrium.travel(1,origin+31.7)
			m.position.x=origin+39.
			return
		speed=3.03 if gap>4. else 1.47
		ai.state=ai.State.INVESTIGATE
	else:
		if rel<18. and not ahead:
			ahead=true
			m.position.x=origin+6.
			m.rotation.y=0.
			ai.look=1
			ai.state=ai.State.LISTEN
			game.cue("knock",m.position)
			game.acting.play('Mother','fold',1.24)
		if ahead:
			var heard=not p.crouch and absf(p.velocity.x)>.3 and rel<13. and rel>2.
			reaction=clampf(reaction+(dt if heard else -dt*1.4),0.,.84)
			if reaction>.07:game.cam.impact=.023
			if heard and reaction<dt*1.5:game.cue("metal",p.position)
			if reaction>=.81:
				ai.state=ai.State.CAPTURE
				game.capture()
				return
		else:speed=2.3
	p.fear=clampf(1.-absf(m.position.x-p.position.x)/10.+reaction,0.,1.)
	if not ahead:
		m.position.x-=speed*dt
		if m.position.x-p.position.x<.92 and rel>2.:
			ai.state=ai.State.CAPTURE
			game.capture()
			return
	ai.pose(dt,speed)
