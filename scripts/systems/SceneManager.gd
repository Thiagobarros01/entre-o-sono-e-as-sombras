extends Node3D
var player
var cam
var bindings={"left":[KEY_A,KEY_LEFT],"right":[KEY_D,KEY_RIGHT],"up":[KEY_W,KEY_UP],"down":[KEY_S,KEY_DOWN],"jump":[KEY_SPACE],"run":[KEY_SHIFT],"duck":[KEY_CTRL],"use":[KEY_E]}
func bind():
	for key in bindings:
		if not InputMap.has_action(key): InputMap.add_action(key)
		InputMap.action_erase_events(key)
		for code in bindings[key]:
			var ev=InputEventKey.new()
			ev.physical_keycode=code
			InputMap.action_add_event(key,ev)

func solid(at,size):
	var b=StaticBody3D.new()
	add_child(b)
	b.position=at
	var c=CollisionShape3D.new()
	c.shape=BoxShape3D.new()
	c.shape.size=size
	b.add_child(c)
	return b

var room
var lights
var fx
var gate
var fill
const SPAWN=[-2.0,19.14,31.65,89.,109.4,142.42,162.89,190.39,244.,605.,630.5,650.5,671.,755.,833.,871.,949.,962.,986.,1030.,1063.,1094.,1128.,1197.8]
var lower=preload("res://scripts/systems/LowerFloor.gd").new()
var dream=preload("res://scripts/systems/DreamChapter.gd").new()
var nightmare=preload("res://scripts/systems/NightmareThree.gd").new()
var final_room=preload("res://scripts/systems/SleepFinale.gd").new()
var dawn=preload("res://scripts/systems/BeforeDawn.gd").new()
var nursery=preload("res://scripts/systems/EmptyNursery.gd").new()
var underhouse=preload("res://scripts/systems/Underhouse.gd").new()
var acting=preload("res://scripts/systems/BlenderActing.gd").new()
var atrium=preload("res://scripts/systems/Atrium.gd").new()
var checkpoint=0
var ai=preload("res://scripts/monsters/MonsterAI.gd").new()
var interact=preload("res://scripts/interactions/InteractionSystem.gd").new()
var save=preload("res://scripts/systems/SaveSystem.gd").new()
var delay=0.0
var finale=0.0
var defaults
var menu
var audio
var testing=false
var captured=0
func _ready():
	defaults=bindings.duplicate(true)
	if not testing:bindings=save.read("keys",bindings)
	bind()
	solid(Vector3(24,-.25,0),Vector3(60,.5,4))
	player=preload("res://scenes/player/Player.tscn").instantiate()
	add_child(player)
	player.position=Vector3(-2,.01,0)
	cam=Camera3D.new()
	cam.set_script(preload("res://scripts/systems/CameraController.gd"))
	add_child(cam)
	cam.actor=player
	room=preload("res://scripts/systems/House.gd").new()
	add_child(room)
	room.finish(player)
	lights=preload("res://scripts/systems/LightingManager.gd").new()
	add_child(lights)
	var layer=CanvasLayer.new()
	add_child(layer)
	fx=ColorRect.new()
	layer.add_child(fx)
	fx.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	fx.mouse_filter=Control.MOUSE_FILTER_IGNORE
	fx.material=ShaderMaterial.new()
	fx.material.shader=preload("res://shaders/film.gdshader")
	fill=OmniLight3D.new()
	add_child(fill)
	fill.light_color=Color("ffd6ae")
	fill.light_energy=1.14
	fill.omni_range=2.22
	gate=solid(Vector3(6.15,2,0),Vector3(.28,4,2))
	interact.puzzle.setup(self)
	ai.setup(self)
	player.foot.connect(foot)
	audio=preload("res://scripts/systems/AudioManager.gd").new()
	add_child(audio)
	add_child(lower)
	lower.setup(self)
	add_child(dream)
	dream.setup(self)
	add_child(nightmare)
	nightmare.setup(self)
	add_child(underhouse)
	underhouse.game=self
	underhouse.build()
	add_child(nursery)
	nursery.game=self
	nursery.build()
	add_child(dawn)
	dawn.game=self
	dawn.build()
	add_child(final_room)
	final_room.game=self
	final_room.build()
	add_child(acting)
	acting.register('Child',player.model)
	acting.register('Mother',room.mother)
	add_child(atrium)
	atrium.setup(self)
	restart(0)
	if not testing:
		menu=preload("res://ui/Menu.gd").new()
		add_child(menu)

func restart(cp):
	checkpoint=cp
	acting.clear()
	player.position=Vector3(SPAWN[cp],.01,0)
	player.velocity=Vector3.ZERO
	player.frozen=false
	player.hidden=false
	player.dying=false
	player.grabbed=false
	player.face=1
	player.fear=0
	player.turn=0
	player.step=0
	player.stride=0
	player.airborne=0
	player.gaze=0
	player.previous_speed=0
	player.lean=0
	player.landing=0
	player.crouch=false
	player.reach=0
	player.climb=0
	player.conceal=0
	player.waking=1.22 if cp==0 else 0
	player.model.visible=true
	player.model.position=Vector3.ZERO
	player.model.rotation=Vector3.ZERO
	player.pose(0.0,0.0)
	if cp==0:player.position=Vector3(-2,.65,-.63)
	delay=0
	finale=0
	cam.ending=0
	cam.impact=0
	cam.v_offset=0
	cam.position=Vector3(player.position.x+1,3.02,7.45)
	cam.rotation.x=-.147
	fill.position=player.position+Vector3(.64,1.42,1.16)
	room.dressing.seconds=0.0 if cp==0 else 9.0
	room.memory.reset(cp)
	dream.reset(cp)
	nightmare.reset(cp)
	underhouse.reset(cp)
	nursery.reset(cp)
	dawn.reset(cp)
	final_room.reset(cp)
	lights.reveal=0
	room._process(0)
	lights._process(0)
	ai.reset(cp)
	lower.reset(cp)
	atrium.reset(cp)
	interact.door_open=cp>0
	room.hinge.rotation.y=-.16 if cp>0 else -1.36
	gate.position.y=-6 if cp>0 else 2
	interact.puzzle.move_to(15 if cp>0 else 12)
	fx.material.set_shader_parameter("fade",0.0)

func foot(power):
	cue("step",player.position)
	if checkpoint<3:ai.hear(player.position.x,power)
func cue(id,at):
	audio.play_at(id,at)
func capture():
	captured+=1
	player.dying=true
	player.frozen=true
	delay=1.6
func mark(cp):
	checkpoint=cp
	if cp==1:lights.reveal=1.3
	if cp>0:cue("metal",player.position)
	if not testing:
		if cp==0:
			save.write("keys_found",0)
			save.write("keepsakes",0)
		save.write("checkpoint",cp)
func _physics_process(dt):
	fill.position=player.position+(Vector3(.24,.38,.74) if player.crouch else Vector3(.64,1.42,1.16))
	fx.material.set_shader_parameter("fear",player.fear)
	fx.material.set_shader_parameter("bars",.031+.039*maxf(cam.ending,player.waking*.81))
	fill.light_energy=.085 if player.hidden else (.33 if player.crouch else .94)
	if delay>0:
		delay-=dt
		ai.pose(dt,0)
		fx.material.set_shader_parameter("fade",1-smoothstep(0,1.4,delay))
		if delay<=0:restart(checkpoint)
		return
	if checkpoint==8:
		atrium.tick(dt)
		return
	if checkpoint>=3:
		if checkpoint==7 and not lower.ending.complete:
			lower.tick(dt)
			return
		if checkpoint>=13:
			if checkpoint>=21:
				final_room.tick(dt)
				return
			if checkpoint>=19:
				dawn.tick(dt)
				return
			if checkpoint>=17:
				nursery.tick(dt)
				return
			if checkpoint>=15:
				underhouse.tick(dt)
				return
			nightmare.tick(dt)
			return
		if checkpoint>=9:
			dream.tick(dt)
			return
		lower.tick(dt)
		return
	if player.waking<=0 and player.climb<=0:interact.tick(self,dt)
	var x=player.position.x
	if checkpoint==0 and x>18.81:mark(1)
	if checkpoint==1 and x>31.6:mark(2)
	ai.tick(dt)
	if x>=53.25 or finale>0:
		finale+=dt
		cam.ending=smoothstep(0,4.4,finale)
		player.frozen=true
		player.velocity.x=1.54 if x<61 else 0.0
		fx.material.set_shader_parameter("fade",smoothstep(4.6,6.6,finale))
		if finale>=6.8:
			restart(8)
			mark(8)
			atrium.switched=true
			atrium.transit=.48
			player.frozen=true
			fx.material.set_shader_parameter("fade",1.)
