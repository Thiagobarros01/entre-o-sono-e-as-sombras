extends Node3D
## A mesma fibra aparece nos dois extremos da casa.
var room
var mobile
var clocks=[]
var branches=[]
var chandeliers=[]
var curtains=[]
var seconds=0.0
var hinges={}
var swing_time=0.0
var active=null
var glass=ShaderMaterial.new()

func setup(house):
	room=house
	glass.shader=preload("res://shaders/storm.gdshader")
	glass.set_shader_parameter("dirt",preload("res://assets/textures/glass.png"))
	for obj in room.props:
		if obj.has_node("Veneziana") and obj.position.z<0:
			var pivot=Node3D.new()
			obj.add_child(pivot)
			pivot.position=Vector3(1,1.57,.455)
			for mesh in obj.find_children("*","MeshInstance3D"):
				if mesh.position.x>0 and mesh.position.z>.44:
					mesh.reparent(pivot,true)
				elif mesh.name=="Fundo":mesh.material_override=room.mats["coal"]
			hinges[snappedf(obj.position.x,.5)]=pivot
	for w in room.windows:
		for mesh in w.find_children("*","MeshInstance3D"):
			if mesh.name.begins_with("Chuva"):mesh.material_override=glass
			if mesh.name.begins_with("Cortina"):curtains.append(mesh)
		var branch=room.place("Blackthorn",w.position.x,1.38,-1.899)
		branch.scale.z=.12
		if branches.size()%2:branch.rotation.y=PI
		branches.append(branch)
	mobile=room.place("Mobile",-3.38,4.35,-.26,.88)
	for x in [-1.98,52.05]:room.place("Thread",x,0,0,.88)
	for x in [1.51,10.73,20.5,35.5,45.35]:
		room.place("Letters",x,0,.39,1.05)
	for x in [7.54,38.14]:
		var cabinet=room.place("Longcase",x,0,-1.37)
		room.place("Clock",x,3.58,-.93,.85)
		clocks.append(cabinet.get_node("Pendulum"))
	for entry in [[-4.93,2.68,.96],[.98,2.28,.39],[2.1,2.08,.46],[4.7,4.97,.69],[11.95,2.6,.57],[20.58,3.54,.74],[20.23,2.27,.45],[28.6,4.94,.83],[36.82,3.31,.8],[47.34,3.6,.69],[48.78,4.41,.94],[49.21,3.06,.52]]:
		var photo=room.place("Portrait",entry[0],entry[1],-1.92,entry[2])
		photo.rotation.z=.18*sin(entry[0]*2.83)
	for x in [19.6,34.6,45,57,62]:
		chandeliers.append(room.place("Chandelier",x,4.25 if x<54 else 1.35,1.42 if x<54 else -2.72,.71 if x<54 else 1.12))
	# Sucessão de lances além da balaustrada principal.
	for i in range(3):
		var flight=room.place("Stairs",64.2 if i%2==0 else 54.0,-4.6-i*4.8,-5-i*3,.81)
		flight.rotation.y=PI if i%2==0 else 0
	for x in [53.7,59.6,65.5]:
		room.place("Door",x,-11.7,-10,2.91)
		room.place("Arch",x,-9.2,-7.38,1.9)

func swing(x):
	if not hinges.has(float(x)):return
	if active:active.rotation.y=0
	active=hinges[float(x)]
	swing_time=.79

func _process(dt):
	if active:
		swing_time=maxf(0,swing_time-dt)
		active.rotation.y=.96*smoothstep(0,.31,swing_time)*(1-smoothstep(.52,.79,swing_time))
		if swing_time<=0:active=null
	seconds+=dt
	var t=seconds
	for b in branches:b.rotation.z=.047*sin(t*1.7+b.position.x)+.015*sin(4.3*t)
	for c in curtains:
		c.rotation.z=.019*sin(1.4*t+c.position.x*2)
	mobile.rotation.y=t*.31
	mobile.rotation.z=.062*sin(t*1.7)
	for i in clocks.size():
		clocks[i].rotation.z=sin(t*2.68+i*.83)*.118
	for c in chandeliers:
		c.rotation.z=.054*sin(t*1.51+c.position.x)
		c.rotation.y=.18*sin(t*.81)
