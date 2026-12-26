extends Camera3D
var actor
var ending=0.0
func _ready():
	fov=39
	rotation.x=-.147
	position=Vector3(-1,2.96,7.3)
func _process(dt):
	if not actor:return
	var x=actor.position.x
	var giant=smoothstep(17,23,x)*(1-smoothstep(44,48,x))
	var lead=1.02+actor.velocity.x*.16+giant*.55
	if x>=32 and x<47.8:lead=-.25
	var target=Vector3(maxf(-1.75,x+lead),3.02+giant*1.32,7.45+giant*3.17)
	target+=Vector3(2,-1.2,6)*ending
	target.z-=.65 if actor.hidden else 0.0
	position=position.lerp(target,1-exp(-dt*3.8))
	rotation.x=-.147-.159*ending
