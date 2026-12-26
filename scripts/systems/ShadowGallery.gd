extends Node3D

const MARKS := [763.3, 782.8]
const BARRIERS := [768.0, 787.5]
const NICHE_Z := -3.34

var game
var colossus: Node3D
var torso: Node3D
var masks: Array[Node3D] = []
var limbs: Array[Node3D] = []
var screen_materials: Array[StandardMaterial3D] = []
var shadows: Array[Node3D] = []
var gates: Array[StaticBody3D] = []
var frames: Array[float] = [0.0,0.0]
var aligned: Array[bool] = [false,false]
var watch := 0.0
var suspicion := 0.0
var investigation := false
var retreat := 0.0
var patrol_light: SpotLight3D
var child_light: OmniLight3D
var ash: StandardMaterial3D
var copper: StandardMaterial3D


func material(hex: String, texture := "") -> StandardMaterial3D:
	var surface := StandardMaterial3D.new()
	surface.albedo_color = Color(hex)
	if not texture.is_empty():
		surface.albedo_texture = load("res://assets/textures/"+texture+".png")
		surface.uv1_triplanar = true
	surface.roughness = .82
	return surface


func block(parent: Node3D, at: Vector3, size: Vector3, surface: Material) -> MeshInstance3D:
	var mesh := BoxMesh.new()
	mesh.size = size
	var prop := MeshInstance3D.new()
	prop.mesh = mesh
	prop.material_override = surface
	parent.add_child(prop)
	prop.position = at
	return prop


func figure(x: float, z: float, color: String, size: Vector3) -> Node3D:
	var model := preload("res://assets/models/Child.glb").instantiate() as Node3D
	add_child(model)
	model.position = Vector3(x,1.06,z)
	model.scale = size
	var surface := material(color)
	surface.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	for mesh in model.find_children("*","MeshInstance3D"):
		mesh.material_override = surface
		mesh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return model


func setup(owner_game, giant: Node3D) -> void:
	game = owner_game
	colossus = giant
	torso = giant.get_node("Thorax")
	for id in ["Cabeca-1","Cabeca1"]:
		masks.append(torso.get_node(id))
	for limb in torso.get_children():
		if limb.name.begins_with("Limb"):
			limbs.append(limb)
	for animation in giant.find_children("*","AnimationPlayer"):
		animation.stop()
	ash = material("42474d","concrete")
	copper = material("aa8757","rust")
	var soot := material("222530","rust")
	var glass := material("a58159")
	glass.emission_enabled = true
	glass.emission = Color("a58159")
	glass.emission_energy_multiplier = .41
	for i in range(MARKS.size()):
		var x: float = MARKS[i]
		block(self,Vector3(x,2.58,NICHE_Z-.38),Vector3(6.2,5.45,.60),ash)
		block(self,Vector3(x,2.39,NICHE_Z+.12),Vector3(3.52,3.65,.21),soot)
		var reflection := glass.duplicate() as StandardMaterial3D
		screen_materials.append(reflection)
		block(self,Vector3(x,2.39,NICHE_Z+.252),Vector3(3.29,3.42,.05),reflection)
		for side in [-1,1]:
			block(self,Vector3(x+side*1.71,2.39,NICHE_Z+.29),Vector3(.13,3.69,.17),copper)
			block(self,Vector3(x+side*2.37,2.6,NICHE_Z+.61),Vector3(.30,5.2,.65),ash)
			block(self,Vector3(x+side*.33,.018,0),Vector3(.07,.045,1.27),copper)
		for y in [.61,4.19]:
			block(self,Vector3(x,y,NICHE_Z+.28),Vector3(3.55,.14,.16),copper)
		block(self,Vector3(x,.004,0),Vector3(.69,.014,1.29),soot)
		var height := 1.92 if i==0 else .96
		figure(x,NICHE_Z+.29,"d6bc91",Vector3(1.9,height,.020))
		shadows.append(figure(x-1.0,NICHE_Z+.35,"181521",Vector3(1.72,1.79,.020)))
		var lamp := OmniLight3D.new()
		add_child(lamp)
		lamp.position = Vector3(x-1.1,3.14,-1.65)
		lamp.omni_range = 6
		lamp.light_color = Color("e0a671") if i==0 else Color("b6c6d8")
		lamp.light_energy = 3.6
		var gate_x: float = BARRIERS[i]
		var gate: StaticBody3D = game.solid(Vector3(gate_x,1.7,0),Vector3(.28,3.4,2.24))
		gates.append(gate)
		for rail in range(7):
			block(gate,Vector3(0,0,rail*.31-.93),Vector3(.20,3.3,.087),soot)
		for y in [-1.55,.88,1.58]:
			block(gate,Vector3(0,y,0),Vector3(.24,.12,2.19),copper)
		for side in [-1,1]:
			block(self,Vector3(gate_x,1.77,side*1.21),Vector3(.45,3.56,.42),ash)
		block(self,Vector3(gate_x,3.58,0),Vector3(.62,.48,2.88),ash)
	for x in range(759,789):
		block(self,Vector3(x,-.13,0),Vector3(.97,.26,3.17),ash)
	for x in [761,765,773,777,781,785]:
		block(self,Vector3(x,3.15,-4.07),Vector3(.45,6.1,.58),soot)
	block(self,Vector3(775,4.75,-4.17),Vector3(28,.27,.41),soot)
	for x in [776,778,780,782,784]:
		block(self,Vector3(x,.58,-1.05),Vector3(1.79,.55,.55),soot)
		block(self,Vector3(x,.87,-.99),Vector3(1.85,.11,.67),copper)
	patrol_light = SpotLight3D.new()
	add_child(patrol_light)
	patrol_light.spot_range = 14.0
	patrol_light.spot_angle = 23.0
	patrol_light.light_volumetric_fog_energy = 2.8
	child_light = OmniLight3D.new()
	add_child(child_light)
	child_light.omni_range = 3.75
	child_light.light_color = Color("bdc5d9")
	reset(false)


func reset(past: bool) -> void:
	watch = 0
	suspicion = 0
	investigation = false
	retreat = 0.0
	colossus.visible = false
	patrol_light.hide()
	child_light.hide()
	for i in range(gates.size()):
		frames[i] = 0.0
		aligned[i] = past
		gates[i].position.y = 5.15 if past else 1.70
		shadows[i].hide()
		screen_materials[i].emission = Color("a58159")


func tick(delta: float) -> void:
	var p = game.player
	var x: float = p.position.x
	child_light.visible = x>755 and x<790
	child_light.position = Vector3(x+.73,1.70,1.53)
	child_light.light_energy = 1.87
	for i in range(MARKS.size()):
		var mark: float = MARKS[i]
		var distance := absf(x-mark)
		var correct_pose: bool = p.crouch == (i==1)
		var centered: bool = distance<.35 and p.is_on_floor() and absf(p.velocity.x)<.35
		shadows[i].visible = distance<3.0
		shadows[i].position.x = mark + clampf((x-mark)*1.42,-1.11,1.11)*(1.0-frames[i])
		shadows[i].scale.y = .89 if p.crouch else 1.79
		if not aligned[i]:
			frames[i] = move_toward(frames[i],1.0 if centered and correct_pose else 0.0,delta*1.68)
			if frames[i]>=1.0:
				aligned[i] = true
				game.cue("chime0" if i==0 else "chime1",Vector3(mark,1,-2))
		screen_materials[i].emission = Color("b68d5f").lerp(Color("91b8a5"),1.0 if aligned[i] else frames[i])
		if aligned[i]:
			gates[i].position.y = move_toward(gates[i].position.y,5.15,delta*3.7)
	colossus.visible = x>770 and x<791
	patrol_light.visible = colossus.visible
	if not colossus.visible:
		return
	watch += delta
	var scan := 779.3 + 4.3 * sin(watch*.88)
	var exposed: bool = not aligned[1] and x>775.4 and x<786.5 and not p.crouch and (absf(x-scan)<2.1 or investigation)
	suspicion = move_toward(suspicion,1.0 if exposed else 0.0,delta*(.82 if exposed else .79))
	if suspicion>.40 and not investigation:
		investigation = true
		game.cue("heavy",Vector3(779,0,-2))
		game.cam.impact = .15
	if suspicion<.18:
		investigation = false
	var focus := lerpf(scan,x,smoothstep(.33,.7,suspicion))
	retreat = move_toward(retreat,1.0 if aligned[1] else 0.0,delta*1.45)
	colossus.position = Vector3(779.5 + .79*sin(watch*.84) + clampf(focus-779.5,-4,4)*suspicion*.31-2.4*retreat,-.05,-2.95-.70*retreat)
	colossus.rotation.y = PI+.22*sin(watch*.81)+.15*suspicion
	torso.position.y = 1.49 + .13*sin(watch*1.7) - .39*suspicion
	torso.rotation.z = .09*sin(watch*.93)-.16*suspicion
	for i in range(masks.size()):
		masks[i].rotation.y = clampf((focus-colossus.position.x)*.12,-.56,.56)
		masks[i].rotation.z = (.09 if i==0 else -.10) + suspicion*.22
	for i in range(limbs.size()):
		limbs[i].rotation.z = .15*sin(watch*1.69+float(i)*1.17) + suspicion*(.24 if i<2 else -.24)
	patrol_light.position = Vector3(colossus.position.x,5.19,-.40)
	patrol_light.look_at(Vector3(focus,.30,0))
	patrol_light.light_color = Color("d0ad78").lerp(Color("da6741"),suspicion)
	patrol_light.light_energy = 1.05 if aligned[1] else 3.9+3.1*suspicion
	p.fear = move_toward(p.fear,maxf(.17,suspicion),delta*.96)
	if suspicion>=1.0 and not p.dying:
		game.capture()
