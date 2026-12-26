extends Node
const BASE=[316.,398.,480.]
const DOORS=[248.,258.,268.]
var game
var pieces=preload("res://scripts/systems/AtriumSets.gd").new()
var puzzles=preload("res://scripts/interactions/AtriumLocks.gd").new()
var watcher=preload("res://scripts/monsters/Watcher.gd").new()
var wing=-1
var mask=0
var keepsakes=0
var held=false
var transit=0.
var destination=0.
var next_wing=-1
var switched=false
var taking=0.
var time=0.
var warning=false
var built=false

func setup(g):
	game=g
	watcher.setup(g)
	puzzles.game=g
	puzzles.pieces=pieces

func reset(cp):
	if cp==0:
		mask=0
		keepsakes=0
	if cp==8 and not built:
		pieces.setup(game)
		built=true
	if not built:return
	for item in pieces.keys+pieces.reward+pieces.clues:item.visible=false
	for trio in pieces.rings:
		for item in trio:item.visible=false
	if cp!=8:return
	if not game.testing:
		mask=int(game.save.read("keys_found",0))&7
		keepsakes=int(game.save.read("keepsakes",0))&7
	wing=-1
	held=false
	time=0
	transit=0
	taking=0
	watcher.reset()
	puzzles.reset(mask)
	for i in 4:
		pieces.gates[i].position.y=4.7 if i<3 and puzzles.solved[i] else 0.
		pieces.bars[i].position.y=pieces.gates[i].position.y+2.
	show_state()

func remember():
	if game.testing:return
	game.save.write("keys_found",mask)
	game.save.write("keepsakes",keepsakes)

func show_state():
	for i in 3:
		var found=bool(mask&(1<<i))
		pieces.keys[i].visible=wing==i and not found and not held
		pieces.clues[i].visible=wing<0 and found
		pieces.reward[i].visible=wing==i and not (keepsakes&(1<<i))
		pieces.pins[i].light_energy=1.7 if found else .03
		for j in 3:pieces.rings[i][j].visible=wing<0 and puzzles.seal[i]==j

func travel(id,x):
	if transit>0:return
	next_wing=id
	destination=x
	transit=.96
	switched=false
	game.player.frozen=true
	game.player.velocity=Vector3.ZERO
	game.cue("creak",game.player.position)

func change(dt):
	transit=maxf(0.,transit-dt)
	var fade=1.-smoothstep(.04,.48,absf(transit-.48))
	game.fx.material.set_shader_parameter("fade",fade)
	if transit<=.48 and not switched:
		switched=true
		if next_wing==-2:
			game.restart(3)
			game.mark(3)
			game.fx.material.set_shader_parameter("fade",1.)
			return
		if next_wing!=wing:
			if held and wing>=0:
				mask|=1<<wing
				remember()
			held=false
			watcher.reset()
			warning=false
		wing=next_wing
		game.player.position=Vector3(destination,.02,0)
		game.cam.position=Vector3(destination+.71,3.02,7.45)
		game.player.velocity=Vector3.ZERO
		show_state()
	if transit<=0:game.player.frozen=false

func tick(dt):
	time+=dt
	if transit>0:
		change(dt)
		return
	puzzles.tick(dt)
	var p=game.player
	var x=p.position.x
	var use=Input.is_action_just_pressed("use") and p.is_on_floor()
	if wing<0:
		for i in 3:
			if use and absf(x-DOORS[i])<1.47:
				travel(i,BASE[i]+.4)
				return
			if absf(x-276-3*i)<1.21 and use:puzzles.turn(-1,i,mask)
		for s in pieces.shrouds:
			s.rotation.z=lerpf(s.rotation.z,.24*signf(x-s.position.x) if (x-s.position.x)*p.face>0 else 0.,dt*3.)
		if x>287.2 and puzzles.unlocked:travel(-2,89.)
		return
	var a=BASE[wing]
	var rel=x-a
	if taking>0:
		taking-=dt
		if taking<=.52 and not held:
			held=true
			show_state()
			game.cue("metal",p.position)
			watcher.wake(wing,a)
		if taking<=0:p.frozen=false
		return
	if (use and absf(rel)<1.47) or rel< -1.21:
		travel(-1,DOORS[wing]+.63)
		return
	if not warning and rel>12 and not held:
		warning=true
		game.acting.play("Child","recoil")
		game.cue("knock",Vector3(x-4,1.7,-.8))
		game.lights.reveal=1.3
		game.cam.impact=.076
	if not held and not (mask&(1<<wing)) and absf(rel-47)<1.22:
		p.reach=.33
	if absf(rel-47)<3.5 and not held:
		pieces.keys[wing].position.y=.68+.069*sin(time*2.13)
	if use:
		var count=3 if wing==1 else 5
		for i in count:
			var dx=rel-21-(i-count/2)*(3 if wing==1 else 2)
			if absf(dx)<.94:
				p.face=1 if dx<0 else -1
				puzzles.turn(wing,i,mask)
		if absf(rel-47)<1.24 and not held and not (mask&(1<<wing)):
			taking=1.06
			p.face=1 if rel<47 else -1
			p.frozen=true
			p.velocity=Vector3.ZERO
			game.acting.play("Child","collect")
		if absf(rel-53)<1.31 and pieces.reward[wing].visible:
			keepsakes|=1<<wing
			remember()
			show_state()
			game.cue("chime"+str(wing),p.position)
			game.acting.play("Child","collect")
	watcher.tick(dt,a)
