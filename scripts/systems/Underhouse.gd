extends Node3D

const SleeperArt = preload("res://scripts/systems/Sleepers.gd")
var game
var clock := 0.0
var level := 0.0
var safe := false
var exiting := false
var exit_time := 0.0
var exit_door: MeshInstance3D
var exit_origin := Vector3.ZERO
var water: MeshInstance3D
var water_material: ShaderMaterial
var valve: Node3D
var valve_turns := 0.0
var creature: Node3D
var background_sleepers: Array[Node3D] = []
var eyes: Array[OmniLight3D] = []
var platforms: Array[StaticBody3D] = []
var hatch: StaticBody3D
var amber: OmniLight3D
var green: OmniLight3D
var settled := false
var first_splash := false
var noise := 0.0

func mat(color: String, texture := "concrete", rough := .83) -> StandardMaterial3D:
	var result := StandardMaterial3D.new()
	result.albedo_color = Color(color)
	result.albedo_texture = load("res://assets/textures/"+texture+".png")
	result.normal_enabled = true
	result.normal_texture = load("res://assets/textures/"+texture+"_n.png")
	result.normal_scale = .45
	result.uv1_triplanar = true
	result.uv1_scale = Vector3.ONE*.67
	result.roughness = rough
	return result

func cube(parent: Node3D, at: Vector3, size: Vector3, surface: Material) -> MeshInstance3D:
	var result := MeshInstance3D.new()
	var mesh := BoxMesh.new()
	mesh.size = size
	result.mesh = mesh
	result.material_override = surface
	parent.add_child(result)
	result.position = at
	return result

func rope(parent: Node3D, points: Array[Vector3], radius: float, surface: Material) -> void:
	for i in range(points.size()-1):
		var delta := points[i+1]-points[i]
		var mesh := CylinderMesh.new()
		mesh.top_radius = radius*.78
		mesh.bottom_radius = radius
		mesh.height = delta.length()
		mesh.radial_segments = 9
		var item := MeshInstance3D.new()
		item.mesh = mesh
		item.material_override = surface
		parent.add_child(item)
		item.position = (points[i]+points[i+1])*.5
		item.quaternion = Quaternion(Vector3.UP,delta.normalized())

func build() -> void:
	var stone := mat("454c48")
	var wet_stone := mat("263c3b","wet",.38)
	var root_mat := mat("302b25","wood")
	var bone := mat("68706a","concrete",.53)
	var rust := mat("583d2a","rust",.54)
	var cloth := mat("343c3b","fabric")
	game.solid(Vector3(914,-.27,0),Vector3(90,.54,5.2))
	cube(self,Vector3(913,-.29,0),Vector3(88,.54,5.2),wet_stone)
	for x in range(872,958,3):
		cube(self,Vector3(x,-.02,.67),Vector3(2.86,.03,.34),stone)
	game.solid(Vector3(869,2,0),Vector3(.3,5,5))
	for x in range(875,959,7):
		cube(self,Vector3(x,4.43,-2.85),Vector3(6.6,.46,1.1),stone)
		cube(self,Vector3(x,4.1,-3.24),Vector3(5.7,.11,.17),wet_stone)
	for x in [876,892,910,929,947,957]:
		cube(self,Vector3(x,2.03,-4.0),Vector3(5.7,8.8,.72),stone)
		cube(self,Vector3(x,2.05,-3.55),Vector3(4.2,7.6,.12),wet_stone)
		for side in [-1,1]:
			var px: float = x+side*1.95
			rope(self,[Vector3(px,4.2,-3.30),Vector3(px+side*.28,3.0,-3.30),Vector3(px-side*.18,1.8,-3.30),Vector3(px+side*.4,.05,-3.30)],.10,root_mat)
	for x in [880,887,899,906,923,938,951]:
		rope(self,[Vector3(x,4.15,-2.9),Vector3(x+.23,3.0,-2.95),Vector3(x-.31,2.3,-2.8),Vector3(x+.16,1.3,-2.5)],.12 if x%2==0 else .065,root_mat)
	for x in [880,887,899,906,923,938,951]:
		var span := cube(self,Vector3(x,.04,-.92),Vector3(2.8,.18,1.45),wet_stone)
		span.rotation.z = .025*sin(x)
	for i in range(11):
		var x := 878.0+i*7.2
		var stal := MeshInstance3D.new()
		var cone := CylinderMesh.new()
		cone.top_radius = .02
		cone.bottom_radius = .23 if i%3==0 else .12
		cone.height = 1.18+(i%4)*.35
		stal.mesh = cone
		stal.material_override = bone if i%2==0 else root_mat
		add_child(stal)
		stal.position = Vector3(x,3.58,-1.58)
		stal.rotation.z = .17*sin(i*2.3)
	water = MeshInstance3D.new()
	var plane := PlaneMesh.new()
	plane.size = Vector2(90,8.6)
	water.mesh = plane
	add_child(water)
	water.position = Vector3(913,.18,-.05)
	water_material = ShaderMaterial.new()
	water_material.shader = preload("res://shaders/undertow.gdshader")
	water.material_override = water_material
	water.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	for x in [883,901,923,942,953]:
		var lamp := OmniLight3D.new()
		add_child(lamp)
		lamp.position = Vector3(x,3.22,.3)
		lamp.light_color = Color("91b9af") if x!=923 else Color("d89b68")
		lamp.light_energy = 2.25
		lamp.omni_range = 6.8
		lamp.light_volumetric_fog_energy = 1.25
	valve = Node3D.new()
	add_child(valve)
	valve.position = Vector3(910.5,1.18,1.01)
	var dial := TorusMesh.new()
	dial.inner_radius = .39
	dial.outer_radius = .49
	dial.rings = 32
	dial.ring_segments = 12
	var rim := MeshInstance3D.new()
	rim.mesh = dial
	rim.material_override = rust
	valve.add_child(rim)
	for spoke in range(5):
		var bar := cube(valve,Vector3.ZERO,Vector3(.075,.91,.12),bone)
		bar.rotation.z = spoke*TAU/5.0
	var hub := MeshInstance3D.new()
	var sphere := SphereMesh.new()
	sphere.radius = .14
	sphere.height = .28
	hub.mesh = sphere
	hub.material_override = rust
	valve.add_child(hub)
	amber = OmniLight3D.new()
	add_child(amber)
	amber.position=Vector3(910.5,1.4,1.75)
	amber.omni_range=4
	amber.light_color=Color("dd8453")
	amber.light_energy=1.8
	green = OmniLight3D.new()
	add_child(green)
	green.position=Vector3(911.2,2.35,1.67)
	green.omni_range=4.8
	green.light_color=Color("88dca4")
	green.light_energy=.8
	hatch = game.solid(Vector3(920,2.05,0),Vector3(.34,4.1,3.9))
	for z in range(6):
		cube(hatch,Vector3(0,0,-1.63+z*.65),Vector3(.19,3.93,.095),rust)
	for y in [-1.88,0,1.89]:
		cube(hatch,Vector3(0,y,0),Vector3(.21,.13,3.78),bone)
	for i in range(3):
		var width := 13.2 if i==0 else 10.0
		var x: float = [922.0,932.0,942.0][i]
		var floating: StaticBody3D = game.solid(Vector3(x,.42,-.12),Vector3(width,.32,2.5))
		cube(floating,Vector3.ZERO,Vector3(width,.32,2.5),mat("554b39","wood"))
		platforms.append(floating)
	var sculptor := SleeperArt.new()
	creature = build_sleeper(sculptor, 0)
	creature.position = Vector3(927,.18,-1.85)
	for side in [-1,1]:
		var eye := OmniLight3D.new()
		creature.add_child(eye)
		eye.position = Vector3(side*.35,2.47,.95)
		eye.omni_range = 2.8
		eye.light_color = Color("b6d4ad")
		eyes.append(eye)
	for i in range(2):
		var sleeper := build_sleeper(sculptor, i+1)
		sleeper.position = Vector3(936.0+i*12.0,.12 if i==0 else .47,-2.7)
		sleeper.scale = Vector3.ONE * (1.08 if i==0 else .91)
		sleeper.rotation.y = -.36 if i==0 else .41
		background_sleepers.append(sleeper)
	sculptor.free()
	var grate_lamp:=OmniLight3D.new()
	add_child(grate_lamp)
	grate_lamp.position=Vector3(920,3.0,1.0)
	grate_lamp.light_color=Color("d7a375")
	grate_lamp.light_energy=2.2
	grate_lamp.omni_range=6
	var pit_light:=SpotLight3D.new()
	add_child(pit_light)
	pit_light.position=Vector3(956,3.45,-1)
	pit_light.look_at(Vector3(956,-2,-3))
	pit_light.spot_range=11
	pit_light.spot_angle=39
	pit_light.light_color=Color("8bd3ad")
	pit_light.light_energy=3.5
	pit_light.light_volumetric_fog_energy=2.0
	var wake_light:=SpotLight3D.new()
	add_child(wake_light)
	wake_light.position=Vector3(917,4.2,2.1)
	wake_light.look_at(Vector3(918,.4,-2.4))
	wake_light.spot_range=10
	wake_light.spot_angle=51
	wake_light.light_color=Color("91c5bd")
	wake_light.light_energy=4.2
	wake_light.light_volumetric_fog_energy=1.8
	var sleeper_light:=SpotLight3D.new()
	add_child(sleeper_light)
	sleeper_light.position=Vector3(925,5.0,2.25)
	sleeper_light.look_at(Vector3(927,2.42,-1.85))
	sleeper_light.spot_range=11
	sleeper_light.spot_angle=48
	sleeper_light.light_color=Color("b5c4aa")
	sleeper_light.light_energy=6.0
	sleeper_light.light_volumetric_fog_energy=2.4
	for rib_x in [936.0,944.0,952.0]:
		rope(self,[Vector3(rib_x-2.0,.04,-4.55),Vector3(rib_x-1.1,1.25,-4.55),Vector3(rib_x-.42,2.5,-4.55),Vector3(rib_x,3.2,-4.45),Vector3(rib_x+.42,2.5,-4.55),Vector3(rib_x+1.1,1.25,-4.55),Vector3(rib_x+2.0,.04,-4.55)],.105,bone)
	build_memories(stone, root_mat, rust, cloth)
	reset(15)

func build_sleeper(sculptor: Node3D, variant: int) -> Node3D:
	var figure := Node3D.new()
	add_child(figure)
	var linen := ShaderMaterial.new()
	linen.shader = SleeperArt.LINEN_SHADER
	linen.set_shader_parameter("dye",[Color("4d582f"),Color("423f48"),Color("5c4f36")][variant])
	linen.set_shader_parameter("stain_offset",float(variant)*.35)
	var skin: Material = sculptor.skin_for(variant,false)
	var torso: MeshInstance3D = sculptor.shape(figure,sculptor.sculpt(1,variant),Vector3.ZERO,linen)
	torso.scale = Vector3(1.05,.85,1.0)
	torso.rotation.z = [.15,-.45,.31][variant]
	var head: MeshInstance3D = sculptor.shape(figure,sculptor.sculpt(0,variant),
		[Vector3(-.38,2.43,.66),Vector3(.66,2.11,.68),Vector3(-.74,2.32,.58)][variant],
		sculptor.skin_for(variant,true))
	head.scale = Vector3.ONE*.72
	head.rotation = Vector3(.16,[.15,-.31,.53][variant],[.16,-.35,.29][variant])
	for side in [-1,1]:
		var arm: MeshInstance3D = sculptor.shape(figure,sculptor.sculpt(2,variant),
			Vector3(side*1.08,1.28+side*.11,.54),skin)
		arm.rotation = Vector3(-.63,side*.13,side*[.48,.81,.32][variant])
		var hand := SleeperArt.HAND.new()
		arm.add_child(hand)
		hand.position = sculptor.model_point(Vector3.DOWN,2,variant)+Vector3(0,.13,.08)
		hand.scale = Vector3.ONE*1.42
		hand.build(side,skin,sculptor.nail)
	return figure


func build_memories(stone: Material, roots: Material, rust: Material, cloth: Material) -> void:
	var enamel := mat("a69777", "concrete", .52)
	var paint := mat("745044", "toy", .74)
	# Warm light isolates the empty bed on a ledge above even the raised water.
	var bed := Node3D.new()
	add_child(bed)
	bed.position = Vector3(884, 1.78, -1.75)
	cube(bed, Vector3(0,-.26,0), Vector3(3.65,.5,1.65), stone)
	cube(bed, Vector3(0,.27,0), Vector3(2.25,.24,.91), enamel)
	cube(bed, Vector3(-.67,.43,0), Vector3(.55,.14,.73), enamel)
	cube(bed, Vector3(.36,.41,0), Vector3(1.24,.095,.88), cloth).rotation.y = -.12
	for side in [-1,1]:
		for z in [-.5,.5]:
			cube(bed, Vector3(side*1.16,.42,z), Vector3(.075,.88,.075), rust)
		cube(bed, Vector3(side*1.16,.85,0), Vector3(.075,.072,1.07), enamel)
		for z in [-.36,-.18,0,.18,.36]:
			cube(bed, Vector3(side*1.16,.63,z), Vector3(.043,.43,.043), rust)
	var memory_light := OmniLight3D.new()
	bed.add_child(memory_light)
	memory_light.position = Vector3(.1,1.36,1.4)
	memory_light.light_color = Color("ffd4a0")
	memory_light.light_energy = 2.5
	memory_light.omni_range = 5.8
	for i in range(5):
		var block := cube(self,Vector3(886.0+i*.39,.18,-.76+sin(i*1.7)*.24),
			Vector3(.22,.25,.21), paint if i%2==0 else enamel)
		block.rotation = Vector3(.23*i,.91*i,.14*i)
	var panel := cube(self,Vector3(898,2.3,-2.9),Vector3(3,4.6,.28),stone)
	for i in range(5):
		var size := .14 if i<3 else .48
		var palm := Vector3(-1+i*.51,-.9+i*.39,.151)
		cube(panel,palm,Vector3(size,size,.012),paint).rotation.z = -.24
		for finger in range(5):
			var joint := palm + Vector3((finger-2)*size*.255,size*.60,.007)
			cube(panel,joint,Vector3(size*.13,size*(.44-abs(finger-2)*.06),.011),paint).rotation.z = (2-finger)*.16
	for i in range(3):
		var hook_x := 902.0+i*.45
		rope(self,[Vector3(hook_x,4.4,-2.2),Vector3(hook_x-.38,3.26,-1.96),
			Vector3(hook_x+.24,2.65,-1.95)],.061,roots)
		var rim := MeshInstance3D.new()
		var plate := CylinderMesh.new()
		plate.top_radius = .22
		plate.bottom_radius = .16
		plate.height = .053
		rim.mesh = plate
		rim.material_override = enamel
		add_child(rim)
		rim.position = Vector3(hook_x+.20,2.73,-1.89)
		rim.rotation = Vector3(1.28,.06+i*.31,.32)
	# Piers behind the walking lane break line of sight when crouching.
	for x in [916.0, 919.1]:
		cube(self,Vector3(x,.49,-.61),Vector3(1.18,.98,.76),stone)
		cube(self,Vector3(x,.99,-.66),Vector3(1.32,.12,.84),rust)
	# A lit doorway frames the exit while the control remains with the player.
	for side in [-1,1]:
		cube(self,Vector3(955+side*1.06,1.57,-.60),Vector3(.36,3.14,.86),stone)
	cube(self,Vector3(955,3.18,-.60),Vector3(2.48,.38,.92),rust)
	exit_door=cube(self,Vector3(955,1.48,-1.35),Vector3(1.7,2.95,.24),roots)

func sync_platforms() -> void:
	for i in range(platforms.size()):
		platforms[i].collision_layer=1 if safe and i>0 else 0
		platforms[i].collision_mask=1 if safe and i>0 else 0
	var fill := clampf(level/.46,0.0,1.0)
	for i in range(platforms.size()):
		platforms[i].position.y=.42+fill*(1.72-.5*i)

func reset(cp: int) -> void:
	clock=0
	level=.46 if cp>=16 else 0.0
	safe=cp>=16
	exiting=false
	exit_time=0
	exit_door.position.y=1.48
	valve_turns=1.45 if safe else 0.0
	valve.rotation.z=valve_turns*TAU
	creature.visible=cp>=15
	for sleeper in background_sleepers:sleeper.visible=cp>=15
	creature.position=Vector3(927,.18,-1.85)
	sync_platforms()
	hatch.position.y=5.6 if safe else 2.05
	water.position.y=.18+level*2.7
	water_material.set_shader_parameter("level",level)
	for eye in eyes:eye.light_energy=.28
	settled=false
	first_splash=false
	noise=0

func tick(delta: float) -> void:
	clock+=delta
	water_material.set_shader_parameter("clock",clock)
	game.fill.omni_range=4.4
	game.fill.light_energy=1.65
	game.fill.light_color=Color("b7d8d2")
	var p=game.player
	var x: float=p.position.x
	if exiting:
		exit_time+=delta
		exit_door.position.y=1.48+3.1*smoothstep(0.0,1.15,exit_time)
		var approach := smoothstep(.35,1.25,exit_time)
		var across := smoothstep(1.25,3.35,exit_time)
		p.position=exit_origin.lerp(Vector3(955,exit_origin.y,-.42),approach)
		p.position.x=lerpf(p.position.x,962.0,across)
		p.position.z=lerpf(p.position.z,0.0,across)
		if exit_time>3.35:
			exiting=false
			if not game.testing:
				game.save.write("chapter_four_finished",true)
			game.nursery.enter()
		return
	if x>909 and x<913 and not safe:
		if Input.is_action_pressed("use") and p.is_on_floor():
			p.grabbed=true
			valve_turns+=delta*.5
			valve.rotation.z=valve_turns*TAU
			p.pose(delta,1)
			if int(valve_turns*8)>int((valve_turns-delta*.5)*8):game.cue("metal",valve.global_position)
			level=minf(.46,valve_turns*.46)
			sync_platforms()
			water.position.y=.18+level*2.7
			water_material.set_shader_parameter("level",level)
			if level>=.19 and not first_splash:
				first_splash=true
				game.cue("heavy",Vector3(943,.1,-2))
				game.cam.impact=.13
			if level>=.45:
				p.grabbed=false
				p.reach=0
				safe=true
			for i in range(1,platforms.size()):
				platforms[i].collision_layer=1
				platforms[i].collision_mask=1
		else:
			if p.grabbed:
				p.grabbed=false
				p.velocity=Vector3.ZERO
			valve_turns=maxf(0,valve_turns-delta*.018)
			valve.rotation.z=valve_turns*TAU
		amber.light_energy=1.6+valve_turns*.7
		green.light_energy=.5+level*3.6
	elif not safe:
		valve_turns=maxf(0,valve_turns-delta*.012)
		valve.rotation.z=valve_turns*TAU
	if safe and x>916.8 and x<924:
		hatch.position.y=move_toward(hatch.position.y,5.6,delta*3.2)
		if not settled:
			p.frozen=true
			p.velocity.y=1.35
			if p.position.y>=2.705:
				p.position.y=2.72
				p.velocity.y=0
				p.frozen=false
				p.grabbed=false
				platforms[0].collision_layer=1
				platforms[0].collision_mask=1
				settled=true
				game.mark(16)
	var sheltered: bool = p.crouch and (absf(x-916.0)<.8 or absf(x-919.1)<.8)
	var previous_noise := noise
	var disturbing: bool = p.is_on_floor() and not p.crouch and (
		(x>915.5 and x<922 and not safe and (absf(p.velocity.x)>1 or Input.is_action_pressed("right"))) or
		(x>890 and x<922 and absf(p.velocity.x)>4.1))
	noise=move_toward(noise,1.0 if disturbing else 0.0,delta*(1.45 if disturbing else (1.35 if sheltered else .64)))
	if previous_noise<.38 and noise>=.38:
		game.cue("creak",creature.global_position)
		game.cam.impact=.06
	creature.position.y=.18+sin(clock*1.05)*.055
	creature.rotation.z=sin(clock*.63)*.035-.14*noise
	if noise>.36 and x>903 and x<923 and not safe:
		creature.position.x=move_toward(creature.position.x,maxf(x-3.4,913),delta*(.10+noise*4.2))
	for eye in eyes:eye.light_energy=.28+noise*1.25
	for i in range(background_sleepers.size()):
		background_sleepers[i].position.y=[.12,.47][i]+sin(clock*(.83+i*.13)+i)*.07
	p.fear=move_toward(p.fear,noise*.84,delta*.75)
	water_material.set_shader_parameter("disturbance",noise)
	water_material.set_shader_parameter("source_x",x)
	if not safe and x>915.5 and noise>.88 and absf(creature.position.x-x)<3.8 and not sheltered and not p.crouch:
		game.capture()
		return
	if safe and x>953 and x<957 and Input.is_action_pressed("use"):
		exiting=true
		exit_origin=p.position
		p.frozen=true
		exit_time=.01
		game.cue("creak",p.position)
