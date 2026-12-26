extends Node3D

const ALCOVES := [798.0, 811.0, 824.0]
const SKIN_SHADER := preload("res://shaders/sleeper_skin.gdshader")
const LINEN_SHADER := preload("res://shaders/sleeper_linen.gdshader")
const HAND := preload("res://scripts/systems/SleeperHand.gd")
var figures: Array[Node3D] = []
var lamps: Array[OmniLight3D] = []
var rims: Array[SpotLight3D] = []
var heads: Array[Node3D] = []
var limbs: Array[Array] = []
var startles := PackedFloat32Array([0.0,0.0,0.0])
var heard := [false,false,false]
var plaster := material("303a47", .9)
var iron := material("1b242d", .7)
var brass := material("635340", .55)
var linen_edges := material("5a5550", .94)
var nail := material("746159", .63)
var clock := 0.0
var tension := 0.0
var player_light: OmniLight3D
var breath_delay := 0.0


func material(hex: String, roughness: float) -> StandardMaterial3D:
	var result := StandardMaterial3D.new()
	result.albedo_color = Color(hex)
	result.roughness = roughness
	return result


func shape(parent: Node3D, mesh: Mesh, at: Vector3, surface: Material) -> MeshInstance3D:
	var instance := MeshInstance3D.new()
	instance.mesh = mesh
	instance.material_override = surface
	parent.add_child(instance)
	instance.position = at
	return instance


func slab(parent: Node3D, at: Vector3, size: Vector3, surface: Material) -> void:
	var mesh := BoxMesh.new()
	mesh.size = size
	shape(parent, mesh, at, surface)


func oval(parent: Node3D, at: Vector3, size: Vector3, surface: Material, tilt := 0.0) -> void:
	var mesh := SphereMesh.new()
	mesh.radial_segments = 16
	mesh.rings = 10
	var instance := shape(parent, mesh, at, surface)
	instance.scale = size
	instance.rotation.z = tilt


func bulge(p: Vector2, center: Vector2, radii: Vector2) -> float:
	return exp(-((p - center) / radii).length_squared())


func model_point(unit: Vector3, part: int, variant: int) -> Vector3:
	var u := unit.normalized()
	match part:
		0:
			var jaw := 1.0 - smoothstep(-.94, -.19, u.y)
			var p := Vector3(u.x * (.93 - .34 * jaw), 1.12 * u.y, .69 * u.z)
			p.x += .065 * sin(u.y * 4.0 + float(variant))
			p.y += .035 * sin(u.x * 6.0 + float(variant))
			var front := smoothstep(.05, .74, u.z)
			var yz := Vector2(p.x, p.y)
			var side := signf(p.x)
			var eye_band := .17 - .33 * (absf(p.x) - .30)
			var carve := -.20 * bulge(yz, Vector2(side * .37, eye_band), Vector2(.23,.15))
			carve += .15 * bulge(yz, Vector2(side * .38,.34), Vector2(.25,.11))
			carve += .19 * bulge(yz, Vector2(side * .46,-.17), Vector2(.25,.17))
			carve += .14 * bulge(yz, Vector2(.018,.045), Vector2(.15,.41))
			carve += .20 * bulge(yz, Vector2(-.023,-.21), Vector2(.15,.125))
			carve -= .09 * bulge(yz, Vector2(0,-.29), Vector2(.18,.052))
			carve -= .085 * bulge(yz, Vector2(0,-.46), Vector2(.38,.075))
			carve += .12 * bulge(yz, Vector2(.055,-.72), Vector2(.31,.15))
			p.z += front * carve + .014 * sin(17.0*u.x + u.y*6.0) * sin(14.0*u.y)
			return p
		1:
			var hip := 1.0 - smoothstep(-.7,.35,u.y)
			var folds := .09 * sin(u.x*26.0 + u.y*5.1) + .04 * sin(u.x*49.0-u.y*9.0)
			return Vector3(u.x*(1.35 + hip*.69 + variant*.07) + .24*u.y,
				1.64+u.y*1.31, u.z*(.83 + hip*.18 + folds) + .10)
		_:
			var wrist := 1.0 - smoothstep(-.7,.2,u.y)
			return Vector3(u.x*(.28 - .12*wrist) + .23*sin(2.35*u.y), 1.12*u.y,
				u.z*(.28 - .12*wrist) + .21*cos(u.y*2.45))


func sculpt(part: int, variant: int) -> ArrayMesh:
	var sphere := SphereMesh.new()
	sphere.radial_segments = 72 if part == 0 else 44
	sphere.rings = 42 if part == 0 else 28
	var arrays := sphere.get_mesh_arrays()
	var vertices: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
	var normals: PackedVector3Array = arrays[Mesh.ARRAY_NORMAL]
	for index in range(vertices.size()):
		var u := normals[index]
		var tangent := u.cross(Vector3.UP if absf(u.y)<.98 else Vector3.RIGHT).normalized()
		var bitangent := u.cross(tangent).normalized()
		var p := model_point(u, part, variant)
		var a := model_point(u + tangent*.002, part, variant) - p
		var b := model_point(u + bitangent*.002, part, variant) - p
		vertices[index] = p
		normals[index] = a.cross(b).normalized()
	arrays[Mesh.ARRAY_VERTEX] = vertices
	arrays[Mesh.ARRAY_NORMAL] = normals
	arrays[Mesh.ARRAY_TANGENT] = null
	var mesh := ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	return mesh


func skin_for(variant: int, portrait: bool) -> ShaderMaterial:
	var surface := ShaderMaterial.new()
	surface.shader = SKIN_SHADER
	surface.set_shader_parameter("portrait", 1.0 if portrait else 0.0)
	surface.set_shader_parameter("variation", float(variant))
	surface.set_shader_parameter("blood_side", -1.0 if variant == 1 else 1.0)
	surface.set_shader_parameter("complexion", [Color("aaa18b"), Color("968579"), Color("b1a28a")][variant])
	return surface


func stroke(parent: Node3D, points: Array[Vector3], width: float, surface: Material) -> void:
	for i in range(points.size() - 1):
		var direction := points[i + 1] - points[i]
		var mesh := CylinderMesh.new()
		mesh.top_radius = width
		mesh.bottom_radius = width
		mesh.height = direction.length() + width * .55
		mesh.radial_segments = 8
		var instance := shape(parent, mesh, points[i] + direction * .5, surface)
		instance.quaternion = Quaternion(Vector3.UP, direction.normalized())


func curtain(parent: Node3D, at: Vector3, width: float, height: float, seed: float, surface: Material) -> void:
	var mesh := SurfaceTool.new()
	mesh.begin(Mesh.PRIMITIVE_TRIANGLES)
	mesh.set_smooth_group(0)
	for row in range(11):
		for col in range(20):
			for corner in [Vector2i(0,0),Vector2i(1,1),Vector2i(1,0),
				Vector2i(0,0),Vector2i(0,1),Vector2i(1,1)]:
				var uv := Vector2(float(col+corner.x)/20.0,float(row+corner.y)/11.0)
				var fray := uv.y*uv.y*(.17*sin(uv.x*49.0+seed)+.09*sin(uv.x*112.0))
				var fold := sin(uv.x*TAU*4.0+seed+uv.y*.9)*(.08+uv.y*.13)
				mesh.set_uv(uv)
				mesh.add_vertex(Vector3((uv.x-.5)*width*(1.0+uv.y*.19),-uv.y*height+fray,fold))
	mesh.generate_normals()
	shape(parent,mesh.commit(),at,surface)


func details(bay: Node3D, index: int) -> void:
	var side := -1.0 if index != 1 else 1.0
	var lamp_x := side * 2.55
	stroke(bay,[Vector3(lamp_x,6.3,1.48),Vector3(lamp_x,4.98,1.48)],.037,iron)
	var shade := CylinderMesh.new()
	shade.top_radius = .12
	shade.bottom_radius = .39
	shade.height = .26
	shape(bay,shade,Vector3(lamp_x,4.94,1.48),iron).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var bulb := material("efc997" if index==1 else "a8bbbd",.42)
	bulb.emission_enabled = true
	bulb.emission = bulb.albedo_color
	bulb.emission_energy_multiplier = 1.1
	oval(bay,Vector3(lamp_x,4.80,1.48),Vector3(.22,.09,.22),bulb)
	for x in [-4.35,4.35]:
		slab(bay,Vector3(x,2.43,-1.41),Vector3(.62,4.87,.21),iron)
		for row in range(5):
			oval(bay,Vector3(x,.57+row*.83,-1.285),Vector3(.105,.105,.047),brass)
	curtain(bay,Vector3(-side*3.68,5.80,.46),[1.55,1.32,1.78][index],
		[4.65,3.28,4.98][index],float(index)*1.93,linen_edges)
	slab(bay,Vector3(side*3.18,.38,.62),Vector3(.95,.78,.90),iron)
	slab(bay,Vector3(side*3.18,.80,.62),Vector3(1.12,.13,1.03),plaster)
	for item in range(index+2):
		var bottle_x := side*3.18-.34+item*.19
		var height := .22+.08*sin(float(item)*1.8)
		oval(bay,Vector3(bottle_x,.97,.75),Vector3(.14,height,.15),brass)
		oval(bay,Vector3(bottle_x,1.08+height*.17,.75),Vector3(.073,.096,.08),iron)
	curtain(bay,Vector3([-1.79,.65,1.65][index],.64,1.96),[1.44,2.12,1.27][index],
		[.84,.68,.94][index],2.7+index,linen_edges)


func setup() -> void:
	for entry in [[plaster,"wall",.48], [iron,"rust",.78], [linen_edges,"fabric",1.8]]:
		var surface: StandardMaterial3D = entry[0]
		var path := "res://assets/textures/" + str(entry[1])
		surface.albedo_texture = load(path + ".png")
		surface.normal_enabled = true
		surface.normal_texture = load(path + "_n.png")
		surface.normal_scale = .32
		surface.uv1_triplanar = true
		surface.uv1_scale = Vector3.ONE * float(entry[2])
	linen_edges.cull_mode = BaseMaterial3D.CULL_DISABLED
	player_light = OmniLight3D.new()
	add_child(player_light)
	player_light.light_color = Color("93b5ce")
	player_light.light_energy = 2.1
	player_light.omni_range = 4.3
	for x in range(792, 830, 2):
		slab(self, Vector3(x, -.15, 0), Vector3(1.96, .28, 3.4), iron)
		for z in [-1.55,1.5]:
			oval(self,Vector3(x-.74,.001,z),Vector3(.105,.035,.105),brass)
			oval(self,Vector3(x+.74,.001,z),Vector3(.105,.035,.105),brass)
	for i in range(ALCOVES.size()):
		var bay := Node3D.new()
		add_child(bay)
		bay.position = Vector3(ALCOVES[i], 0, -4.7)
		slab(bay, Vector3(0, 3, -2.0), Vector3(13, 9, .4), plaster)
		slab(bay, Vector3(0, -.58, 0), Vector3(13, .7, 6.2), iron)
		slab(bay, Vector3(0, 6.3, -.6), Vector3(13, .34, 3), iron)
		for side in [-1, 1]:
			slab(bay, Vector3(side * 4.65, 2.8, 0), Vector3(.34, 6.2, .65), iron)
			slab(bay, Vector3(side * 4.65,.11,.1), Vector3(.68,.5,1.08), plaster)
			stroke(bay, [Vector3(side * 4.65, 4.55, 0), Vector3(side * 3.2, 6.25, 0)], .14, iron)
		match i:
			0:
				for slat in range(8):
					slab(bay,Vector3(-4.15+slat*.55,3.31,-1.65),Vector3(.12,6.85,.18),iron)
			1:
				for row in range(4):
					slab(bay,Vector3(2.65,1.3+row*1.15,-1.64),Vector3(3.6,.20,.33),iron)
			2:
				for pipe in range(4):
					var offset := float(pipe)*.33
					stroke(bay,[Vector3(-5.0+offset,.0,-1.25),Vector3(-5.0+offset,4.2-offset,-1.25),
						Vector3(-3.7+offset,5.5-offset,-1.25),Vector3(3.7,5.5-offset,-1.25)],.085,iron)
		var figure := Node3D.new()
		bay.add_child(figure)
		figure.scale = Vector3.ONE * [1.02, 1.21, .93][i]
		figures.append(figure)
		slab(bay, Vector3(0, .54, .6), Vector3(5.5, .26, 2.7), iron)
		slab(bay, Vector3(0, .37, 1.91), Vector3(5.33, .10, .21), plaster)
		for side in [-1, 1]:
			slab(bay, Vector3(side * 2.27, .04, 1.31), Vector3(.34,.82,.38), iron)
			stroke(bay,[Vector3(side*2.27,.02,1.50),Vector3(side*1.58,.40,1.50)],.07,iron)
			oval(bay,Vector3(side*2.26,.53,1.965),Vector3(.11,.11,.055),plaster)
		details(bay,i)
		var linen := ShaderMaterial.new()
		linen.shader = LINEN_SHADER
		linen.set_shader_parameter("dye", [Color("625a4b"),Color("544446"),Color("485556")][i])
		linen.set_shader_parameter("stain_offset", [-.34,.43,.26][i])
		var body := shape(figure, sculpt(1, i), Vector3(0, 0, -.18), linen)
		body.rotation.z = [.21,-.08,-.30][i]
		var arm_skin := skin_for(i, false)
		var pair: Array = []
		for side in [-1, 1]:
			var arm_y: float = [1.65,1.68,1.63][i] + side * [.09,.045,.10][i]
			var arm := shape(figure, sculpt(2, i), Vector3(side * 1.19, arm_y, .59), arm_skin)
			arm.rotation.z = side * [.43,.24,.64][i]
			arm.rotation.x = [-.57,-.66,-.73][i]
			var hand := HAND.new()
			arm.add_child(hand)
			hand.position = model_point(Vector3.DOWN,2,i)+Vector3(0,.13,.08)
			hand.scale = Vector3.ONE * [1.44,1.31,1.53][i]
			hand.rotation.y = side*.20
			hand.build(side,arm_skin,nail)
			var anchor := arm.position + arm.basis * Vector3(0,.95,.04)
			pair.append([arm,hand,anchor,arm.rotation])
		limbs.append(pair)
		var face := shape(figure, sculpt(0, i),
			Vector3([-.44,.12,.72][i], [2.60,2.80,2.23][i], [.53,.53,.76][i]), skin_for(i, true))
		face.scale = [Vector3(1.08,1.00,1.0),Vector3(.88,1.16,.99),Vector3(1.16,.93,1.03)][i]
		face.rotation.y = [.24,-.21,-.39][i]
		heads.append(face)
		var rim := SpotLight3D.new()
		bay.add_child(rim)
		rim.position = Vector3(2.6 if i != 1 else -3.3, 4.35, -.88)
		rim.look_at(bay.to_global(Vector3(0,2.15,.36)))
		rim.spot_range = 7
		rim.spot_angle = 43
		rim.light_color = [Color("77a9dc"),Color("8aabd6"),Color("79bfbb")][i]
		rim.light_volumetric_fog_energy = 1.9
		rims.append(rim)
		var lamp := OmniLight3D.new()
		bay.add_child(lamp)
		lamp.position = Vector3(-2.65 if i != 1 else 2.75, 4.87, 1.95)
		lamp.omni_range = 10
		lamp.light_color = [Color("c8d7df"),Color("e8b887"),Color("b9d5c9")][i]
		lamp.light_volumetric_fog_energy = .58
		lamps.append(lamp)
	reset()


func reset() -> void:
	hide()
	clock = 0
	tension = 0
	breath_delay = 0
	startles.fill(0.0)
	heard.fill(false)


func tick(delta: float, player: CharacterBody3D, rail_noise: float) -> void:
	var x := player.position.x
	visible = x > 786 and x < 837
	if not visible:
		return
	player_light.position = Vector3(x + .62, 1.95, 1.52)
	player_light.light_energy = 2.1 * (1.0-smoothstep(830,837,x))
	clock += delta
	var nearest := minf(absf(x - ALCOVES[0]), minf(absf(x - ALCOVES[1]), absf(x - ALCOVES[2])))
	breath_delay -= delta
	if nearest < 5.5 and breath_delay <= 0:
		for center in ALCOVES:
			if absf(x - center) == nearest:
				get_parent().game.cue("breath", Vector3(center, 2.65, -3.9))
				breath_delay = 3.6
				break
	var loud := nearest < 5.5 and (absf(player.velocity.x) > 3.6 or not player.is_on_floor())
	tension = move_toward(tension, 1.0 if loud else 0.0, delta * (.75 if loud else .38))
	for i in range(figures.size()):
		var distance := absf(x - ALCOVES[i])
		var breath := sin(clock * (.81 + i * .09) + i * 2.6)
		var flinch := tension * (1.0 - smoothstep(2, 6, distance))
		if i==2:
			flinch=maxf(flinch,rail_noise)
		if loud and distance<4.5 and not heard[i]:
			startles[i] = 1.0
			heard[i] = true
		elif not loud or distance>6:
			heard[i] = false
		startles[i] = move_toward(startles[i],0.0,delta*.58)
		var recoil := sin(startles[i]*PI) * startles[i]
		if i==2:
			recoil=maxf(recoil,rail_noise*(.27+.23*sin(clock*8.0)))
		figures[i].visible = distance < 17
		figures[i].scale.z = [1.02,1.21,.93][i] * (1.0 + .026 * breath)
		heads[i].rotation.z = [.27,-.12,-.39][i] + .045 * breath + [.28,-.24,.31][i] * recoil
		heads[i].rotation.x = [.18,.11,.23][i] + .066 * breath - .18 * recoil
		for side in range(2):
			var arm: Node3D = limbs[i][side][0]
			var hand: Node3D = limbs[i][side][1]
			var anchor: Vector3 = limbs[i][side][2]
			var rest: Vector3 = limbs[i][side][3]
			arm.rotation = rest + Vector3(.031*breath+.28*recoil,0,(side*2-1)*(.04*breath-.15*recoil))
			arm.position = anchor - arm.basis * Vector3(0,.95,.04)
			hand.rotation.x = [-.33,-.43,-.30][i] + .11 * breath - .50 * recoil
			hand.pose(.2+.20*flinch+.62*recoil,clock*(.7+.19*i)+side*1.6)
		lamps[i].visible = distance < 19
		lamps[i].shadow_enabled = not get_parent().game.lights.lite and distance < 7
		lamps[i].light_energy = (5.4 + .20 * breath - .65 * flinch) * (1.0 - smoothstep(13, 19, distance))
		rims[i].visible = lamps[i].visible
		rims[i].light_energy = 4.8 * (1.0 - smoothstep(9, 18, distance))
