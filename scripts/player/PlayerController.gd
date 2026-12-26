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
	crouch=hidden or Input.is_action_pressed("duck") or (x>47.46 and x<50.54)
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
	step+=moving*dt*(4.6 if sprint else 6.1)
	if is_on_floor() and int(prev/PI)!=int(step/PI): foot.emit(1 if crouch else (9 if sprint else 4))
	pose(dt,moving)

func pose(dt,moving):
	var air=not is_on_floor()
	var amount=minf(1,moving/2)
	var wave=sin(step)*amount
	var low=1.0 if crouch and not dying else landing*1.75
	waking=maxf(0,waking-dt)
	reach=maxf(0,reach-dt)
	model.rotation.y=lerp_angle(model.rotation.y,0 if face>0 else PI,dt*12)
	var body=model.get_node("Body")
	body.position.y=lerpf(body.position.y,(.12 if dying else .49)-.245*low+.034*abs(wave)+.008*sin(time*3),dt*18)
	body.rotation.z=lerpf(body.rotation.z,(-1.46 if dying else (waking*1.45-.09-amount*.14-low*.91)),dt*13)
	conceal=move_toward(conceal,1.0 if hidden else 0.0,dt*3.1)
	model.position.z=-.96*conceal
	model.visible=conceal<.86
	if waking>0:
		body.position.y=.49-.32*smoothstep(.32,.84,waking)
		body.rotation.z=1.52*smoothstep(.25,.91,waking)
	body.get_node("Head").rotation.z=.07+.42*low+sin(time*2)*.05+fear*.38
	body.get_node("Head").rotation.y=sin(time*3)*fear*.72+(.89 if fear>.34 and velocity.x>4 and sin(time*2)>.59 else 0.0)
	for s in [-1,1]:
		var side="R" if s>0 else "L"
		var leg=body.get_node("Leg"+side)
		var arm=body.get_node("Arm"+side)
		var swing=s*wave*.78
		leg.rotation.z=lerpf(leg.rotation.z,(.6+s*.45 if air else swing+.18+low*1.85),dt*20)
		leg.get_node('Knee'+side).rotation.z=-.22-maxf(0,-s*cos(step))*amount*.82-low*1.4-(.66 if air else 0.0)
		arm.rotation.z=lerpf(arm.rotation.z,2.31 if climb>0 else (1.56 if grabbed or reach>0 else (1.05+s*.48 if air else -.06-swing+low*.98)),dt*16)
		arm.get_node('Elbow'+side).rotation.z=.19+amount*.39+fear*.3
