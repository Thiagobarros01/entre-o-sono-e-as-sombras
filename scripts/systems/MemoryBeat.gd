extends Node3D
## O vidro guarda a marca da mão só até o jogador passar.
var game
var imprint
var train
var finger_nodes=[]
var age=-1.0
var heard=false
var train_x=0.0
var toy_time=0.0

func setup(owner_game, toy):
	game=owner_game
	train=toy
	train_x=toy.position.x
	imprint=game.room.place("Imprint",10,2.75,-1.88,1.2)
	game.room.props.erase(imprint)
	imprint.scale.z=.085
	var ink=StandardMaterial3D.new()
	ink.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
	ink.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
	ink.albedo_color=Color(.018,.036,.038,.91)
	for mesh in imprint.find_children("*","MeshInstance3D"):
		mesh.material_override=ink
		mesh.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	for i in 5:finger_nodes.append(imprint.get_node("Digit"+str(i)))
	reset(0)

func reset(checkpoint):
	age=-1.0 if checkpoint==0 else 9.0
	heard=false
	imprint.visible=false
	train.position.x=train_x
	toy_time=0

func _physics_process(dt):
	if game.player.waking<=0:
		toy_time+=dt
		train.position.x=train_x+smoothstep(.26,2.17,toy_time)*1.37
		if toy_time>.35 and not heard:
			heard=true
			if game.checkpoint==0:game.cue("creak",train.position)
	if age<0 and game.player.position.x>8.18:
		age=0
		game.cue("heavy",imprint.position)
		game.lights.reveal=1.3
		game.cam.impact=.077
	if age<0 or age>=3.2:return
	age+=dt
	var pressure=smoothstep(0,.21,age)*(1-smoothstep(1.54,3.12,age))
	imprint.visible=pressure>.002
	imprint.position.y=.61+pressure*2.58
	imprint.position.x=9.69+.34*sin(age*1.8)
	imprint.rotation.z=-.19+.11*sin(age*2.7)
	for i in 5:
		finger_nodes[i].rotation.z=(i-2)*(.17*(1-pressure)+.062*sin(age*5+i*.72))
