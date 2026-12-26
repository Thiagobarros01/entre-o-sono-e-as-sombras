extends Node3D
var clips={}
var voices=[]
var index=0
var rain=AudioStreamPlayer.new()
var next_drag=0.0
var next_breath=0.0
var thunder=5.18
var levels={"heavy":-3,"step":-10,"creak":-9,"voice":-7,"metal":-13,"breath":-16,"drag":-13,"thunder":-7}
func _ready():
	for key in levels:clips[key]=load("res://assets/audio/"+key+".wav")
	for i in 14:
		var voice=AudioStreamPlayer3D.new()
		add_child(voice)
		voices.append(voice)
	add_child(rain)
	rain.stream=load("res://assets/audio/storm.wav")
	rain.stream.loop_mode=AudioStreamWAV.LOOP_FORWARD
	rain.stream.loop_end=int(rain.stream.get_length()*rain.stream.mix_rate)
	rain.volume_db=-18
	if DisplayServer.get_name()!="headless":rain.play()
func play_at(key,at):
	var node=voices[index]
	index=(index+1)%voices.size()
	node.stop()
	node.position=at
	node.stream=clips[key]
	node.volume_db=levels[key]
	node.unit_size=5
	node.max_distance=27
	node.pitch_scale=randf_range(.86,1.06)
	if DisplayServer.get_name()!="headless":node.play()
func _process(dt):
	var p=get_parent().player
	next_drag-=dt
	next_breath-=dt
	thunder-=dt
	if thunder<=0:
		thunder+=TAU/.68
		play_at("thunder",p.position+Vector3(-4,3,-4))
	if next_drag<0 and p.grabbed and absf(p.velocity.x)>.1:
		next_drag=.53
		play_at("drag",p.position)
	if next_breath<0 and (p.fear>.33 or p.hidden or p.velocity.x>4):
		next_breath=2.14
		play_at("breath",p.position)
	rain.volume_db=lerpf(rain.volume_db,-29 if p.hidden else (-17 if p.position.x<6 else -23),dt*3)

func stop_all():
	rain.stop()
	for voice in voices:voice.stop()
func _exit_tree():
	stop_all()
