extends Node3D

const Art = preload("res://scripts/systems/Sleepers.gd")
const PITS := [1141.0,1157.0,1174.0]
const PIT_WIDTH := 1.95
const HURDLES := [1136.0,1150.3,1166.3]
const BEAMS := [1147.0,1163.0,1180.0]

var game
var sleeper: Node3D
var nightmare: Node3D
var awake_mother: Node3D
var skeletal_mother: Node3D
var nightmare_head: Node3D
var mouth: Node3D
var lower_jaw: Node3D
var bedside_mother: Node3D
var morning_lamp: OmniLight3D
var mother_shell: Array[Node] = []
var mother_bones: Array[Node] = []
var human_face: Array[MeshInstance3D] = []
var monster_face: Array[MeshInstance3D] = []
var linked_arm: Node3D
var linked_sleeves: Array[MeshInstance3D] = []
var linked_palm: Node3D
var linked_claw: Node3D
var hall_door: Node3D
var dawn_light: OmniLight3D
var portal: MeshInstance3D
var portal_frame: Node3D
var door: StaticBody3D
var rising: Array[Node3D] = []
var tiles: Array[StaticBody3D] = []
var failing_panels: Array[MeshInstance3D] = []
var fragments: Array[RigidBody3D] = []
var stones: Material
var cloth: Material
var brass: Material

func box(parent: Node3D, at: Vector3, size: Vector3, surface: Material) -> MeshInstance3D:
	return game.underhouse.cube(parent,at,size,surface)

func prop(id: String, at: Vector3, scale_factor: float) -> Node3D:
	var model := load("res://assets/models/"+id+".glb").instantiate() as Node3D
	add_child(model)
	model.position=at
	model.scale=Vector3.ONE*scale_factor
	game.room.finish(model)
	return model

func lamp(at: Vector3, hue: String, energy: float, reach: float) -> OmniLight3D:
	var light := OmniLight3D.new()
	add_child(light)
	light.position=at
	light.light_color=Color(hue)
	light.light_energy=energy
	light.omni_range=reach
	light.light_volumetric_fog_energy=.8
	return light

func slab(at: Vector3, size: Vector3, surface: Material) -> StaticBody3D:
	var slab_body: StaticBody3D=game.solid(at,size)
	reparent_solid(slab_body)
	box(slab_body,Vector3.ZERO,size,surface)
	return slab_body

func reparent_solid(body: StaticBody3D) -> void:
	body.reparent(self)

func build() -> void:
	var art := Art.new()
	stones=game.underhouse.mat("526071","concrete")
	cloth=game.underhouse.mat("2c324c","fabric")
	brass=game.underhouse.mat("987354","rust",.48)
	var wood: Material=game.underhouse.mat("493836","wood")
	var wall: Material=game.underhouse.mat("625563","wall")
	var velvet: StandardMaterial3D=game.underhouse.mat("32334a","fabric")
	velvet.cull_mode=BaseMaterial3D.CULL_DISABLED
	slab(Vector3(1112,-.24,0),Vector3(42,.48,5.1),wood)
	door=slab(Vector3(1131.5,1.72,0),Vector3(.32,3.44,4.6),brass)
	var left := 1131.0
	for pit in PITS:
		add_tiles(left,pit,stones)
		left=pit+PIT_WIDTH
	add_tiles(left,1190.5,stones)
	for x in HURDLES:
		slab(Vector3(x,.23,0),Vector3(.82,.46,2.3),brass)
	for x in BEAMS:
		slab(Vector3(x,1.25,0),Vector3(1.30,.76,2.8),wood)
		box(self,Vector3(x,1.66,0),Vector3(1.5,.085,2.87),brass)
	for x in range(1093,1192,5):
		box(self,Vector3(x,2.7,-3.78),Vector3(5.06,5.5,.42),wall if x<1131 else stones)
		box(self,Vector3(x-2.36,2.6,-3.39),Vector3(.29,5.5,.61),wood)
		art.stroke(self,[Vector3(x-2.35,3.0,-3.23),Vector3(x-1.76,4.18,-3.24),
			Vector3(x,4.9,-3.27),Vector3(x+1.76,4.18,-3.24),Vector3(x+2.35,3,-3.23)],.12,brass)
		if x>1131:
			var panel := box(self,Vector3(x,3.7,-3.05),Vector3(.80,2.55,.22),brass)
			failing_panels.append(panel)
			for side in [-1,1]:
				var n := float(side)
				var crack := box(panel,Vector3(n*.15,n*.32,.121),Vector3(.033,.93,.025),cloth)
				crack.rotation.z=n*.31
			lamp(Vector3(x,2.97,-1.55),"a05c50" if x%2 else "729ed4",2.2,5.0)
	for x in [1097.0,1104.0,1113.0,1124.0,1132.0]:
		art.curtain(self,Vector3(x-2.1,5.4,-3.24),1.05,4.56,x,velvet)
		lamp(Vector3(x,2.5,.4),"839de1" if x<1110 else "dfb387",3.3,7)
	prop("Bed",Vector3(1102.0,0,-1.66),1.40)
	sleeper=game.player.model.duplicate() as Node3D
	add_child(sleeper)
	sleeper.rotation=Vector3(-.13,0,PI/2)
	nightmare=build_watcher(art)
	nightmare.position=Vector3(1102.2,.06,-2.27)
	lamp(Vector3(1103.44,3.25,-.43),"ba84c8",3.7,6.8)
	portal_frame=Node3D.new()
	add_child(portal_frame)
	portal_frame.position=Vector3(1187.6,1.55,0)
	portal=MeshInstance3D.new()
	var disk := QuadMesh.new()
	disk.size=Vector2(3.9,3.9)
	portal.mesh=disk
	var material := ShaderMaterial.new()
	material.shader=preload("res://shaders/final_portal.gdshader")
	portal.material_override=material
	portal_frame.add_child(portal)
	lamp(Vector3(1186.7,1.8,.9),"a485ef",4.5,6.9)
	build_waking_room(art,wood,wall,velvet)
	art.free()

func add_tiles(from: float, to: float, surface: Material) -> void:
	var count := ceili((to-from)/1.62)
	var width := (to-from)/count
	for i in range(count):
		var x := from+(i+.5)*width
		var tile := slab(Vector3(x,-.24,0),Vector3(width,.48,5.0),surface)
		tiles.append(tile)
		box(tile,Vector3(0,.246,0),Vector3(width*.985,.018,4.92),surface)

func build_watcher(art: Art) -> Node3D:
	var actor := Node3D.new()
	add_child(actor)
	var skin := art.skin_for(2,true)
	var sheet := art.shape(actor,art.sculpt(1,1),Vector3(0,.65,-.2),cloth)
	sheet.scale=Vector3(.87,1.35,.95)
	nightmare_head=art.shape(actor,art.sculpt(0,2),Vector3(.22,3.87,.75),skin)
	nightmare_head.scale=Vector3(.84,1.15,.83)
	mouth=Node3D.new()
	nightmare_head.add_child(mouth)
	mouth.position=Vector3(.02,-.53,.66)
	var cavity := StandardMaterial3D.new()
	cavity.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
	cavity.albedo_color=Color("14090f")
	art.oval(mouth,Vector3.ZERO,Vector3(.54,.87,.18),cavity)
	lower_jaw=Node3D.new()
	mouth.add_child(lower_jaw)
	art.oval(lower_jaw,Vector3(0,-.36,.066),Vector3(.48,.34,.17),skin)
	var teeth: Material=game.underhouse.mat("958072","concrete")
	for i in range(7):
		var x := (i-3)*.060
		var incisor := box(mouth,Vector3(x,.286-.027*abs(i-3),.104),Vector3(.043,.12,.065),teeth)
		incisor.rotation.z=(i-3)*.09
		if i%2==0:
			var tooth := box(lower_jaw,Vector3(x,-.231,.111),Vector3(.039,.10,.065),teeth)
			tooth.rotation.z=(3-i)*.08
	mouth.hide()
	for side in [-1,1]:
		var n := float(side)
		art.oval(nightmare_head,Vector3(n*.30,.17,.70),Vector3(.37,.14,.15),stones)
		var glint := StandardMaterial3D.new()
		glint.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
		glint.albedo_color=Color("ffbc9c")
		art.oval(nightmare_head,Vector3(n*.30,.18,.785),Vector3(.045,.043,.029),glint)
		var palm := Vector3(n*1.16,1.05,1.16)
		art.stroke(actor,[Vector3(n*.79,2.99,.13),Vector3(n*1.88,2.29,.72),palm],.14,brass)
		var hand := Art.HAND.new()
		actor.add_child(hand)
		hand.position=palm
		hand.scale=Vector3.ONE*1.32
		hand.rotation.z=n*.17
		hand.build(side,skin,art.nail)
	return actor

func build_waking_room(art: Art, wood: Material, wall: Material, velvet: Material) -> void:
	slab(Vector3(1205,-.25,0),Vector3(29,.5,4.8),wood)
	slab(Vector3(1219,2,0),Vector3(.4,4,4.8),wood)
	for x in [1197.3,1203.0,1208.5,1214.0]:
		box(self,Vector3(x,2.48,-3.14),Vector3(5.7,5.1,.34),wall)
		box(self,Vector3(x,1.33,-2.93),Vector3(5.7,.09,.19),brass)
	prop("Bed",Vector3(1198.1,0,-1.15),1.18)
	prop("Window",Vector3(1197.8,0,-2.84),1.0)
	hall_door=prop("Door",Vector3(1203.3,0,-2.04),1.1)
	prop("Desk",Vector3(1213.0,0,-1.72),1.12)
	art.curtain(self,Vector3(1196.38,4.4,-2.5),1.04,3.85,1.2,velvet)
	dawn_light=lamp(Vector3(1197.8,3.5,.49),"ffd09f",4.6,9.9)
	lamp(Vector3(1205.1,2.8,.52),"e7bd9b",2.46,7.1)
	lamp(Vector3(1213,2.95,.52),"b66c8e",2.72,7.7)
	prop("Desk",Vector3(1194.9,0,-1.96),.63)
	prop("Rabbit",Vector3(1195.43,.72,-1.65),.57)
	box(self,Vector3(1198.9,.014,.1),Vector3(4.1,.018,1.45),velvet)
	for end in [-1,1]:
		box(self,Vector3(1198.9+end*2.0,.029,.1),Vector3(.041,.012,1.40),brass)
	morning_lamp=lamp(Vector3(1199.24,2.75,1.61),"ffd4a9",0.0,6.7)
	awake_mother=build_human(art,wood)
	awake_mother.position=Vector3(1213.75,0,-.45)
	bedside_mother=awake_mother.duplicate() as Node3D
	add_child(bedside_mother)
	bedside_mother.position=Vector3(1200.54,0,.37)
	bedside_mother.rotation.y=-.70
	bedside_mother.hide()
	awake_mother.rotation.y=PI
	skeletal_mother=prop("Mother",awake_mother.position,1.0)
	skeletal_mother.hide()
	build_linked_hand(art)
	mother_shell=awake_mother.find_children("*","MeshInstance3D",true,false)
	for mesh in mother_shell:
		if mesh.global_position.y>1.78: human_face.append(mesh)
	mother_bones=skeletal_mother.find_children("*","MeshInstance3D",true,false)
	for mesh in skeletal_mother.get_node("Body/Head").find_children("*","MeshInstance3D",true,false): monster_face.append(mesh)
	var prototypes: Array[Node3D] = [game.dawn.tower,game.nursery.caretaker,game.dawn.hanger,nightmare]
	for i in range(prototypes.size()):
		var shadow := prototypes[i].duplicate() as Node3D
		add_child(shadow)
		for child_light in shadow.find_children("*","Light3D"):
			child_light.hide()
		shadow.position=Vector3([1207.1,1209.1,1211.55,1215.65][i],-4.9,[-.94,-1.99,.57,-1.68][i])
		shadow.scale=Vector3.ONE*[.56,.42,.48,.71][i]
		shadow.rotation.z=[-.23,.13,-.21,.15][i]
		rising.append(shadow)

func build_human(art: Art, wood: Material) -> Node3D:
	var mother := Node3D.new()
	add_child(mother)
	var skin := StandardMaterial3D.new()
	skin.albedo_color=Color("dda587")
	skin.roughness=.81
	var hair: Material=game.underhouse.mat("43302a","fabric")
	var pink: Material=game.underhouse.mat("a26c6f","fabric")
	var skirt: Material=game.underhouse.mat("596a76","fabric")
	var collar: Material=game.underhouse.mat("d6b795","fabric")
	var pupil := StandardMaterial3D.new()
	pupil.albedo_color=Color("3b3635")
	var eye := StandardMaterial3D.new()
	eye.albedo_color=Color("eee0cc")
	var fabric := CylinderMesh.new()
	fabric.top_radius=.24
	fabric.bottom_radius=.42
	fabric.height=.91
	var hem := art.shape(mother,fabric,Vector3(0,.835,0),skirt)
	hem.scale.z=.72
	art.oval(mother,Vector3(0,1.43,0),Vector3(.63,.65,.39),pink)
	art.oval(mother,Vector3(0,1.59,.176),Vector3(.29,.17,.14),collar)
	art.oval(mother,Vector3(0,1.72,0),Vector3(.16,.31,.17),skin)
	# Rounded proportions and small features stay readable beside the child.
	art.oval(mother,Vector3(.0,1.955,.022),Vector3(.379,.452,.35),skin)
	art.oval(mother,Vector3(0,2.033,-.056),Vector3(.415,.42,.36),hair)
	art.oval(mother,Vector3(0,2.0,-.224),Vector3(.259,.26,.26),hair)
	art.oval(mother,Vector3(-.072,2.1,.105),Vector3(.272,.15,.18),hair,-.23)
	art.oval(mother,Vector3(.0,1.936,.203),Vector3(.064,.084,.083),skin)
	art.oval(mother,Vector3(.0,1.858,.183),Vector3(.093,.019,.038),pink)
	for side in [-1,1]:
		var n := float(side)
		art.oval(mother,Vector3(n*.086,1.983,.176),Vector3(.063,.029,.021),eye)
		art.oval(mother,Vector3(n*.084,1.983,.190),Vector3(.026,.027,.013),pupil)
		art.oval(mother,Vector3(n*.186,1.946,.015),Vector3(.084,.114,.104),skin)
		art.oval(mother,Vector3(n*.176,1.896,.028),Vector3(.034,.039,.038),brass)
		art.oval(mother,Vector3(n*.075,2.022,.165),Vector3(.082,.018,.023),hair,n*.10)
		var leg := Node3D.new()
		mother.add_child(leg)
		leg.name="LegRight" if side==1 else "LegLeft"
		leg.position=Vector3(n*.142,.43,0)
		art.oval(leg,Vector3(0,-.217,0),Vector3(.139,.51,.145),collar)
		art.oval(leg,Vector3(n*.004,-.365,.075),Vector3(.179,.13,.28),wood)
		var arm := Node3D.new()
		mother.add_child(arm)
		arm.name="ArmRight" if side==1 else "ArmLeft"
		art.stroke(arm,[Vector3(n*.246,1.57,-.01),Vector3(n*.355,1.26,.032),
			Vector3(n*.34,1.08,.195)],.078,pink)
		art.oval(arm,Vector3(n*.336,1.021,.228),Vector3(.117,.18,.111),skin,n*.15)
	for i in range(4):
		art.oval(mother,Vector3(0,1.13+i*.102,.195),Vector3(.035,.035,.019),brass)
	return mother

func build_linked_hand(art: Art) -> void:
	linked_arm=Node3D.new()
	add_child(linked_arm)
	var sleeve: Material=game.underhouse.mat("a26c6f","fabric")
	for i in range(2):
		var tube := CapsuleMesh.new()
		tube.radius=.073
		tube.height=1.0
		linked_sleeves.append(art.shape(linked_arm,tube,Vector3.ZERO,sleeve))
	linked_palm=Node3D.new()
	linked_arm.add_child(linked_palm)
	var skin := StandardMaterial3D.new()
	skin.albedo_color=Color("dda587")
	art.oval(linked_palm,Vector3.ZERO,Vector3(.17,.15,.121),skin)
	linked_claw=Node3D.new()
	linked_arm.add_child(linked_claw)
	var bone: Material=game.underhouse.mat("adad93","concrete")
	art.oval(linked_claw,Vector3(0,.016,.006),Vector3(.122,.128,.075),bone)
	for i in range(5):
		var thumb := i==4
		var n := float(i)-1.5
		var base := Vector3(n*.029,-.042,.028) if not thumb else Vector3(-.046,.002,.024)
		var length: float=[.114,.169,.153,.125,.081][i]
		var side := n*.008 if not thumb else -.031
		var joint := base+Vector3(side,-length*.49,.031)
		var tip := joint+Vector3(side*.28,-length*.41,-.025)
		var root_bone := art.shape(linked_claw,SphereMesh.new(),base.lerp(joint,.49),bone)
		root_bone.scale=Vector3(.025,base.distance_to(joint)+.026,.025)
		root_bone.quaternion=Quaternion(Vector3.UP,(joint-base).normalized())
		art.oval(linked_claw,joint,Vector3(.034,.033,.032),bone)
		var hook := art.shape(linked_claw,SphereMesh.new(),tip.lerp(joint,.52),bone)
		hook.scale=Vector3(.024,joint.distance_to(tip)+.021,.025)
		hook.quaternion=Quaternion(Vector3.UP,(tip-joint).normalized())
	linked_arm.hide()

func position_link(wrist: Vector3, reveal: float) -> void:
	linked_arm.show()
	bedside_mother.get_node("ArmLeft").hide()
	var shoulder := bedside_mother.to_global(Vector3(-.25,1.57,0))
	var elbow := shoulder.lerp(wrist,.53)+Vector3(-.09,.02,-.10)
	fit_sleeve(linked_sleeves[0],shoulder,elbow)
	fit_sleeve(linked_sleeves[1],elbow,wrist+Vector3(0,.045,0))
	linked_palm.global_position=wrist
	linked_claw.global_position=wrist+Vector3(.012,.023,.048)
	linked_palm.visible=reveal<.6
	linked_claw.visible=reveal>=.6

func fit_sleeve(mesh: MeshInstance3D, first: Vector3, last: Vector3) -> void:
	var delta := last-first
	mesh.global_position=(first+last)*.5
	mesh.quaternion=Quaternion(Vector3.UP,delta.normalized())
	mesh.scale=Vector3(1,maxf(.15,delta.length()+.05),1)

func contort_original(turn: float, intensity: float, seconds: float) -> void:
	skeletal_mother.rotation.y=lerpf(5.0,3.87,turn)
	skeletal_mother.scale=Vector3(.58+intensity*.36,.53+intensity*.30,.60+intensity*.34)
	var body := skeletal_mother.get_node("Body") as Node3D
	var head := body.get_node("Head") as Node3D
	body.rotation.z=-.09-.36*intensity+.029*sin(seconds*5.1)
	head.rotation.z=.16+.21*sin(seconds*4.0)*intensity
	head.rotation.y=-.37*intensity+.16*sin(seconds*8.1)*intensity
	for side in ["L","R"]:
		var arm := body.get_node("Arm"+side) as Node3D
		var elbow := arm.get_node("Elbow"+side) as Node3D
		arm.rotation.z=intensity*(.36+.19*sin(seconds*4.5+float(side=="R")))
		elbow.rotation.z=intensity*(.53+.24*sin(seconds*7.9+float(side=="L")))

func open_mouth(amount: float) -> void:
	mouth.visible=amount>.02
	mouth.scale=Vector3(.75+amount*.29,maxf(.03,amount),1.0)
	lower_jaw.position.y=-.035-amount*.08

func reveal_mother() -> void:
	bedside_mother.show()
	awake_mother.hide()
	skeletal_mother.hide()
	for shadow in rising: shadow.hide()
	morning_lamp.light_energy=1.65
	dawn_light.light_energy=3.15

func update_panels(x: float) -> void:
	for panel in failing_panels:
		var loss := clampf((x-panel.position.x-1.6)/5.6,0.0,1.0)
		panel.position.y=3.7-7.4*loss*loss
		panel.rotation.z=loss*(1.45 if int(panel.position.x)%2==0 else -1.22)

func discard(tile: StaticBody3D) -> void:
	var at := tile.position
	tile.collision_layer=0
	tile.hide()
	for i in range(3):
		var rock := RigidBody3D.new()
		var size := Vector3(.34+randf()*.39,.23+randf()*.15,.56+randf()*.6)
		var collider := CollisionShape3D.new()
		var shape := BoxShape3D.new()
		shape.size=size
		collider.shape=shape
		rock.add_child(collider)
		rock.collision_layer=4
		rock.collision_mask=4
		add_child(rock)
		rock.position=at+Vector3(randf_range(-.38,.38),0,-1.1+i*.86)
		rock.linear_velocity=Vector3(randf_range(-1.8,-.4),randf_range(-.8,.27),randf_range(-.8,.8))
		rock.angular_velocity=Vector3(randf_range(-3,3),randf_range(-3,3),randf_range(-3,3))
		box(rock,Vector3.ZERO,size,stones)
		fragments.append(rock)
	while fragments.size()>30:
		fragments.pop_front().queue_free()

func reset() -> void:
	for tile in tiles:
		tile.show()
		tile.collision_layer=1
	update_panels(1128.0)
	for rock in fragments:
		rock.queue_free()
	fragments.clear()
	door.position.y=1.72
	sleeper.position=Vector3(1102.44,1.37,-1.29)
	sleeper.rotation=Vector3(-.13,0,PI/2)
	nightmare.position=Vector3(1102.2,.06,-2.27)
	portal_frame.hide()
	mouth.hide()
	bedside_mother.hide()
	linked_arm.hide()
	bedside_mother.get_node("ArmLeft").show()
	hall_door.rotation.y=0.0
	morning_lamp.light_energy=0
	awake_mother.show()
	for mesh in mother_shell: mesh.transparency=0.0
	for mesh in mother_bones: mesh.transparency=0.0
	awake_mother.scale=Vector3.ONE
	awake_mother.rotation.y=PI
	skeletal_mother.hide()
	skeletal_mother.scale=Vector3.ONE
	dawn_light.light_energy=4.6
	for shadow in rising:
		shadow.hide()
		shadow.position.y=-3.4
