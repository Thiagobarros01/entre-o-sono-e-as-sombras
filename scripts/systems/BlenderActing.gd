extends Node
## Curvas Bézier amostradas nos .blend. Aplica somente os eixos de atuação.
var bank={}
var current={}
var missing=[]
var plays={}

func register(id,model):
	var data=JSON.parse_string(FileAccess.get_file_as_string("res://assets/animations/"+id+".json"))
	var nodes=[]
	for joint in data.nodes:
		var pivot=model.find_child(joint,true,false)
		if pivot==null:
			missing.append(joint)
			push_error("Pivô ausente: "+joint)
		nodes.append(pivot)
	bank[id]=[data,nodes]

func play(id,clip,rate=1.0):
	current[id]=[clip,0.,rate]
	plays[clip]=plays.get(clip,0)+1

func clear():
	for id in current:
		apply_pose(id,0.,1.)
	current.clear()

func apply_pose(id,frame,mix_weight):
	var data=bank[id][0]
	var nodes=bank[id][1]
	var keys=data.clips[current[id][0]]
	var a=mini(int(frame),keys.size()-1)
	var b=mini(a+1,keys.size()-1)
	for i in nodes.size():
		var bone=nodes[i]
		if not bone:continue
		var angle=lerpf(keys[a][i],keys[b][i],frame-a)
		bone.rotation.z=lerpf(bone.rotation.z,angle,mix_weight)
	var y=lerpf(keys[a][-1],keys[b][-1],frame-a)
	nodes[0].position.y=lerpf(nodes[0].position.y,y,mix_weight)

func _physics_process(dt):
	for id in current.keys():
		var action=current[id]
		var data=bank[id][0]
		var last=data.clips[action[0]].size()-1.
		action[1]+=dt*data.fps*action[2]
		var f=minf(action[1],last)
		var mix_weight=smoothstep(0,4,f)*(1.-smoothstep(last-8,last,f))
		if id=="Child" and action[0]=="recoil":
			mix_weight*=1.-smoothstep(0,4,absf(get_parent().player.velocity.x))*.63
		apply_pose(id,f,mix_weight)
		if f>=last:
			current.erase(id)
			for bone in bank[id][1]:
				if bone and bone.name.begins_with("Knuckle"):bone.rotation.z=0
