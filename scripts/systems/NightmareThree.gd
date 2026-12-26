extends Node3D
var game
var clock=0.
var colossus
var echo
var lights=[]
var stage=0
var complete=false
var sleepers=preload("res://scripts/systems/Sleepers.gd").new()
var passage=preload("res://scripts/systems/DormitoryGate.gd").new()
var gallery=preload("res://scripts/systems/ShadowGallery.gd").new()
var threshold: Node3D
var exit_door: Node3D
var exit_light: OmniLight3D
var leaving:=0.0
func setup(g):
 game=g
 var r=g.room
 g.solid(Vector3(805,-.25,0),Vector3(106,.5,3.5))
 for x in [753,857]:g.solid(Vector3(x,2,0),Vector3(.3,5,3))
 for x in range(756,856,6):
  if x<760 or x==768 or x==792 or x==834 or (x>845 and x<852):r.place("Panel",x,0,-2.2)
 for x in [757,772,793,817]:r.place("Arch",x,0,0)
 for x in [758,771,790]:r.place("Door",x,0,-1.91,1.14)
 for x in [759,770,788]:
  r.place("Shroud",x,0,-1.25,1.2,sin(x));r.place("Shade",x,5,-.7,.9)
 r.place("LookingGlass",847,0,-1.9)
 for x in [773,790,809,829,849]:
  r.place("Bed",x,0,-1,.78);g.solid(Vector3(x,.33,0),Vector3(2.2,.66,1.9))
 for x in [760,775,790,805,820,835,850]:
  var l=OmniLight3D.new();add_child(l);l.position=Vector3(x,2.7,-.2);l.light_color=Color("d9af85") if x==760 else Color("536c92");l.light_energy=1.5;l.omni_range=8;lights.append(l)
 colossus=r.place("Vigilia",779,0,-2.95,3.38,PI);r.props.erase(colossus)
 echo=r.place("Mother",818,0,-.45,2.95,PI);r.props.erase(echo)
 add_child(gallery)
 gallery.setup(g,colossus)
 add_child(sleepers)
 sleepers.setup()
 add_child(passage)
 passage.setup(g)
 threshold=Node3D.new()
 add_child(threshold)
 threshold.position=Vector3(854.2,0,-.95)
 var masonry=gallery.material("443e37","concrete")
 var roots=gallery.material("513d31","wood")
 var darkness=gallery.material("171915","soil")
 for x in range(850,858):
  gallery.block(self,Vector3(x,-.16,0),Vector3(.97,.30,3.45),masonry)
 gallery.block(threshold,Vector3(0,2.25,-1.57),Vector3(7.6,5.75,.72),masonry)
 for x in [-2.38,2.38]:
  gallery.block(threshold,Vector3(x,2.18,-.97),Vector3(1.43,4.38,.29),masonry)
  gallery.block(threshold,Vector3(x,.13,-.68),Vector3(1.61,.24,.55),darkness)
 gallery.block(threshold,Vector3(0,3.72,-.79),Vector3(5.75,.32,.73),roots)
 gallery.block(threshold,Vector3(.05,1.41,-1.13),Vector3(2.75,3.25,.3),darkness)
 for side in [-1,1]:
  gallery.block(threshold,Vector3(side*1.28,1.52,-.21),Vector3(.42,3.19,.65),masonry)
  for j in range(4):
   var root=gallery.block(threshold,Vector3(side*(1.12-j*.09),2.40-j*.28,-.46+j*.10),Vector3(.13,1.1,.16),roots)
   root.rotation.z=side*(.34+j*.16)
 gallery.block(threshold,Vector3(0,3.01,-.25),Vector3(2.77,.40,.63),masonry)
 for j in range(5):
  gallery.block(threshold,Vector3(0,-.11-j*.10,-.09-j*.20),Vector3(1.92,.23,.26),masonry)
 exit_door=Node3D.new()
 threshold.add_child(exit_door)
 exit_door.position=Vector3(1.00,0,-.06)
 gallery.block(exit_door,Vector3(-1,1.37,0),Vector3(2.00,2.72,.13),roots)
 for j in range(5):
  gallery.block(exit_door,Vector3(-.22-j*.38,1.38,.085),Vector3(.045,2.71,.055),masonry)
 exit_light=OmniLight3D.new()
 threshold.add_child(exit_light)
 exit_light.position=Vector3(0,.73,-.86)
 exit_light.light_color=Color("88ac85")
 exit_light.omni_range=5
 exit_light.light_volumetric_fog_energy=2.1
func reset(cp):
 clock=0;stage=4 if cp>=14 else 0;complete=false;leaving=0.0
 echo.visible=false
 exit_door.rotation.y=0.0
 exit_light.light_energy=.45
 gallery.reset(cp>=14)
 sleepers.reset()
 passage.reset()
func tick(dt):
 clock+=dt
 var p=game.player;var x=p.position.x
 if p.position.y< -4.0:game.capture();return
 sleepers.tick(dt,p,passage.noise)
 for l in lights:
  var d=absf(l.position.x-x);l.visible=d<15;l.light_energy=(1.12+.48*sin(clock*2.1+l.position.x))*(1-smoothstep(13,19,d))
 if x<792:
  gallery.tick(dt)
  if p.dying:return
 else:
  gallery.child_light.hide()
  colossus.hide()
  gallery.patrol_light.hide()
 if x>789 and stage==0:stage=3;game.cue("thunder",Vector3(803,4,-1));game.cam.impact=.17
 if stage>=3:
  echo.visible=x>828 and x<834;echo.position=Vector3(832,.13+.12*sin(clock*.84),-2.9)
  p.fear=maxf(p.fear,.62*sleepers.tension)
 if x>832 and stage<4:stage=4;game.mark(14)
 if x>833 and x<847:
  passage.tick(dt)
  if p.dying:return
  p.fear=maxf(p.fear,passage.noise*.82)
 if leaving>0.0 and not complete:
  leaving+=dt
  exit_door.rotation.y=-1.34*smoothstep(.0,.88,leaving)
  exit_light.light_energy=3.8*smoothstep(.1,.9,leaving)
  p.velocity.x=1.45 if x<854.2 else 0.0
  if x>853.77:p.position.z=-.53*smoothstep(.85,1.91,leaving)
  game.cam.ending=.33*smoothstep(1.1,2.55,leaving)
  game.fx.material.set_shader_parameter("fade",smoothstep(1.92,2.82,leaving))
  if leaving>=2.86:
   complete=true
   if not game.testing:
    game.save.write("chapter_three_finished",true)
    game.restart(15)
    game.mark(15)
 elif passage.unlocked and absf(x-853.12)<.72 and Input.is_action_just_pressed("use") and not complete:
  leaving=.01;p.frozen=true;p.face=1;game.cue("creak",p.position)
