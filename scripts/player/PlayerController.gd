extends CharacterBody3D
var model
var crouch=false
var hidden=false
var grabbed=false
var frozen=false
var face=1
var grace=0.0
var buffered=0.0
var landing=0.0
var step=0.0
var time=0.0
var fear=0.0
var reach=0.0
var dying=false
var hug=0.0
var waking=0.0
var climb=0.0
var climb_from=Vector3.ZERO
var conceal=0.0
signal foot(power)

func _ready():
	model=$Child
	$Shape.shape=$Shape.shape.duplicate()

func _physics_process(dt):
	time+=dt
	# A subida começa somente sobre o baú, junto à borda alta.
	if not frozen and not hidden and position.x>15.21 and position.x<15.54 and absf(position.y-.82)<.05 and Input.is_action_just_pressed("use"):
		climb=.64
		climb_from=position
	if climb>0:
		climb=maxf(0,climb-dt)
		velocity=Vector3.ZERO
		position=climb_from.lerp(Vector3(16.05,1.65,0),smoothstep(.32,.64,.64-climb))
		position.y=.82+.84*smoothstep(.0,.32,.64-climb)
		reach=.25
		pose(dt,0)
		return
	if waking>0:
		velocity=Vector3.ZERO
		position=Vector3(-2,.01+.64*smoothstep(.0,.39,waking),-.63*smoothstep(.0,.56,waking))
		pose(dt,0)
		return
	var axis=Input.get_axis("left","right") if not (hidden or frozen) else 0.0
	var x=position.x
	var tunnel=false
	for anchor in [350.,488.4,514.]:
		if absf(x-anchor)<1.58:tunnel=true
	crouch=tunnel or hidden or Input.is_action_pressed("duck") or (x>47.46 and x<50.54) or (x>185.46 and x<188.54)
	var h=0.59 if crouch else 1.22
	$Shape.shape.height=h
	$Shape.position.y=h*.5
	var sprint=Input.is_action_pressed("run")
	var speed=1.4 if grabbed else (1.55 if crouch else (5.9 if sprint else 3.05))
	if axis and not grabbed: face=sign(axis)
	velocity.x=move_toward(velocity.x,axis*speed,dt*24)
	var depth=Input.get_axis("up","down") if x<4 and not frozen else 0.0
	velocity.z=depth*2 if x<4 and not hidden else clampf(-position.z*8,-3,3)
	position.z=clampf(position.z,-.55,.72)
	grace=.105 if is_on_floor() else grace-dt
	buffered=.14 if Input.is_action_just_pressed("jump") else buffered-dt
	if buffered>0 and grace>0 and not (crouch or grabbed or frozen):
		velocity.y=6.55
		grace=0
		buffered=0
	velocity.y-=19*dt
	var vy=velocity.y
	move_and_slide()
	if is_on_floor() and vy < -3:
		landing=.17
		foot.emit(6)
	landing=maxf(0,landing-dt)
	var moving=Vector2(velocity.x,velocity.z).length()
	var prev=step
	# O som coincide com o início do apoio, não com o joelho no alto.
	if is_on_floor():step+=moving*dt*lerpf(7.55,4.36,smoothstep(1.5,5.9,moving))
	if is_on_floor() and int(prev/PI)!=int(step/PI): foot.emit(1 if crouch else (9 if sprint else 4))
	pose(dt,moving)

var stride=0.0
var look_back=0.0
var gaze=0.0
var airborne=0.0
var turn=0.0
var previous_speed=0.0
var lean=0.0

func pose(dt,moving):
	var air=not is_on_floor() and waking<=0 and climb<=0
	stride=lerpf(stride,minf(1,moving/2),1-exp(-dt*18))
	var amount=stride
	var running=smoothstep(3,5.9,moving)
	var wave=cos(step)*amount
	airborne=lerpf(airborne,1.0 if air else 0.0,1-exp(-dt*21))
	var low=1.0 if crouch and not dying else landing*1.75
	waking=maxf(0,waking-dt)
	reach=maxf(0,reach-dt)
	var follow=1-exp(-dt*14)
	var braking=clampf((moving-previous_speed)*.72,-.18,.18)
	previous_speed=moving
	lean=lerpf(lean,braking,follow)
	model.rotation.y=lerp_angle(model.rotation.y,0 if face>0 else PI,follow)
	var body=model.get_node("Body")
	var head=body.get_node("Head")
	var breath=sin(time*(3.3+fear*3))
	var height=.474-.242*low-.02*running-.038*absf(wave)+.008*breath
	height+=running*.028*maxf(0.,-sin(step*2.0))
	var pitch=-.055-.19*amount-.148*running-.985*low-lean
	if air:pitch=-.23+.027*velocity.y
	if crouch and not dying:
		pitch=-1.53+.049*wave
		height=.221+.013*absf(wave)
	if grabbed:pitch=-.39 if face*velocity.x>=0 else .19
	if climb>0:pitch=-.46
	if hug>0:pitch=-.12-.09*hug
	if dying:
		height=.111
		pitch=-1.53
	body.position.y=lerpf(body.position.y,height,1-exp(-dt*21))
	body.rotation.z=lerpf(body.rotation.z,pitch,follow)
	body.rotation.y=lerpf(body.rotation.y,.119*wave if not grabbed else 0.0,follow)
	body.rotation.x=lerpf(body.rotation.x,.062*sin(step)*amount,follow)
	conceal=move_toward(conceal,1.0 if hidden else 0.0,dt*3.1)
	model.position.z=-.96*conceal
	model.visible=conceal<.86
	if waking>0:
		body.position.y=.49-.32*smoothstep(.32,.84,waking)
		body.rotation.z=1.52*smoothstep(.25,.91,waking)
	var glance=1.32*smoothstep(.29,.78,sin(time*2.6)) if fear>.23 and velocity.x>4 else 0.0
	var focus=0.
	if position.x>93 and position.x<105:focus=.47
	if position.x>110 and position.x<126:focus=.24
	if hug>.95 and fear>.1:glance=1.47
	gaze=lerpf(gaze,focus,1-exp(-dt*5))
	turn=lerpf(turn,glance,follow*.65)
	head.rotation.z=lerpf(head.rotation.z,gaze+.06+.69*low+.19*running+.047*breath+fear*.46+reach*.41-hug*.37,follow)
	head.rotation.y=turn+.18*sin(time*2.7)*fear
	var scarf=body.get_node("Scarf")
	scarf.rotation.z=lerpf(scarf.rotation.z,-amount*.67-running*.37+.13*wave+clampf(velocity.y*.077,-.49,.49),follow*.71)
	for s in [-1,1]:
		var side="R" if s>0 else "L"
		var leg=body.get_node("Leg"+side)
		var arm=body.get_node("Arm"+side)
		var knee=leg.get_node("Knee"+side)
		var shoe=knee.get_node("Foot"+side)
		var swing=wave*s
		# Duas hastes de 21,7 cm. O calcanhar sobe na fase de balanço.
		# Apoio linear em relação ao chão e retorno em arco.
		var cycle=fposmod(step+(0. if s>0 else PI),TAU)/TAU
		var stance=lerpf(.426,.305,running)
		var arc=clampf((cycle-stance)/(1.-stance),0.,1.)
		var lift=sin(arc*PI)*amount
		var travel=1.-2.*cycle/stance if cycle<stance else 2.*smoothstep(0.,1.,arc)-1.
		var foot_x=lerpf(.177,.219,running)*travel*amount
		if grabbed and velocity.x*face<0:foot_x=-foot_x
		var foot_y=body.position.y-.059-lift*(.113+.101*running)
		var length=clampf(Vector2(foot_x,foot_y).length(),.11,.434)
		var flex=acos(length/.434)
		var thigh=atan2(foot_x,foot_y)+flex-body.rotation.z
		var calf=-2*flex
		if air:
			var tuck=smoothstep(-5.,4.,velocity.y)
			thigh=lerpf(thigh,.47+.55*tuck+s*(.3+.28*tuck),airborne)
			calf=lerpf(calf,-.52-.75*tuck-s*.19,airborne)
		if climb>0:
			thigh=.88+s*.64
			calf=-1.23-s*.28
		if crouch and not dying:
			thigh=1.39+.51*swing
			calf=-1.52+.3*lift
		if waking>.31 or dying:
			thigh=.08 if dying else 1.5-body.rotation.z
			calf=-.15
		leg.rotation.z=lerpf(leg.rotation.z,thigh,1-exp(-dt*41))
		knee.rotation.z=lerpf(knee.rotation.z,calf,1-exp(-dt*41))
		shoe.rotation.z=-leg.rotation.z-knee.rotation.z-body.rotation.z-.32*lift
		if air or dying or waking>.31:shoe.rotation.z=-.22
		var shoulder=-.13-swing*.76+low*.95
		var elbow=.22+.41*amount+.48*running+.19*fear
		if crouch:
			shoulder=1.05-.57*swing
			elbow=.85+.24*swing
		if air:shoulder=.41+s*.65-velocity.y*.105
		if grabbed or reach>0:
			shoulder=1.32-body.rotation.z+.17*s*sin(reach*7.)
			elbow=.37
		if hug>0:
			shoulder=.96+.61*sin(hug*PI)+s*.11
			elbow=1.29*hug+.18*s
		if climb>0:shoulder=1.62+climb
		if dying:shoulder=.99+s*.48
		arm.rotation.z=lerpf(arm.rotation.z,shoulder,follow)
		var lower=arm.get_node("Elbow"+side)
		lower.rotation.z=lerpf(lower.rotation.z,elbow,follow)
