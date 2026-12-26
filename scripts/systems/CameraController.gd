extends Camera3D
var actor
var ending=0.0
var closeup=0.0
var lens=CameraAttributesPractical.new()
var phase=0.0
var impact=0.0
func _ready():
	attributes=lens
	lens.dof_blur_near_enabled=true
	lens.dof_blur_near_transition=1.4
	lens.dof_blur_far_transition=3.0
	fov=39
	rotation.x=-.147
	position=Vector3(-1,2.96,7.3)
func _process(dt):
	if not actor:return
	if get_parent().checkpoint>=21 and get_parent().final_room.stage==2 and not actor.dying:
		var rise: float=get_parent().final_room.clock
		position=Vector3(1102.5+.24*rise,3.01+.24*rise,7.29+.14*rise)
		rotation=Vector3(-.13,0,0)
		lens.dof_blur_near_enabled=false
		lens.dof_blur_far_enabled=false
		return
	if get_parent().checkpoint==23 and get_parent().final_room.hand_reveal>.04:
		var grip: Vector3=get_parent().final_room.held_hand
		var approach := 1.0-exp(-dt*5.4)
		var target := grip+Vector3(.04,.24,1.94)
		position=position.lerp(target,approach)
		var focus := grip+Vector3(.015,.025,0)
		quaternion=quaternion.slerp(Transform3D(Basis.IDENTITY,position).looking_at(focus,Vector3.UP).basis.get_rotation_quaternion(),approach)
		lens.dof_blur_near_enabled=false
		lens.dof_blur_far_enabled=false
		return
	var x=actor.position.x
	var giant=smoothstep(17,23,x)*(1-smoothstep(44,48,x))
	giant+=smoothstep(141,148,x)*(1-smoothstep(182,186,x))
	if x>235:
		giant=.41
		if get_parent().atrium.watcher.active:giant=.87
	var waking=smoothstep(.0,1.2,actor.waking)
	var terror=actor.fear
	phase+=dt
	var lead=1.02+actor.velocity.x*.16+giant*.55
	lead=lerpf(lead,.22,smoothstep(30.6,33,x)*(1.0-smoothstep(46,49,x)))
	if x>161:lead=lerpf(lead,.36,1-smoothstep(182,188,x))
	if x>235:
		lead=actor.velocity.x*.29
		for center in [279.,337.,419.,501.]:
			if absf(x-center)<6:lead=clampf(center-x,-1.98,1.98)
	if x>750 and x<845:giant=.82
	var sleeping_hall := smoothstep(790.0,797.0,x) * (1.0-smoothstep(823.0,832.0,x))
	lead += .96 * sleeping_hall
	if x>128 and x<139:lead=clampf(134.-x,-1.36,1.36)
	var target=Vector3(maxf(-1.75,x+lead),3.02+giant*1.32,7.45+giant*3.17)
	var mirror_room := smoothstep(756.0,762.0,x)*(1.0-smoothstep(785.0,792.0,x))
	target+=Vector3(.52,.28,.78)*mirror_room
	target += Vector3(0,.19,.48)*sleeping_hall
	var rail_hall := smoothstep(830.0,835.0,x)*(1.0-smoothstep(844.0,850.0,x))
	target += Vector3(.95,-.73,-1.95)*rail_hall
	var caretaker_hall := smoothstep(1004.0,1009.0,x)*(1.0-smoothstep(1018.0,1023.0,x))
	target+=Vector3(.44,.87,1.36)*caretaker_hall
	var vault := smoothstep(1032.0,1038.0,x)*(1.0-smoothstep(1079.0,1086.0,x))
	target+=Vector3(.46,1.02,1.76)*vault
	if x>1091 and x<1110:
		var bed_reveal := smoothstep(1094.,1099.,x)*(1.0-smoothstep(1105.,1110.,x))
		target+=Vector3(.69,1.13,1.22)*bed_reveal
	if x>1131 and x<1190:
		target+=Vector3(-1.37,.26,1.5)
	if x>1193:
		var awake_room := 1.0-smoothstep(1200.0,1206.0,x)
		target+=Vector3(.64,-.70,-2.40)*awake_room
		var mother_room := smoothstep(1206.0,1210.2,x)
		target+=Vector3(.85,.46,1.71)*mother_room
	if x>126 and x<141:target+=Vector3(0,.35,1.7)*smoothstep(126,131,x)*(1-smoothstep(137,141,x))
	if x>190 and actor.hug>.1:
		target+=Vector3(.08,.6,1.28)*(1.0-closeup)
	target-=Vector3(1.22,1.49,3.66)*closeup
	if absf(x-501)<10:
		target+=Vector3(0,.77,1.88)*(1.-smoothstep(4,10,absf(x-501)))
	target+=Vector3(2.28,-1.12,6.2)*ending
	target-=Vector3(1.32,1.12,2.9)*waking
	target.z-=smoothstep(50.4,52,x)*(1-smoothstep(52.8,54,x))*1.24
	target.y-=.38*smoothstep(50.4,52,x)*(1-smoothstep(52.8,54,x))
	target+=Vector3(.043*sin(phase*1.3),.025*sin(phase*1.87),.022*cos(phase))*terror
	impact=move_toward(impact,0,dt*.23)
	v_offset=impact*sin(phase*37)
	if actor.dying:target+=Vector3(-.56,-.23,-1.38)
	var lite=get_parent().lights.lite
	lens.dof_blur_near_enabled=not lite
	lens.dof_blur_far_enabled=not lite and (waking>.05 or actor.hidden or actor.dying or closeup>.35)
	lens.dof_blur_near_distance=position.z-2.92
	lens.dof_blur_far_distance=position.z+.82
	lens.dof_blur_amount=.1+.09*waking
	target.z-=.65 if actor.hidden else 0.0
	position=position.lerp(target,1-exp(-dt*3.8))
	rotation.x=-.147-.137*ending
	rotation.z=.011*sin(phase*.87)*terror+(.012*v_offset if x>1131 and x<1187 else 0.0)
