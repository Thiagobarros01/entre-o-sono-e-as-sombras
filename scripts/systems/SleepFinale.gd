extends Node3D

const Scenery = preload("res://scripts/systems/SleepFinaleArt.gd")
const ARRIVAL := 1094.0
const ESCAPE_START := 1128.0
const WAKE := 1197.8
const PORTRAITS := [1110.0,1112.05,1114.1]
const SWITCHES := [1120.0,1122.0,1124.0,1126.0,1128.0]
const SYMBOLS := ["○","◇","✦"]

enum Stage { PORTRAIT, LAMPS, LEVITATION, ESCAPE, PORTAL, WAKE, END }

var game
var scenery := Scenery.new()
var stage := Stage.PORTRAIT
var clock := 0.0
var seed_value := 0
var portrait_state := [0,0,0]
var portrait_goal := [0,0,0]
var lamp_state := 0
var lamp_goal := 0
var dials: Array[Label3D] = []
var blueprints: Array[Label3D] = []
var switches: Array[Label3D] = []
var circuit: Array[Label3D] = []
var instruction: Label3D
var dialogue: Label
var speech: AudioStreamPlayer
var spoken := 0
var roared := false
var true_waking := false
var hand_reveal := 0.0
var held_hand := Vector3.ZERO
var roar_trail: AudioStreamPlayer3D
var frontier := 1120.5
var tile_index := 0
var crumble_clock := 0.0
var portal_origin := Vector3.ZERO
var finished := false

func build() -> void:
	add_child(scenery)
	scenery.game=game
	scenery.build()
	for x in PORTRAITS:
		var plinth := Vector3(x,.45,.57)
		scenery.box(self,plinth,Vector3(.62,.9,.5),scenery.cloth)
		scenery.box(self,plinth+Vector3(0,.44,.075),Vector3(.78,.20,.55),scenery.brass)
		dials.append(symbol(Vector3(x,1.21,.94),36))
		blueprints.append(symbol(Vector3(x,2.09,-2.43),66))
	for x in SWITCHES:
		scenery.box(self,Vector3(x,.46,.55),Vector3(.61,.92,.46),scenery.stones)
		switches.append(symbol(Vector3(x,1.14,.89),36))
		circuit.append(symbol(Vector3(x,2.16,-2.36),55))
	instruction=symbol(Vector3(1112.0,2.87,-2.30),30)
	var layer := CanvasLayer.new()
	layer.layer=6
	add_child(layer)
	var panel := CenterContainer.new()
	layer.add_child(panel)
	panel.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
	panel.offset_top=-117
	panel.offset_bottom=-42
	panel.mouse_filter=Control.MOUSE_FILTER_IGNORE
	dialogue=Label.new()
	dialogue.add_theme_font_size_override("font_size",26)
	dialogue.add_theme_color_override("font_outline_color",Color("#151221"))
	dialogue.add_theme_constant_override("outline_size",7)
	dialogue.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	panel.add_child(dialogue)
	speech=AudioStreamPlayer.new()
	add_child(speech)
	speech.volume_db=-5
	roar_trail=AudioStreamPlayer3D.new()
	add_child(roar_trail)
	var trail := (load("res://assets/audio/finale_roar_trail.wav") as AudioStreamWAV).duplicate() as AudioStreamWAV
	trail.loop_mode=AudioStreamWAV.LOOP_FORWARD
	trail.loop_end=roundi(trail.get_length()*trail.mix_rate)
	roar_trail.stream=trail
	roar_trail.unit_size=6.0
	roar_trail.max_distance=28.0
	reset(0)

func symbol(at: Vector3, size: int) -> Label3D:
	var label := Label3D.new()
	add_child(label)
	label.position=at
	label.font_size=size
	label.pixel_size=.012
	label.outline_size=4
	label.outline_modulate=Color("#201928")
	return label

func new_puzzle_seed() -> void:
	seed_value=randi_range(1,2147483646)
	if not game.testing:
		game.save.write("chapter_seven_seed",seed_value)

func shuffle_puzzles() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed=seed_value
	var turns := [0,0,0]
	while turns[0]+turns[1]+turns[2]<3:
		for i in range(3):
			turns[i]=rng.randi_range(0,2)
	for i in range(3):
		portrait_goal[i]=rng.randi_range(0,2)
		portrait_state[i]=posmod(portrait_goal[i]-turns[i]-turns[(i+2)%3],3)
	lamp_goal=rng.randi_range(1,30)
	lamp_state=lamp_goal
	var shuffled := [0,1,2,3,4]
	for i in range(4,0,-1):
		var pick := rng.randi_range(0,i)
		var value: int=shuffled[pick]
		shuffled[pick]=shuffled[i]
		shuffled[i]=value
	for i in range(rng.randi_range(3,4)):
		lamp_state ^= toggle_mask(shuffled[i])

func toggle_mask(i: int) -> int:
	return (1 << i) | (1 << ((i+1)%5)) | (1 << ((i+4)%5))

func update_panel() -> void:
	for i in range(3):
		dials[i].text=SYMBOLS[portrait_state[i]]
		blueprints[i].text=SYMBOLS[portrait_goal[i]]
		dials[i].modulate=Color("#d9b98d") if portrait_state[i]==portrait_goal[i] else Color("#bfa3de")
	for i in range(5):
		switches[i].text="●" if (lamp_state & (1<<i))!=0 else "○"
		circuit[i].text="●" if (lamp_goal & (1<<i))!=0 else "○"
		switches[i].modulate=Color("#ffd6a0") if (lamp_state & (1<<i))!=0 else Color("#b8a5c9")
	instruction.text="Os discos giram em pares" if stage==Stage.PORTRAIT else "Cada chave muda três luzes"
	instruction.position.x=1112.0 if stage==Stage.PORTRAIT else 1124.0
	for label in dials+blueprints:
		label.visible=stage==Stage.PORTRAIT
	for label in switches+circuit:
		label.visible=stage==Stage.LAMPS
	instruction.visible=stage==Stage.PORTRAIT or stage==Stage.LAMPS

func reset(cp: int) -> void:
	clock=0.0
	finished=false
	spoken=0
	roared=false
	true_waking=false
	hand_reveal=0.0
	roar_trail.stop()
	tile_index=0
	crumble_clock=0
	frontier=1121.0
	dialogue.text=""
	speech.stop()
	scenery.reset()
	stage=Stage.PORTRAIT
	if cp>=21:
		if not game.testing:
			seed_value=int(game.save.read("chapter_seven_seed",seed_value))
		if seed_value==0:
			new_puzzle_seed()
		shuffle_puzzles()
	if cp==22:
		stage=Stage.LEVITATION
		game.player.frozen=true
	if cp==23:
		stage=Stage.WAKE
		game.player.frozen=true
		game.player.model.rotation.z=PI/2.0
		game.player.model.position.y=1.09
	update_panel()

func enter() -> void:
	new_puzzle_seed()
	game.restart(21)
	game.mark(21)

func tick(dt: float) -> void:
	var player=game.player
	var x: float=player.position.x
	clock+=dt
	game.fill.light_color=Color("#b9b1eb") if stage<Stage.WAKE else Color("#ffcab1")
	game.fill.light_energy=1.36
	game.fill.omni_range=4.6
	if stage<=Stage.LEVITATION:
		scenery.nightmare_head.rotation.y=clampf((x-1102.2)*.10,-.53,.58)
		scenery.nightmare_head.rotation.x=.18+.05*sin(clock*1.31)
		scenery.nightmare_head.rotation.z=-.10
	match stage:
		Stage.PORTRAIT, Stage.LAMPS:
			if Input.is_action_just_pressed("use"):
				interact(x)
		Stage.LEVITATION:
			scenery.open_mouth(smoothstep(.88,1.22,clock)*(1.0-smoothstep(2.66,3.05,clock)))
			if not roared and clock>1.02:
				roared=true
				game.cue("finale_roar",scenery.nightmare_head.global_position)
				game.cam.impact=.27
			scenery.sleeper.position.y=1.37+1.62*smoothstep(.25,2.1,clock)
			scenery.sleeper.position.z=lerpf(-1.29,.15,smoothstep(.25,2.0,clock))
			scenery.sleeper.rotation.z=PI/2-.23*smoothstep(.3,2.1,clock)
			scenery.nightmare.position.y=-1.25*smoothstep(1.30,2.35,clock)
			scenery.door.position.y=lerpf(1.72,5.55,smoothstep(.63,2.2,clock))
			if clock>=3.05:
				stage=Stage.ESCAPE
				frontier=minf(1121.0,player.position.x-8.0)
				clock=0.0
				player.frozen=false
				scenery.portal_frame.show()
				game.cam.position=Vector3(player.position.x+.8,3.6,8.55)
				roar_trail.position=Vector3(player.position.x-5.0,1.6,-1.0)
				roar_trail.volume_db=-9.0
				roar_trail.play()
				game.cue("finale_collapse",player.position)
		Stage.ESCAPE:
			escape(dt,x)
		Stage.PORTAL:
			roar_trail.volume_db=lerpf(-8.0,-42.0,smoothstep(.25,1.3,clock))
			player.position=portal_origin.lerp(Vector3(1187.6,1.12,0),smoothstep(0.0,1.30,clock))
			game.fx.material.set_shader_parameter("fade",smoothstep(.26,1.28,clock))
			if clock>=1.34:
				game.restart(23)
				game.mark(23)
				game.fx.material.set_shader_parameter("fade",1.0)
		Stage.WAKE:
			cutscene()
		Stage.END:
			if not game.testing and Input.is_action_just_pressed("use"):
				game.menu.home()

func interact(x: float) -> void:
	if stage==Stage.PORTRAIT:
		for i in range(3):
			if absf(x-PORTRAITS[i])>.83:
				continue
			portrait_state[i]=(portrait_state[i]+1)%3
			portrait_state[(i+1)%3]=(portrait_state[(i+1)%3]+1)%3
			game.cue("tick",Vector3(x,1.1,.6))
			if portrait_state==portrait_goal:
				stage=Stage.LAMPS
				game.cue("chime1",Vector3(x,1.1,.6))
			update_panel()
			return
	if stage==Stage.LAMPS:
		for i in range(5):
			if absf(x-SWITCHES[i])>.83:
				continue
			lamp_state ^= toggle_mask(i)
			game.cue("knock",Vector3(x,1.1,.6))
			if lamp_state==lamp_goal:
				stage=Stage.LEVITATION
				clock=0
				game.player.frozen=true
				game.mark(22)
				game.cue("vault_breath",scenery.sleeper.position)
			update_panel()
			return

func escape(dt: float, x: float) -> void:
	frontier+=dt*4.05
	roar_trail.position=Vector3(x-lerpf(7.1,3.1,smoothstep(1141.0,1186.0,x)),1.7,-.92)
	roar_trail.volume_db=lerpf(-11.0,-7.5,smoothstep(1134.0,1186.0,x))
	scenery.update_panels(x)
	if tile_index<scenery.tiles.size() and scenery.tiles[tile_index].position.x<frontier:
		scenery.discard(scenery.tiles[tile_index])
		tile_index+=1
		game.cam.impact=maxf(game.cam.impact,.10)
	crumble_clock-=dt
	if crumble_clock<=0:
		crumble_clock=4.45
		game.cue("finale_collapse",Vector3(maxf(frontier,x-6.5),.3,-.6))
	game.player.fear=lerpf(game.player.fear,.70,dt*2.4)
	if game.player.position.y < -1.7 or x<frontier-.55:
		roar_trail.stop()
		game.capture()
		return
	if x>=1186.4:
		stage=Stage.PORTAL
		clock=0
		portal_origin=game.player.position
		game.player.frozen=true
		game.cue("vault_dawn",Vector3(1186.7,1.1,0))

func speak(clip: String, text_line: String) -> void:
	dialogue.text=text_line
	speech.stream=load("res://assets/audio/finale_"+clip+".wav")
	speech.play()
	spoken+=1

func cutscene() -> void:
	if clock>=26.0:
		true_ending()
		return
	var player=game.player
	var sit := smoothstep(.45,2.15,clock)
	player.model.rotation.z=lerpf(PI/2,0.0,sit)
	player.model.position.y=1.09*(1.0-sit)
	player.model.position.z=-.87*(1.0-sit)
	player.model.rotation.y=-.44*sin(clock*3.2)*(1.0-smoothstep(2.45,3.75,clock))
	var walk := clampf((clock-3.25)*2.0,0,12.18)
	player.position.x=WAKE+walk
	if clock>3.25 and walk<12.18:
		player.velocity.x=2.0
	game.fx.material.set_shader_parameter("fade",maxf(1.0-smoothstep(.22,1.55,clock),smoothstep(22.1,25.8,clock)))
	if spoken==0 and clock>3.56:
		speak("call","Mãe!")
	elif spoken==1 and clock>6.7:
		speak("dream","Eu tive um sonho... Um sonho estranho.")
	elif spoken==2 and clock>11.15:
		speak("mother","Tá tudo bem, meu filho. Foi só um sonho.")
	elif spoken==3 and clock>18.23:
		speak("mother_break","E já pas... Já passou.")
		game.cue("vault_scrape",scenery.awake_mother.position)
	elif spoken==4 and clock>24.36:
		dialogue.text=""
		spoken+=1
	var turn := smoothstep(14.2,18.1,clock)
	var growth := smoothstep(17.55,22.95,clock)
	scenery.awake_mother.rotation.y=lerpf(PI,5.21,turn)
	scenery.awake_mother.scale=Vector3(.99-growth*.22,1.0+growth*.91,1.0-growth*.17)
	scenery.awake_mother.rotation.z=.12*sin(clock*5.3)*growth
	var molt := smoothstep(.09,.65,growth)
	var face_molt := smoothstep(.58,.92,growth)
	scenery.awake_mother.visible=face_molt<1.0
	scenery.skeletal_mother.visible=molt>0.0
	for mesh in scenery.mother_shell:
		mesh.transparency=face_molt if mesh in scenery.human_face else molt
	for mesh in scenery.mother_bones:
		mesh.transparency=1.0-(face_molt if mesh in scenery.monster_face else molt)
	scenery.contort_original(turn,growth,clock)
	scenery.dawn_light.light_energy=lerpf(4.6,.52,smoothstep(17.0,24.3,clock))
	for i in range(scenery.rising.size()):
		var rise := smoothstep(19.10+i*.39,21.83+i*.36,clock)
		var watcher := scenery.rising[i]
		watcher.visible=rise>0
		watcher.position.y=-3.35+rise*(4.32 if i==2 else 3.46)

func true_ending() -> void:
	var player=game.player
	var time := clock-26.0
	if not true_waking:
		true_waking=true
		scenery.reveal_mother()
		player.position=Vector3(WAKE,0.01,0)
		player.velocity=Vector3.ZERO
		game.cam.position=Vector3(WAKE+1,2.35,6.4)
	var sit := smoothstep(.43,1.80,time)
	player.position.x=WAKE+.73*smoothstep(2.04,3.38,time)
	player.model.rotation.z=lerpf(PI/2,0.0,sit)
	player.model.rotation.y=.19*sin(time*2.26)*(1.0-smoothstep(1.6,2.4,time))
	player.model.position.y=1.09*(1.0-sit)
	player.model.position.z=-.87*(1.0-sit)
	var approach := smoothstep(1.70,3.12,time)
	scenery.bedside_mother.position.x=lerpf(1200.54,1200.21,approach)
	scenery.bedside_mother.rotation.z=.12*approach
	game.fx.material.set_shader_parameter("fade",maxf(1.0-smoothstep(.16,1.24,time),smoothstep(10.1,11.55,time)))
	if spoken==5 and time>=1.85:
		speak("home","Estou aqui. Você está em casa.")
	elif spoken==6 and time>=6.64:
		dialogue.text=""
		spoken+=1
	if time>=4.82:
		hand_in_hand(player,time)
	if time>=11.68:
		stage=Stage.END
		finished=true
		if not game.testing:
			game.save.write("chapter_seven_finished",true)

func hand_in_hand(player: CharacterBody3D, time: float) -> void:
	var walk := smoothstep(4.92,9.18,time)
	var grip := smoothstep(4.82,5.35,time)
	var gait := (time-4.92)*7.6
	var stride := smoothstep(4.93,5.46,time)*(1.0-smoothstep(8.88,9.35,time))
	player.position.x=lerpf(WAKE+.73,1202.42,walk)
	player.velocity.x=stride*1.32
	player.step=gait*.86
	scenery.bedside_mother.position.x=lerpf(1200.21,1203.17,walk)
	scenery.bedside_mother.position.z=lerpf(.37,-.13,grip)
	scenery.bedside_mother.position.y=.018*absf(sin(gait))*stride
	scenery.bedside_mother.rotation.y=lerpf(-.70,1.18,grip)
	scenery.bedside_mother.rotation.z=.029*sin(gait)*stride
	scenery.bedside_mother.get_node("LegRight").rotation.x=.27*sin(gait)*stride
	scenery.bedside_mother.get_node("LegLeft").rotation.x=-.27*sin(gait)*stride
	scenery.hall_door.rotation.y=-.49*smoothstep(7.4,9.80,time)
	player.model.rotation.y=-.12
	player.reach=.28*grip
	var arm: Node3D=player.model.get_node("Body/ArmR")
	var elbow: Node3D=arm.get_node("ElbowR")
	arm.rotation.z=lerpf(arm.rotation.z,1.02,grip)
	elbow.rotation.z=lerpf(elbow.rotation.z,.41,grip)
	var hand := elbow.get_node_or_null("HandR") as Node3D
	held_hand=hand.global_position if hand!=null else elbow.to_global(Vector3(.028,-.17,.045))
	hand_reveal=smoothstep(8.13,9.05,time)
	scenery.morning_lamp.light_color=Color("#ffd4a9").lerp(Color("#a9b5d8"),hand_reveal*.64)
	if grip>.94:
		scenery.position_link(held_hand+Vector3(.048,.019,.019),hand_reveal)