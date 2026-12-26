extends Node3D
var mats={}
var memory=preload('res://scripts/systems/MemoryBeat.gd').new()
var dressing=preload('res://scripts/systems/SetDressing.gd').new()
var windows=[]
var doors=[]
var hinge
var chest
var mother
var shadow
var props=[]
func finish(obj):
	for mesh in obj.find_children("*","MeshInstance3D"):
		var src=mesh.get_active_material(0)
		if not src: continue
		var key=src.resource_name
		if not mats.has(key):
			var m=ORMMaterial3D.new()
			m.albedo_color=src.albedo_color.lerp(Color(.68,.75,.79),.24)
			m.albedo_color.a=1
			if key in ["skin","wool","rose","rust","plush","bone","linen","wood","oak","wall","gold","blue"]:
				m.albedo_color=src.albedo_color.lightened(.18)
			if key in ["hair","coal"]:m.albedo_color=src.albedo_color
			var tex="fabric"
			match key:
				"wood","oak": tex="wood"
				"wall": tex="wall"
				"ash": tex="wet"
				"glass": tex="glass"
				"gold","iron": tex="rust"
				"rust","paint": tex="toy"
				"bone": tex="concrete"
			var path="res://assets/textures/"+tex
			m.albedo_texture=load(path+".png")
			m.orm_texture=load(path+"_orm.png")
			m.normal_enabled=true
			m.normal_texture=load(path+"_n.png")
			m.normal_scale=.29
			m.uv1_triplanar=true
			m.uv1_scale=Vector3.ONE*(.35 if tex in ["wood","wall"] else 1.5)
			if key in ["glass","lamp"]:
				m.emission_enabled=true
				m.emission=Color("649aba") if key=="glass" else Color("ffae56")
				m.emission_texture=m.albedo_texture
				m.emission_energy_multiplier=0.58
			mats[key]=m
		mesh.material_override=mats[key]
func place(id,x,y,z,s=1.0,rot=0.0):
	var obj=load("res://assets/models/"+id+".glb").instantiate()
	add_child(obj)
	obj.position=Vector3(x,y,z)
	obj.scale=Vector3.ONE*s
	obj.rotation.y=rot
	finish(obj)
	props.append(obj)
	return obj
func _ready():
	for i in range(-2,12):
		var p=place("Panel",i*6+3,0,-2.21)
		if i>=9:
			p.position.y=-12
			p.position.z=-11
			place("Panel",i*6+3,-5,-11)
			place("Panel",i*6+3,2,-11)
	for x in [-1,10,27,40,52.05]:
		windows.append(place("Window",x,0,-1.96))
		var ray=MeshInstance3D.new()
		ray.mesh=QuadMesh.new()
		ray.mesh.size=Vector2(5.8,5.4)
		ray.position=Vector3(x+.82,2.67,-.19)
		ray.rotation.x=-.47
		var mat=ShaderMaterial.new()
		mat.shader=preload("res://shaders/beam.gdshader")
		ray.material_override=mat
		ray.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(ray)
	place("Bed",-2.93,0,-1.21)
	place("Rabbit",-3.12,.71,-.83,.94,-.22)
	var toy=place("Train",-.68,0,.42,.84,-.36)
	place("Train",3.16,0,-.34,.57,.48)
	place("Wardrobe",3.97,0,-1.46,1.17)
	place("Clock",1.99,3.2,-1.79,.71)
	shadow=place("Child",.4,1.37,-1.69,1.75)
	shadow.scale.z=.021
	var dark=StandardMaterial3D.new()
	dark.albedo_color=Color("10141b")
	for m in shadow.find_children("*","MeshInstance3D"):m.material_override=dark
	hinge=Node3D.new()
	add_child(hinge)
	hinge.position=Vector3(5.85,0,-1.71)
	var leaf=place("Door",1.5,0,0,.91)
	props.erase(leaf)
	leaf.reparent(hinge,false)
	hinge.rotation.y=-1.36
	for x in [15,19,24.6,31,35,45.5]:
		var door=place("Door",x,0,-1.92,1.04,0.0)
		doors.append(door)
	for x in [3,13,22]:place("Shade",x,5.67 if x==22 else 3.67,-.51,.9)
	for x in [22,29.5,42,51]:place("Wardrobe",x,0,-1.29,1.23)
	place("Wardrobe",-5.92,-.33,2.62,.83,-.32)
	chest=place("Chest",12,0,0)
	for x in [16.33,17.62]:
		for y in [0,.82]:place("Chest",x,y,0)
	for x in [37,43.5]:place("Chest",x,0,0,.89)

	place("Rabbit",52.1,0,.16,1.09,-.7)
	place("Stairs",54.275,0,0)

	for x in [-5,18.9,32,46.1,53.6]:place("Arch",x,0,0)
	for x in [-4.86,7.15,17.92,33,42.34,50.9]:
		place("Fern",x,-.49,2.15,1.02)
	for x in [-7.1,17.8,32.7,44.91]:place("Library",x,0,-1.32,1.51)
	place("Desk",49,0,0)
	place("Fern",49,2.67,0,1.56)
	place("Fern",.15,1.28,-1.35,.72)
	place("Train",7.82,0,-.71,1.26,-.38)
	mother=place("Mother",29,0,-.52,1,PI)
	add_child(dressing)
	dressing.setup(self)
	add_child(memory)
	memory.setup(get_parent(),toy)
func _process(_dt):
	var seconds=dressing.seconds
	shadow.position.x=-1.0+sin(seconds*.72)*.93
	shadow.scale.y=1.65+.45*smoothstep(2.2,5.5,seconds)
	shadow.position.x-=smoothstep(6.36,7.8,seconds)*2.47
	shadow.get_node("Body/ArmR").rotation.z=.82+.74*sin(seconds*.75)
	shadow.get_node("Body/Head").rotation.z=.3*sin(seconds*.9)
	for p in props:
		p.visible=absf(p.position.x-get_viewport().get_camera_3d().position.x)<(19 if p.position.z< -3 else 11.8)
	shadow.visible=shadow.visible and seconds<7.8
