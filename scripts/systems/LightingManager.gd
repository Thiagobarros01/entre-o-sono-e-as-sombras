extends Node3D
var lamps=[]
var t=0.0
var env=Environment.new()
var moon=DirectionalLight3D.new()
var reveal=0.0
var flash=0.0
var lite=false:
	set(value):
		lite=value
		env.ssao_enabled=not value
		env.volumetric_fog_enabled=not value
		env.glow_enabled=not value
		if is_inside_tree():get_viewport().msaa_3d=Viewport.MSAA_DISABLED if value else Viewport.MSAA_4X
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
	env.glow_intensity=.51
	env.ssao_radius=.76
	env.ssao_intensity=2.1
	env.ssao_detail=.8
	env.volumetric_fog_density=.019
	env.volumetric_fog_albedo=Color("739996")
	env.volumetric_fog_length=25
	env.volumetric_fog_ambient_inject=.12
	env.volumetric_fog_anisotropy=.49
	lite=lite
	env.fog_enabled=true
	env.fog_density=.009
	env.fog_light_color=Color("416079")
	env.fog_light_energy=.19
	add_child(moon)
	moon.rotation_degrees=Vector3(-44,-149,0)
	moon.light_color=Color("94bfe0")
	moon.light_energy=.34
	for x in [-1,10,27,40,52.05]:
		point(x,3.21,-1.27,"8ed6ff",2.52,5.7,true)
		var shaft=SpotLight3D.new()
		add_child(shaft)
		shaft.position=Vector3(x-.55,4.88,-1.36)
		shaft.look_at(Vector3(x+1.15,0,.87))
		shaft.light_color=Color("a7deff")
		shaft.spot_range=8
		shaft.spot_angle=24
		shaft.spot_angle_attenuation=.98
		shaft.light_volumetric_fog_energy=3.2
		lamps.append([shaft,4.25,true])
	for x in [3,13,22,34.6,45]:
		point(x,5.18 if x==22 else 3.18,-.33,"ffad5d",2.12,5,true)
	for x in [1,16,25,37,49,55]:
		point(x,1.6,1.62,"7eacbc",.81,4)
	point(57,1.62,-2.73,"ffa55c",3.5,7,true)
	point(62,1.62,-2.73,"ff8649",3.5,7)
	point(58,-4.7,-4.8,"77cfde",12,10)
	point(54,-2.4,-6,"6d96d4",7,9)
	point(19.6,4.34,1.24,"ffb875",1.65,3.3)
	point(21.58,2.24,-.58,"eba061",.97,2.7)
	point(25,4.31,.79,"b1d3e0",1.6,4)
	point(7.3,3.89,.25,"ad744b",1.32,4)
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
	reveal=maxf(0,reveal-dt)
	var cycle=fposmod(t+5.6,TAU/.68)
	var pulse=cycle if reveal<=0 else 1.3-reveal
	flash=exp(-pulse*8)+.64*exp(-absf(pulse-.237)*22)
	moon.light_energy=.12+1.61*flash
	get_parent().room.dressing.glass.set_shader_parameter("flash",flash)
	for row in lamps:
		var l=row[0]
		var d=absf(l.position.x-x)
		l.visible=d<12
		l.shadow_enabled=row[2] and not lite and d<7.8
		var power=1.0+.034*sin(11*t+l.position.x)
		if l.light_color.b>l.light_color.r:
			power+=flash*1.29
		elif l.position.x>18 and l.position.x<47:
			var gap=get_parent().room.mother.position.x-l.position.x
			power*=.09+.91*smoothstep(.24,2.7,absf(gap))
			if absf(gap)<2.4:power*=.78+.22*sin(t*29)
		l.light_energy=row[1]*power*(1.0-smoothstep(8,12,d))
