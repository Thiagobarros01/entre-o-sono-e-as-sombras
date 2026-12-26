extends RefCounted
var game
var decor
var age=0.
var phase=0
var next_tick=0.
var start=Vector3.ZERO
var complete=false

func setup(g,d):
	game=g
	decor=d

func reset():
	age=0
	next_tick=2.46
	phase=0
	complete=false
	decor.rabbit.position=Vector3(195,.66,-.53)
	decor.rabbit.rotation=Vector3(0,-.36,0)
	decor.rabbit.scale=Vector3.ONE*1.17
	decor.final_shadow.scale.y=1.81
	game.player.hug=0.
	game.cam.closeup=0.

func tick(dt):
	var p=game.player
	if phase==0:
		var nearby=absf(p.position.x-195)<1.35
		decor.bedside.light_energy=(.67+.26*sin(decor.seconds*3.1)) if nearby else .22
		if nearby and p.is_on_floor() and absf(p.velocity.x)<.15:
			p.face=1 if p.position.x<195 else -1
			p.reach=.31
		if not nearby or not p.is_on_floor() or not Input.is_action_just_pressed("use"):return
		phase=1
		p.frozen=true
		p.face=1
		p.velocity=Vector3.ZERO
		start=p.position
		game.cue("creak",decor.rabbit.position)
	age+=dt
	p.position.x=lerpf(start.x,194.74,smoothstep(0,.84,age))
	p.hug=smoothstep(.63,1.87,age)
	var doll=decor.rabbit
	doll.position=Vector3(195,.66,-.53).lerp(Vector3(195.086,.523,.21),p.hug)
	doll.rotation.z=.14*p.hug
	doll.scale=Vector3.ONE*lerpf(1.17,.82,p.hug)
	game.cam.closeup=smoothstep(.12,2.17,age)*(1-smoothstep(2.7,4.63,age))
	if phase==1 and age>2.22:
		phase=2
		game.cue("metal",Vector3(199,3,0))
		game.lights.reveal=1.3
	if phase==2 and age>4.22:
		phase=3
		game.cue("voice",Vector3(193,2,-1))
		game.cam.impact=.059
	if age>next_tick:
		next_tick+=lerpf(.24,.96,smoothstep(2.5,6.,age))
		game.cue("tick",Vector3(199,3.48,-.88))
	decor.bedside.light_energy=2.6*smoothstep(4.7,6.4,age)
	for i in decor.hands.size():
		decor.hands[i].rotation.z=-TAU*(i+1.25)*smoothstep(2.22,6.27,age)
	var other=decor.final_shadow
	other.scale.y=1.81+1.26*smoothstep(3.42,4.75,age)-1.26*smoothstep(5.13,6.3,age)
	other.get_node("Body/ArmL").rotation.z=2.32*smoothstep(3.69,4.9,age)*(1.-smoothstep(5.29,6.37,age))
	p.fear=smoothstep(4,5.12,age)*(1.-smoothstep(5.21,6.42,age))
	game.fx.material.set_shader_parameter("fade",smoothstep(6.45,8.34,age))
	if age>8.62 and not complete:
		complete=true
		if not game.testing:
			game.save.write("chapter_one_finished",true)
			game.restart(9)
			game.mark(9)
