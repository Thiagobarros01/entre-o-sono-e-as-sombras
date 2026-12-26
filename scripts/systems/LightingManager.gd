extends Node3D
var lamps=[]
var t=0.0
var env=Environment.new()
var moon=DirectionalLight3D.new()
var lite=false
func point(x,y,z,color,e,r,shadows=false):
	var l=OmniLight3D.new()
	add_child(l)
	l.position=Vector3(x,y,z)
	l.light_energy=e
	l.light_color=Color(color)
	l.omni_range=r
	l.omni_attenuation=1.06
	l.shadow_enabled=shadows
	lamps.append([l,e,shadows])
func _ready():
	var world=WorldEnvironment.new()
	add_child(world)
	world.environment=env
	env.background_mode=Environment.BG_COLOR
	env.background_color=Color("091423")
	env.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color=Color("93b0cc")
	env.ambient_light_energy=.32
	env.tonemap_mode=Environment.TONE_MAPPER_ACES
	env.tonemap_exposure=1.06
	env.glow_enabled=true
	env.glow_intensity=.29
	env.fog_enabled=true
	env.fog_density=.009
	env.fog_light_color=Color("416079")
	env.fog_light_energy=.19
	add_child(moon)
	moon.rotation_degrees=Vector3(-44,-149,0)
	moon.light_color=Color("94bfe0")
	moon.light_energy=.34
	for x in [-1,10,27,40,53]:
		point(x,3.21,-1.27,"83cbff",2.34,5.7,true)
	for x in [3,13,22,34,46,57]:
		point(x,3.18,-.33,"ffad5d",2.12,5,true)
	for x in [1,16,25,37,49,55]:
		point(x,1.6,1.62,"7eacbc",.81,4)
	point(58,-.54,-2.6,"669da9",6,8)
	point(64,-3,-3.9,"ff934c",4,7)
	point(-2.78,1.42,-.2,"ffcf97",.51,1.92)
	point(52,1.21,.68,"ffce89",.52,1.65)
	for x in [-1,10,27,40,52.05]:
		motes(x,true)
		motes(x,false)
func motes(x,rain):
	var p=GPUParticles3D.new()
	add_child(p)
	p.position=Vector3(x,3.38,-1.63 if rain else 0)
	p.amount=185 if rain else 88
	p.lifetime=.71 if rain else 5
	p.preprocess=p.lifetime
	var mat=ParticleProcessMaterial.new()
	mat.emission_shape=ParticleProcessMaterial.EMISSION_SHAPE_BOX
	mat.emission_box_extents=Vector3(1.45,1.87,.02) if rain else Vector3(4,2.6,1.7)
	mat.gravity=Vector3(.33,-3.4,0) if rain else Vector3(.09,-.081,.033)
	p.process_material=mat
	var quad=QuadMesh.new()
	quad.size=Vector2(.009,.18) if rain else Vector2(.013,.013)
	var m=StandardMaterial3D.new()
	m.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
	m.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
	m.albedo_color=Color(.82,.98,1,.39)
	quad.material=m
	p.draw_pass_1=quad
func _process(dt):
	t+=dt
	var x=get_viewport().get_camera_3d().position.x
	moon.light_energy=.14+1.3*pow(maxf(0,cos(t*.68+3)),180)
	for row in lamps:
		var l=row[0]
		var d=absf(l.position.x-x)
		l.visible=d<12
		l.shadow_enabled=row[2] and not lite and d<6.8
		l.light_energy=row[1]*(1+.038*sin(12*t+l.position.x))
