extends Node3D

const Art = preload("res://scripts/systems/Sleepers.gd")
const ENTRY := 962.0
const MIDPOINT := 986.0
const DIALS := [976.0, 997.0]
const SOLUTION := [2, 1]
const INITIAL := [0, 2]

var game
var slots: Array[int] = [0, 2]
var solved: Array[bool] = [false, false]
var gates: Array[StaticBody3D] = []
var shadows: Array[Node3D] = []
var wheels: Array[Node3D] = []
var lamps: Array[OmniLight3D] = []
var caretaker: Node3D
var head: MeshInstance3D
var arms: Array[MeshInstance3D] = []
var pulse_light: OmniLight3D
var time := 0.0
var alert := 0.0
var finished := false
var warned := false
var ending := 0.0
var crossing_from := Vector3.ZERO
var bedroom_door: StaticBody3D

func box(parent: Node3D, position_at: Vector3, dimensions: Vector3, material: Material) -> MeshInstance3D:
	var node := MeshInstance3D.new()
	var mesh := BoxMesh.new()
	mesh.size = dimensions
	node.mesh = mesh
	node.material_override = material
	parent.add_child(node)
	node.position = position_at
	return node

func light(at: Vector3, color: String, energy: float, reach: float) -> OmniLight3D:
	var node := OmniLight3D.new()
	add_child(node)
	node.position = at
	node.light_color = Color(color)
	node.light_energy = energy
	node.omni_range = reach
	node.light_volumetric_fog_energy = .45
	return node

func ink(hex: String) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.albedo_color = Color(hex)
	return m

func build() -> void:
	var art := Art.new()
	var masonry: Material = game.underhouse.mat("69524d","wall")
	var wood: Material = game.underhouse.mat("563b32","wood")
	var ivory: Material = game.underhouse.mat("b39c81","wall")
	var brass: Material = game.underhouse.mat("a26836","rust",.46)
	var velvet: Material = game.underhouse.mat("4c1c3b","fabric")
	var teal: Material = game.underhouse.mat("316566","wood")
	var black := ink("190f23")
	var amber := ink("eeb374")
	var rose := ink("da9aad")
	game.solid(Vector3(995,-.24,0),Vector3(72,.48,5.3))
	bedroom_door=game.solid(Vector3(1028.8,1.72,0),Vector3(.25,3.44,4.0))
	box(bedroom_door,Vector3.ZERO,Vector3(.25,3.44,2.1),wood)
	box(self,Vector3(995,-.18,0),Vector3(71,.32,4.9),wood)
	for x in range(961,1029,2):
		for z in [-1.6,-.53,.53,1.6]:
			box(self,Vector3(x,-.024,z),Vector3(1.97,.06,1.02),teal if (x+int(z*4))%7==0 else wood)
	for i in range(10):
		var x := 963.0+i*7
		box(self,Vector3(x,2.8,-4.2),Vector3(6.9,6,.38),masonry if i%3!=1 else teal)
		box(self,Vector3(x,1.12,-3.91),Vector3(6.88,2.24,.18),velvet if i>=6 else wood)
		box(self,Vector3(x,2.22,-3.72),Vector3(6.88,.12,.18),brass)
		box(self,Vector3(x-3.44,2.75,-3.36),Vector3(.38,5.55,.82),wood)
		art.stroke(self,[Vector3(x-3.35,3.38,-3.4),Vector3(x-2.32,4.5,-3.4),
			Vector3(x,4.94,-3.4),Vector3(x+2.32,4.5,-3.4),Vector3(x+3.35,3.38,-3.4)],.14,wood)
		for slat in range(9):
			box(self,Vector3(x-2.9+slat*.72,.96,-3.75),Vector3(.035,1.64,.035),brass)
	for x in [963.,969.,987.,1007.,1018.,1025.]:
		var color := "9bbcb0" if x<970 else ("e3a064" if x<990 else ("c94e69" if x<1024 else "a2e1ce"))
		light(Vector3(x,3.75,.5),color,3.8,10.0)
		box(self,Vector3(x,4.65,-1.8),Vector3(.12,1.12,.12),brass)
		box(self,Vector3(x,4.03,-1.8),Vector3(.46,.15,.37),amber if x<990 else rose)
	# Miniature rooms among the roots. Each bed has a worn place where someone once lay.
	for i in range(4):
		var x := 965.5+i*1.49
		var base := Vector3(x,.58+i*.44,-2.95)
		box(self,base,Vector3(1.28,.15,.95),wood)
		box(self,base+Vector3(0,.15,0),Vector3(1.14,.16,.79),ivory)
		box(self,base+Vector3(.28,.26,.05),Vector3(.57,.06,.73),teal if i%2==0 else velvet)
		for side in [-1,1]:
			box(self,base+Vector3(side*.61,.28,0),Vector3(.09,.65,.98),wood)
		art.stroke(self,[Vector3(x+.66,4.7,-2.75),Vector3(x+.46,3.4,-2.52),base+Vector3(.31,.06,.38)],.08,wood)
	# Repeated height marks become less human farther into the hall.
	for i in range(20):
		var y := .63+float(i%10)*.18
		box(self,Vector3(989.0+i*.15,y,-3.68),Vector3(.12+(i%3)*.034,.018,.023),rose)
	var drape: StandardMaterial3D = game.underhouse.mat("381b32","fabric")
	drape.cull_mode=BaseMaterial3D.CULL_DISABLED
	for x in [972.55,980.55,993.57,1001.65]:
		art.curtain(self,Vector3(x,4.92,-2.47),.74,2.75,x,drape)
	for x in [1006.1,1012.6,1020.5]:
		art.curtain(self,Vector3(x,5.68,-2.94),1.11,4.26,x,drape)
	for x in [970.2,990.2,1005.2,1021.1]:
		box(self,Vector3(x,5.24,1.25),Vector3(.38,.65,4.32),wood)
		var edge := box(self,Vector3(x,4.93,2.04),Vector3(.62,.13,.81),brass)
		edge.rotation.z=.08
	box(self,Vector3(1028.8,3.05,-2.48),Vector3(.55,6.18,2.3),masonry)
	for i in range(7):
		var x := 964.1+i*.31
		var piece := box(self,Vector3(x,.13,-1.5+sin(i*1.9)*.24),
			Vector3(.21,.21,.21),[ivory,teal,velvet][i%3])
		piece.rotation=Vector3(i*.15,i*.44,i*.12)
	build_station(0,ivory,wood,brass,black,amber)
	build_station(1,ivory,velvet,brass,black,rose)
	build_caretaker(art,velvet,brass)
	for x in [1008.8,1017.4]:
		box(self,Vector3(x,.55,-.72),Vector3(1.65,1.08,.71),velvet)
		box(self,Vector3(x,1.12,-.72),Vector3(1.73,.1,.76),brass)
	# Three linked windows make the final chamber feel like a sealed room above ground.
	for i in range(3):
		var x := 1023.1+i*1.2
		box(self,Vector3(x,2.76,-3.92),Vector3(.82,3.45,.15),ink("4d8e86"))
		for side in [-1,1]:
			box(self,Vector3(x+side*.43,2.76,-3.74),Vector3(.12,3.66,.22),wood)
		for y in [1.51,2.64,3.79]:
			box(self,Vector3(x,y,-3.72),Vector3(.86,.08,.18),wood)
	box(self,Vector3(1025,.47,-1.75),Vector3(1.45,.94,.75),wood)
	box(self,Vector3(1025.05,.98,-1.73),Vector3(.79,.13,.52),ivory)
	var keepsake := load("res://assets/models/Rabbit.glb").instantiate() as Node3D
	add_child(keepsake)
	keepsake.position = Vector3(1025.08,1.06,-1.57)
	keepsake.scale = Vector3.ONE*.42
	art.free()
	reset(0)

func build_station(index: int, plaster: Material, frame: Material, metal: Material, black: Material, glow: Material) -> void:
	var x: float = DIALS[index]
	box(self,Vector3(x,2.55,-3.10),Vector3(6.1,3.6,.27),frame)
	box(self,Vector3(x,2.55,-2.92),Vector3(5.64,3.18,.07),plaster)
	var target_x := x + (float(SOLUTION[index])-1.0)*1.7
	var pattern := Node3D.new()
	add_child(pattern)
	pattern.position = Vector3(target_x,2.34,-2.85)
	draw_rabbit(pattern,glow,Vector3(1.16,1.10,1.0),index)
	var shadow := Node3D.new()
	add_child(shadow)
	shadow.position = Vector3(x,2.34,-2.77)
	draw_rabbit(shadow,black,Vector3.ONE,index)
	shadows.append(shadow)
	for offset in [-1.7,0.0,1.7]:
		box(self,Vector3(x+offset,1.08,-2.82),Vector3(.075,.07,.06),glow)
	var core := Node3D.new()
	add_child(core)
	core.position = Vector3(x,.85,.68)
	wheels.append(core)
	box(self,Vector3(x,.35,.77),Vector3(.40,.7,.44),frame)
	var wheel := MeshInstance3D.new()
	var torus := TorusMesh.new()
	torus.inner_radius=.25
	torus.outer_radius=.33
	wheel.mesh=torus
	wheel.rotation.x=PI/2
	wheel.material_override=metal
	core.add_child(wheel)
	for i in range(3):
		box(core,Vector3.ZERO,Vector3(.05,.6,.07),metal).rotation.z=float(i)*TAU/3
	box(core,Vector3(0,.34,.06),Vector3(.12,.17,.11),glow)
	lamps.append(light(Vector3(x,1.65,1.45),"f4af76" if index==0 else "e491ad",2.5,6.6))
	var gate_x: float = [982.0,1003.0][index]
	var gate: StaticBody3D = game.solid(Vector3(gate_x,1.81,0),Vector3(.28,3.65,4.9))
	gates.append(gate)
	for i in range(8):
		box(gate,Vector3(0,0,-2.1+i*.6),Vector3(.21,3.65,.078),metal)
	for y in [-1.2,.15,1.44]:
		box(gate,Vector3(0,y,0),Vector3(.24,.12,4.72),frame)
	box(self,Vector3(gate_x,4.35,-.13),Vector3(.67,.54,5),frame)

func draw_rabbit(parent: Node3D, mat: Material, dimensions: Vector3, variant: int) -> void:
	var face := MeshInstance3D.new()
	var mesh := SphereMesh.new()
	mesh.radius=.43
	mesh.height=.73
	face.mesh=mesh
	face.scale=Vector3(dimensions.x,dimensions.y,.05)
	face.material_override=mat
	parent.add_child(face)
	for side in [-1,1]:
		var long: bool = variant==0 or side<0
		var ear := box(parent,Vector3(side*.19,.54 if long else .43,0),
			Vector3(.14,.57 if long else .37,.025)*dimensions,mat)
		ear.rotation.z=side*(-.24 if long else -.79)

func build_caretaker(art: Art, fabric: Material, metal: Material) -> void:
	caretaker=Node3D.new()
	add_child(caretaker)
	var skin: Material=art.skin_for(1,false)
	var torso: MeshInstance3D=art.shape(caretaker,art.sculpt(1,1),Vector3(0,.35,-.16),fabric)
	torso.scale=Vector3(.74,1.29,.87)
	torso.rotation.z=-.26
	head=art.shape(caretaker,art.sculpt(0,1),Vector3(-.31,3.55,.56),art.skin_for(1,true))
	head.scale=Vector3(.79,1.11,.76)
	for i in range(4):
		art.oval(caretaker,Vector3(-.29+i*.09,1.1+i*.39,.71),Vector3(.16,.16,.08),metal,.22)
	var left_cord: Array[Vector3] = [Vector3(-1.18,2.08,.22),Vector3(-.86,3.9,-.22),Vector3(-.57,6.03,-.32)]
	var right_cord: Array[Vector3] = [Vector3(1.07,2.04,.15),Vector3(1.16,4.21,-.23),Vector3(1.30,6.04,-.3)]
	art.stroke(caretaker,left_cord,.022,metal)
	art.stroke(caretaker,right_cord,.022,metal)
	for side in [-1,1]:
		var bend := .64 if side<0 else -.30
		art.stroke(head,[Vector3(side*.41,.68,-.10),Vector3(side*.58,1.43,-.14),
			Vector3(side*.71+bend,1.89 if side>0 else 1.66,.22)],.14,fabric)
		art.oval(head,Vector3(side*.30,.18,.65),Vector3(.37,.11,.16),metal,side*.25)
		var arm: MeshInstance3D=art.shape(caretaker,art.sculpt(2,1),Vector3(side*1.14,1.88,.38),skin)
		arm.scale=Vector3(1.0,1.5,1.1)
		arms.append(arm)
		var hand := Art.HAND.new()
		arm.add_child(hand)
		hand.position = Vector3(0,-.99,.08)
		hand.scale=Vector3.ONE*1.6
		hand.build(side,skin,art.nail)
	pulse_light=light(Vector3(1014,4,1.8),"ed416c",4.3,9.5)

func reset(cp: int) -> void:
	time=0.0
	alert=0.0
	warned=false
	finished=false
	ending=0.0
	bedroom_door.position.y=1.72
	for i in range(2):
		solved[i]=i==0 and cp>=18
		slots[i]=SOLUTION[i] if solved[i] else INITIAL[i]
		shadows[i].position.x=DIALS[i]+(slots[i]-1)*1.7
		gates[i].position.y=5.65 if solved[i] else 1.81
		wheels[i].rotation.z=-slots[i]*TAU/3
	caretaker.position=Vector3(1015,.0,-2.1)
	caretaker.visible=cp>=17

func enter() -> void:
	reset(17)
	game.mark(17)
	game.fx.material.set_shader_parameter("fade",0.0)
	game.player.frozen=false

func tick(dt: float) -> void:
	time+=dt
	var player = game.player
	var x: float = player.position.x
	game.fill.light_color=Color("f7c7b0")
	game.fill.omni_range=4.2
	game.fill.light_energy=1.55
	if finished:
		ending=move_toward(ending,1.0,dt*.38)
		bedroom_door.position.y=lerpf(1.72,5.45,smoothstep(0.0,.43,ending))
		player.position.x=lerpf(crossing_from.x,1030.0,smoothstep(.18,1.0,ending))
		if ending>=1.0:
			game.dawn.enter()
		return
	for i in range(2):
		if absf(x-DIALS[i])<1.2 and not solved[i] and Input.is_action_just_pressed("use"):
			slots[i]=(slots[i]+1)%3
			game.cue("tick",wheels[i].global_position)
			if slots[i]==SOLUTION[i]:
				solved[i]=true
				game.cue("chime1",dial_position(i))
		var target: float = DIALS[i]+(slots[i]-1)*1.7
		shadows[i].position.x=move_toward(shadows[i].position.x,target,dt*8)
		wheels[i].rotation.z=lerpf(wheels[i].rotation.z,-slots[i]*TAU/3,dt*9)
		gates[i].position.y=move_toward(gates[i].position.y,5.65 if solved[i] else 1.81,dt*3.3)
		lamps[i].light_energy=2.15 if solved[i] else 2.55+.09*sin(time*5.5)
	if x>984 and game.checkpoint==17:
		game.mark(18)
	var cover: bool = player.crouch and (absf(x-1008.8)<1.05 or absf(x-1017.4)<1.05)
	var exposed: bool = x>1005 and x<1022 and not cover
	alert=move_toward(alert,1.0 if exposed else 0.0,dt*(.57 if exposed else 1.25))
	if alert>.28 and not warned:
		warned=true
		game.cue("breath",caretaker.global_position)
		game.cam.impact=.11
	if alert>.54:
		caretaker.position.x=move_toward(caretaker.position.x,x,dt*3.8)
	else:
		caretaker.position.x=move_toward(caretaker.position.x,1015.0,dt*2.1)
	caretaker.position.z=lerpf(-2.1,-.71,smoothstep(.25,.94,alert))
	caretaker.position.y=.055*sin(time*(1.55+alert*4.0))
	head.rotation=Vector3(.13+.23*alert,-.32+.52*alert,sin(time*1.6)*.06-.29*alert)
	for i in range(arms.size()):
		var side := -1.0 if i==0 else 1.0
		arms[i].rotation=Vector3(-.51-alert*.88,side*.14,side*(.22+alert*.38)+sin(time*2.2+i)*.08)
	pulse_light.position.x=caretaker.position.x
	pulse_light.light_energy=3.6+alert*(2.9+.58*sin(time*13))
	player.fear=move_toward(player.fear,alert*.95,dt*1.6)
	if exposed and alert>.91 and absf(caretaker.position.x-x)<1.16:
		game.capture()
		return
	if x>1024.1 and x<1026.7 and solved[1] and Input.is_action_just_pressed("use"):
		finished=true
		crossing_from=player.position
		player.frozen=true
		game.cue("voice",Vector3(1025,1,-1.5))
		if not game.testing:
			game.save.write("chapter_five_finished",true)

func dial_position(i: int) -> Vector3:
	return Vector3(DIALS[i],2.0,-2.5)
