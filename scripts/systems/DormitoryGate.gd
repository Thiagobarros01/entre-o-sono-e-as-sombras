extends Node3D

const START := 835.5
const STOP := 841.4
const GATE := 845.1
const SHIFT := 3.45

var game
var carriage := Node3D.new()
var rope: MeshInstance3D
var gate: StaticBody3D
var indicator: StandardMaterial3D
var socket: StandardMaterial3D
var amber: OmniLight3D
var held := false
var unlocked := false
var noise := 0.0
var offset := 0.0
var scrape := 0.0
var warned := false


func finish(color: Color, texture: String) -> StandardMaterial3D:
	var mat := StandardMaterial3D.new()
	mat.albedo_color = color
	mat.albedo_texture = load("res://assets/textures/" + texture + ".png")
	mat.normal_enabled = true
	mat.normal_texture = load("res://assets/textures/" + texture + "_n.png")
	mat.normal_scale = .44
	mat.uv1_triplanar = true
	mat.roughness = .86
	return mat


func block(parent: Node3D, at: Vector3, size: Vector3, mat: Material) -> MeshInstance3D:
	var model := MeshInstance3D.new()
	var mesh := BoxMesh.new()
	mesh.size = size
	model.mesh = mesh
	model.material_override = mat
	parent.add_child(model)
	model.position = at
	return model


func wheel(at: Vector3, radius: float, mat: Material) -> void:
	var rim := TorusMesh.new()
	rim.inner_radius = radius*.71
	rim.outer_radius = radius
	rim.rings = 24
	rim.ring_segments = 12
	var node := MeshInstance3D.new()
	node.mesh = rim
	node.material_override = mat
	add_child(node)
	node.rotation.x = PI*.5
	node.position = at
	for i in range(3):
		block(node,Vector3.ZERO,Vector3(.075,.08,radius*1.53),mat).rotation.y = i*PI/3.0


func setup(owner_game) -> void:
	game = owner_game
	var steel := finish(Color("586361"), "rust")
	var plaster := finish(Color("5e5850"), "concrete")
	var padded := finish(Color("926640"), "fabric")
	indicator = finish(Color.WHITE,"toy")
	indicator.emission_enabled = true
	socket = finish(Color("9b744a"),"rust")
	socket.emission_enabled = true
	socket.emission = Color("bd7534")
	socket.emission_energy_multiplier = .18
	add_child(carriage)
	carriage.position = Vector3(START,0,-.84)
	block(carriage,Vector3(0,.39,0),Vector3(.93,.72,.64),steel)
	block(carriage,Vector3(0,.50,.02),Vector3(.73,.55,.68),padded)
	for x in [-.30,.30]:
		block(carriage,Vector3(x,.41,.345),Vector3(.09,.66,.065),socket)
		block(carriage,Vector3(x,.08,0),Vector3(.19,.16,.49),steel)
	block(carriage,Vector3(0,.64,.45),Vector3(.54,.073,.10),steel)
	block(carriage,Vector3(0,.64,.51),Vector3(.35,.069,.083),padded)
	for side in [-1.0,1.0]:
		block(self,Vector3((START+STOP)*.5,.032,-.84+side*.29),
			Vector3(STOP-START+1,.065,.057),steel)
		block(self,Vector3(STOP,.22,-.84+side*.38),Vector3(1.12,.36,.12),socket)
	for x in range(835,845):
		block(self,Vector3(float(x),-.17,0),Vector3(.97,.31,3.1),steel)
		block(self,Vector3(float(x),1.83,-2.12),Vector3(.95,3.9,.38),plaster)
		if x%2==0:
			block(self,Vector3(float(x)+.43,2.22,-1.88),Vector3(.076,3.82,.095),steel)
			for y in [.32,1.96,3.66]:
				block(self,Vector3(float(x)+.43,y,-1.8),Vector3(.14,.13,.08),socket).rotation.z = .67
	for y in [3.49,3.79]:
		block(self,Vector3(840,y,-1.41),Vector3(9.85,.11,.16),steel)
		for x in [836.2,839.0,842.5,844.4]:
			block(self,Vector3(x,y,-1.47),Vector3(.24,.25,.37),plaster)
	block(self,Vector3(STOP,.31,-1.28),Vector3(.44,.52,.31),socket)
	block(self,Vector3(GATE,3.17,0),Vector3(1.06,.47,3.0),plaster)
	for side in [-1.0,1.0]:
		block(self,Vector3(GATE,1.58,side*1.24),Vector3(.57,3.41,.48),plaster)
		block(self,Vector3(GATE,1.60,side*.98),Vector3(.29,3.28,.14),steel)
	gate = game.solid(Vector3(GATE,1.54,0),Vector3(.23,3.10,2.45))
	for bar in range(9):
		block(gate,Vector3(.0,0,-1.09+bar*.272),Vector3(.16,3.02,.09),steel)
	for level in [-1.34,0.70,1.40]:
		block(gate,Vector3(0,level,0),Vector3(.22,.13,2.31),steel)
	# The cable, guide rail and matching brass tabs show where the padded weight belongs.
	block(self,Vector3((STOP+GATE)*.5,2.76,-1.05),Vector3(GATE-STOP,.056,.072),steel)
	wheel(Vector3(STOP,2.78,-1.18),.34,steel)
	wheel(Vector3(GATE,2.78,-1.18),.28,steel)
	rope = block(self,Vector3.ZERO,Vector3(.038,1,.039),steel)
	block(self,Vector3(STOP-.61,2.81,-1.69),Vector3(.36,.37,.23),steel)
	block(self,Vector3(STOP-.61,2.81,-1.55),Vector3(.16,.16,.038),indicator)
	amber = OmniLight3D.new()
	add_child(amber)
	amber.position = Vector3(STOP-.61,2.66,-1.40)
	amber.omni_range = 6.2
	amber.light_volumetric_fog_energy = .65
	var key := SpotLight3D.new()
	add_child(key)
	key.position = Vector3(838,3.45,1.9)
	key.look_at(Vector3(838,.3,-.25))
	key.spot_range = 8
	key.spot_angle = 54
	key.light_color = Color("b1c6dc")
	key.light_energy = 2.7
	key.light_volumetric_fog_energy = .8
	reset()


func reset() -> void:
	held = false
	unlocked = false
	noise = 0.0
	scrape = 0.0
	warned = false
	carriage.position.x = START
	gate.position.y = 1.54
	update_look()


func update_look() -> void:
	var cable := Vector3(STOP,2.76,-1.05)-Vector3(carriage.position.x,.76,-.84)
	rope.position = Vector3(carriage.position.x,.76,-.84)+cable*.5
	rope.scale.y = cable.length()
	rope.quaternion = Quaternion(Vector3.UP,cable.normalized())
	var hue := Color("9ae2bb") if unlocked else Color("f4af68").lerp(Color("ff4931"),noise)
	indicator.emission = hue
	indicator.emission_energy_multiplier = .86+noise*.7
	amber.light_color = hue
	amber.light_energy = 1.9+noise*1.5


func tick(delta: float) -> void:
	var player = game.player
	if not unlocked and player.is_on_floor() and Input.is_action_just_pressed("use"):
		if held or absf(player.position.x-carriage.position.x)<1.10:
			held = not held
			player.grabbed = held
			offset = carriage.position.x-player.position.x
	var dragging := false
	if held:
		var old := carriage.position.x
		carriage.position.x = clampf(player.position.x+offset,START,STOP)
		dragging = absf(carriage.position.x-old)>.002
		if absf(player.position.x-carriage.position.x)>1.25:
			held = false
			player.grabbed = false
		if carriage.position.x>=STOP-.012:
			held = false
			player.grabbed = false
			unlocked = true
			game.cue("metal",carriage.position)
	var rattling: bool = dragging and not player.crouch and not unlocked
	noise = move_toward(noise,1.0 if rattling else 0.0,delta*(.67 if rattling else .84))
	if rattling:
		scrape -= delta
		if scrape<=0:
			game.cue("drag",carriage.position)
			scrape = .41
	if noise>.52 and not warned:
		warned = true
		game.cue("heavy",Vector3(824,2,-3))
		game.cam.impact = .17
	if noise<.28:
		warned = false
	if noise>=1.0 and not player.crouch:
		held = false
		player.grabbed = false
		game.capture()
	if unlocked:
		gate.position.y = move_toward(gate.position.y,1.54+SHIFT,delta*2.9)
	update_look()
