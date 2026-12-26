extends Node3D

const Art = preload("res://scripts/systems/Sleepers.gd")
const ENTRY := 1030.0
const LOOM := 1056.0
const EXIT := 1087.0

var game
var tower: Node3D
var hanger: Node3D
var faces: Array[MeshInstance3D] = []
var gate: StaticBody3D
var lever: Node3D
var beam: SpotLight3D
var limb: Node3D
var curtains: Array[Node3D] = []
var charge := 0.0
var clock := 0.0
var notice := 0.0
var pursuit := 0.0
var exposed := false
var warned := false
var chasing := false
var finished := false
var ending := 0.0

func slab(at: Vector3, size: Vector3, material: Material) -> MeshInstance3D:
	return game.underhouse.cube(self,at,size,material)

func lamp(at: Vector3, hue: String, energy: float, reach: float) -> OmniLight3D:
	var node := OmniLight3D.new()
	add_child(node)
	node.position=at
	node.light_color=Color(hue)
	node.light_energy=energy
	node.omni_range=reach
	node.light_volumetric_fog_energy=.72
	return node

func build() -> void:
	var art := Art.new()
	var slate: Material = game.underhouse.mat("374354","wall")
	var oak: Material = game.underhouse.mat("463236","wood")
	var copper: Material = game.underhouse.mat("88533c","rust",.45)
	var plaster: Material = game.underhouse.mat("94887b","concrete")
	var velvet: StandardMaterial3D = game.underhouse.mat("393051","fabric")
	velvet.cull_mode=BaseMaterial3D.CULL_DISABLED
	var dawn := StandardMaterial3D.new()
	dawn.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
	dawn.albedo_color=Color("e5ac7e")
	game.solid(Vector3(1058,-.25,0),Vector3(68,.5,5))
	game.solid(Vector3(1091,3,0),Vector3(.35,6,5))
	slab(Vector3(1058,-.26,0),Vector3(68,.49,5),oak)
	for x in range(1029,1091,2):
		for rail in range(4):
			var plank := slab(Vector3(x,-.025,-1.7+rail*1.08),Vector3(1.98,.046,1.049),oak if (x+rail)%5 else slate)
			plank.rotation.y=sin(x+rail)*.014
	for x in range(1031,1091,6):
		slab(Vector3(x,3.5,-5.15),Vector3(6.15,8.0,.52),slate)
		for side in [-1,1]:
			slab(Vector3(x+side*2.88,3.12,-4.52),Vector3(.28,6.32,.78),plaster)
		art.stroke(self,[Vector3(x-2.8,3.02,-4.41),Vector3(x-2,4.68,-4.43),
			Vector3(x,5.38,-4.44),Vector3(x+2,4.68,-4.43),Vector3(x+2.8,3.02,-4.41)],.13,oak)
	for x in [1034.0,1043.0,1057.0,1067.0,1075.0,1086.0]:
		var hue := "7d9dd1" if x<1050 else ("d98258" if x<1080 else "ffd3a3")
		lamp(Vector3(x,4.1,.0),hue,3.45,10)
		art.curtain(self,Vector3(x-1.8,5.9,-3.46),.99,4.92,x,velvet)
		for y in [1.16,2.38,3.61]:
			slab(Vector3(x,y,-4.37),Vector3(2.53,.083,.24),oak)
	for x in [1037.8,1044.3,1050.2,1066.0,1075.2]:
		slab(Vector3(x,.55,-.72),Vector3(1.82,1.1,.68),slate)
		slab(Vector3(x,1.11,-.70),Vector3(1.95,.11,.72),copper)
	for i in range(12):
		var x := 1050.8+i*.55
		var spire := slab(Vector3(x,2.25,-3.82),Vector3(.14,3.6+(i%5)*.23,.19),copper)
		spire.rotation.z=.09*sin(i*1.6)
	# Colored glass and broken frames make the left and right vaults read differently.
	var glass := StandardMaterial3D.new()
	glass.albedo_color=Color("2f3d5f")
	glass.emission_enabled=true
	glass.emission=Color("688fce")
	glass.emission_energy_multiplier=.62
	for center in [1040.2,1049.2,1068.4,1077.2]:
		for i in range(3):
			var x: float = center+float(i-1)*.49
			slab(Vector3(x,3.63,-4.58),Vector3(.44,2.32-abs(i-1)*.44,.11),glass)
			slab(Vector3(x,3.44,-4.44),Vector3(.49,.069,.16),oak)
			var split := slab(Vector3(x,3.87,-4.44),Vector3(.51,.037,.14),oak)
			split.rotation.z=.58 if i%2==0 else -.81
	for x in [1035.1,1053.3,1062.1,1081.9]:
		art.stroke(self,[Vector3(x-.62,5.0,2.08),Vector3(x,3.8,2.16),
			Vector3(x+.32,1.44,2.05)],.11,oak)
		slab(Vector3(x,5.31,1.8),Vector3(.27,.32,2.2),copper)
	lamp(Vector3(1045,3.2,-1.9),"5a7ae0",2.15,8.0)
	lamp(Vector3(1073,2.3,-1.48),"cf7a61",2.55,8.3)
	lamp(Vector3(1075,4.6,-2.22),"9a79cb",2.45,7.6)
	lamp(Vector3(1086,3.48,-2.22),"ffbe86",3.0,7.8)
	# The loom draws the shroud up through three weight channels.
	lever=Node3D.new()
	add_child(lever)
	lever.position=Vector3(LOOM,1.15,.79)
	for i in range(5):
		game.underhouse.cube(lever,Vector3.ZERO,Vector3(.085,1.14,.12),copper).rotation.z=i*TAU/5
	var ring := MeshInstance3D.new()
	var torus := TorusMesh.new()
	torus.inner_radius=.46
	torus.outer_radius=.58
	ring.mesh=torus
	ring.material_override=copper
	ring.rotation.x=PI/2
	lever.add_child(ring)
	slab(Vector3(LOOM,.46,.8),Vector3(.62,.92,.57),slate)
	gate=game.solid(Vector3(1060,2.0,0),Vector3(.3,4,4.9))
	for i in range(9):
		game.underhouse.cube(gate,Vector3(0,0,-2.16+i*.54),Vector3(.22,3.9,.072),copper)
	for y in [-1.7,0.0,1.7]:
		game.underhouse.cube(gate,Vector3(0,y,0),Vector3(.26,.13,4.8),slate)
	# A damaged copy of the first bedroom waits at the end of the vault.
	for i in range(3):
		var x := 1084.4+i*1.18
		slab(Vector3(x,2.89,-4.72),Vector3(1.06,4.21,.12),dawn)
		for y in [1.73,2.91,4.10]:
			slab(Vector3(x,y,-4.58),Vector3(1.16,.085,.15),oak)
	slab(Vector3(1086.3,.54,-2.19),Vector3(2.94,.39,1.45),oak)
	slab(Vector3(1086.3,.84,-2.16),Vector3(2.8,.31,1.33),plaster)
	slab(Vector3(1085.48,1.03,-2.16),Vector3(.76,.19,.92),plaster)
	slab(Vector3(1086.7,.99,-2.16),Vector3(1.59,.078,1.31),velvet)
	for side in [-1,1]:
		slab(Vector3(1086.3+side*1.51,.85,-2.16),Vector3(.13,1.68,1.53),oak)
		for z in [-2.76,-1.51]:
			slab(Vector3(1086.3+side*1.4,.24,z),Vector3(.18,.48,.17),oak)
	slab(Vector3(1090,2.6,-1.4),Vector3(.46,5.2,5.5),slate)
	for i in range(2):
		var x := 1086.4+float(i*2-1)*2.32
		art.curtain(self,Vector3(x,5.1,-3.47),1.47,4.71,x,velvet)
		curtains.append(get_child(get_child_count()-1))
	build_monsters(art,velvet,copper)
	art.free()
	reset(0)

func build_monsters(art: Art, cloth: Material, metal: Material) -> void:
	tower=Node3D.new()
	add_child(tower)
	var robe := ShaderMaterial.new()
	robe.shader=Art.LINEN_SHADER
	robe.set_shader_parameter("dye",Color("454e65"))
	robe.set_shader_parameter("stain_offset",.36)
	var torso := art.shape(tower,art.sculpt(1,2),Vector3(0,.10,-.25),robe)
	torso.scale=Vector3(.64,1.88,.78)
	var mask := art.shape(tower,art.sculpt(0,2),Vector3(.17,4.42,.41),art.skin_for(2,true))
	mask.scale=Vector3(.62,1.24,.85)
	faces.append(mask)
	for side in [-1,1]:
		art.stroke(tower,[Vector3(side*.78,2.7,.16),Vector3(side*1.34,1.45,.42),
			Vector3(side*.90,.37,.61)],.123,metal)
		var fingers := Art.HAND.new()
		tower.add_child(fingers)
		fingers.position=Vector3(side*.91,.44,.62)
		fingers.rotation.z=side*-.35
		fingers.scale=Vector3.ONE*1.38
		fingers.build(side,art.skin_for(2,false),art.nail)
		art.oval(mask,Vector3(side*.30,.17,.68),Vector3(.34,.12,.15),metal)
	art.stroke(tower,[Vector3(-.62,3.02,.6),Vector3(0,2.67,.95),Vector3(.81,3.04,.41)],.065,metal)
	beam=SpotLight3D.new()
	tower.add_child(beam)
	beam.position=Vector3(.17,3.89,.91)
	beam.spot_range=12.5
	beam.spot_angle=37
	beam.light_color=Color("c3dbff")
	beam.light_volumetric_fog_energy=2.3
	beam.rotation.x=-.61
	hanger=Node3D.new()
	add_child(hanger)
	var pod := art.shape(hanger,art.sculpt(1,1),Vector3(0,-1.0,-.25),cloth)
	pod.scale=Vector3(1.49,1.05,1.12)
	var face := art.shape(hanger,art.sculpt(0,1),Vector3(.35,.35,1.08),art.skin_for(1,true))
	face.scale=Vector3(1.13,1.09,.87)
	face.rotation.z=PI-.29
	faces.append(face)
	for side in [-1,1]:
		art.stroke(hanger,[Vector3(side*1.1,1.62,-.21),Vector3(side*1.44,.83,.11),
			Vector3(side*2.3,.05,.28),Vector3(side*2.12,-1.31,.75)],.17,metal)
		art.oval(face,Vector3(side*.30,.17,.65),Vector3(.49,.13,.12),metal)
	limb=Node3D.new()
	hanger.add_child(limb)
	limb.position=Vector3(-1.66,.42,.18)
	art.stroke(limb,[Vector3.ZERO,Vector3(-.63,-.92,.27),Vector3(-.36,-2.01,.80)],.13,metal)
	var grasp := Art.HAND.new()
	limb.add_child(grasp)
	grasp.position=Vector3(-.36,-2.01,.81)
	grasp.scale=Vector3.ONE*1.57
	grasp.build(-1,art.skin_for(1,false),art.nail)

func reset(cp: int) -> void:
	clock=0.0
	notice=0.0
	pursuit=0.0
	ending=0.0
	exposed=false
	warned=false
	chasing=false
	finished=false
	charge=1.0 if cp>=20 else 0.0
	tower.visible=cp>=19
	hanger.visible=cp>=19
	tower.position=Vector3(1045,.01,-2.33)
	hanger.position=Vector3(1074,3.13,-3.34)
	gate.position.y=2+charge*4.2
	lever.rotation.z=charge*-TAU
	for i in range(curtains.size()):
		curtains[i].position.x=1086.4+float(i*2-1)*2.32

func enter() -> void:
	reset(19)
	game.mark(19)
	game.player.frozen=false
	game.cue("vault_breath",Vector3(1041,2,-2.0))

func tick(dt: float) -> void:
	var player = game.player
	var x: float = player.position.x
	clock+=dt
	game.fill.light_color=Color("f3d0bf") if x>1081 else Color("cbd3ef")
	game.fill.light_energy=1.4
	game.fill.omni_range=4.5
	if finished:
		ending=move_toward(ending,1.0,dt*.28)
		game.cam.ending=ending*.33
		for i in range(curtains.size()):
			curtains[i].position.x=1086.4+float(i*2-1)*(2.32+ending*.88)
		game.fx.material.set_shader_parameter("fade",smoothstep(.64,1.0,ending))
		if ending>=1.0:
			game.final_room.enter()
		return
	var swept := smoothstep(.12,.68,sin(clock*1.54))
	beam.light_energy=.62+swept*4.1+notice*1.4
	beam.rotation.y=.59*sin(clock*1.54)
	var shelter: bool = player.crouch and (absf(x-1037.8)<1.12 or absf(x-1044.3)<1.12 or absf(x-1050.2)<1.12)
	exposed=x>1036 and x<1052 and not shelter and not player.crouch
	if exposed:
		notice=move_toward(notice,1.0,dt*(.48+swept*.93))
	else:
		notice=move_toward(notice,0.0,dt*1.06)
	if notice>.30 and not warned:
		game.cue("vault_breath",tower.global_position)
		game.cam.impact=.08
		warned=true
	if notice<.1: warned=false
	faces[0].rotation=Vector3(-.16+notice*.39,.26*sin(clock*1.54),-.14+notice*.27)
	tower.position.x=move_toward(tower.position.x,clampf(x,1037,1051) if notice>.42 else 1045.0,dt*4.0)
	tower.position.z=lerpf(-2.33,-.75,notice)
	if notice>.91 and exposed and absf(tower.position.x-x)<1.14:
		game.capture()
		return
	if absf(x-LOOM)<1.16 and charge<1.0 and Input.is_action_pressed("use"):
		var previous := charge
		charge=move_toward(charge,1.0,dt*.42)
		if int(charge*6)>int(previous*6):
			game.cue("metal",lever.global_position)
		lever.rotation.z=-charge*TAU
	gate.position.y=move_toward(gate.position.y,6.2 if charge>=1.0 else 2.0+charge*.38,dt*3.4)
	if x>1062 and game.checkpoint==19 and charge>=1.0:
		game.mark(20)
	var chase_zone := x>1064 and x<1081
	var behind_cover: bool = player.crouch and (absf(x-1066.0)<1.03 or absf(x-1075.2)<1.03)
	pursuit=move_toward(pursuit,1.0 if chase_zone and not behind_cover else 0.0,dt*(.46 if chase_zone and not behind_cover else 1.65))
	if pursuit>.25 and not chasing:
		game.cue("vault_scrape",hanger.global_position)
		chasing=true
	if pursuit<.08: chasing=false
	hanger.position.x=move_toward(hanger.position.x,clampf(x+.4,1064,1080) if pursuit>.43 else 1074.0,dt*(3.25 if pursuit>.43 else 2.0))
	hanger.position.z=lerpf(-3.34,-.63,pursuit)
	hanger.position.y=3.13-.49*pursuit+.083*sin(clock*2.0+pursuit)
	hanger.rotation.z=.12*sin(clock*1.22)-.26*pursuit
	faces[1].rotation.z=PI-.29+sin(clock*3.45)*.08+pursuit*.19
	limb.rotation=Vector3(-.63*pursuit,.12*sin(clock*2.4),-.38*pursuit)
	player.fear=move_toward(player.fear,maxf(notice,pursuit)*.91,dt*1.75)
	if chase_zone and not behind_cover and pursuit>.92 and absf(x-hanger.position.x)<1.07:
		game.capture()
		return
	if absf(x-EXIT)<1.13 and Input.is_action_just_pressed("use"):
		finished=true
		player.frozen=true
		game.cue("vault_dawn",Vector3(EXIT,1.1,-2.25))
		if not game.testing:
			game.save.write("chapter_six_finished",true)
