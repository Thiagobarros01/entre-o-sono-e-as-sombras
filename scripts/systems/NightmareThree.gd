extends Node3D
var game
var clock=0.
var colossus
var shade
var echo
var lights=[]
var stage=0
var complete=false
func setup(g):
 game=g
 var r=g.room
 g.solid(Vector3(809,-.25,0),Vector3(104,.5,3.5))
 for x in [753,857]:g.solid(Vector3(x,2,0),Vector3(.3,5,3))
 for x in range(756,856,6):r.place("Panel",x,0,-2.2)
 for x in [757,776,797,818,840,854]:r.place("Arch",x,0,0)
 for x in [758,764,771,782,790,801,811,824,836,846,851]:r.place("Door",x,0,-1.91,1.14)
 for x in [759,769,778,788,799,808,822,833,843,853]:
  r.place("Shroud",x,0,-1.25,1.2,sin(x));r.place("Shade",x,5,-.7,.9)
 for x in [763,784,805,827,847]:r.place("LookingGlass",x,0,-1.9)
 for x in [766,781,817,838]:r.place("Wardrobe",x,0,-1.2,1.4)
 for x in [773,790,809,829,849]:
  r.place("Bed",x,0,-1,.78);g.solid(Vector3(x,.33,0),Vector3(2.2,.66,1.9))
 for x in [760,775,790,805,820,835,850]:
  var l=OmniLight3D.new();add_child(l);l.position=Vector3(x,2.7,-.2);l.light_color=Color("d9af85") if x==760 else Color("536c92");l.light_energy=1.5;l.omni_range=8;lights.append(l)
 colossus=r.place("Vigilia",779,0,-.75,4.4,PI);r.props.erase(colossus)
 echo=r.place("Mother",818,0,-.45,2.95,PI);r.props.erase(echo)
 shade=r.place("Child",797,.5,-1.1,2.15,PI);r.props.erase(shade)
func reset(cp):
 clock=0;stage=0;complete=false
 colossus.visible=false;echo.visible=false;shade.visible=false
func tick(dt):
 clock+=dt
 var p=game.player;var x=p.position.x
 for l in lights:
  var d=absf(l.position.x-x);l.visible=d<15;l.light_energy=(1.12+.48*sin(clock*2.1+l.position.x))*(1-smoothstep(13,19,d))
 if x>750 and stage==0:
  stage=1;shade.visible=true;game.cue("knock",Vector3(779,2,0));game.cam.impact=.07
 if stage==1 and x>766:
  stage=2;colossus.visible=true;colossus.position=Vector3(779,0,-.5);game.cam.impact=.14;game.lights.reveal=1.35
 if stage>=2:
  var watching=p.face*signf(colossus.position.x-x)>0
  colossus.position.x=move_toward(colossus.position.x,779,dt*.36) if watching else move_toward(colossus.position.x,x-8,dt*.72)
  colossus.get_node("Thorax").position.y=1.95+.15*sin(clock*1.1)
  var distance=absf(colossus.position.x-x);p.fear=move_toward(p.fear,clampf(1-distance/13,0,1),dt*.4)
  if distance<1.25 and not p.crouch:game.capture();return
 if x>789 and stage==2:stage=3;game.cue("thunder",Vector3(803,4,-1));game.cam.impact=.17
 if stage==3:
  echo.visible=absf(x-818)<28;echo.position.y=.13+.12*sin(clock*.84)
  if x>816 and x<829 and not p.crouch:p.fear=maxf(p.fear,.66)
 if x>832 and stage<4:stage=4;game.mark(14)
 if x>850 and Input.is_action_just_pressed("use") and not complete:
  complete=true;p.frozen=true;game.cue("chime2",p.position);game.fx.material.set_shader_parameter("fade",1.)
  if not game.testing:game.save.write("chapter_three_finished",true)
