extends SceneTree
func _initialize():run.call_deferred()
func run():
 var g=load("res://scenes/environments/Chapter.tscn").instantiate()
 g.testing=true;root.add_child(g);g.restart(13)
 var rendered=DisplayServer.get_name()!="headless"
 var p=g.player
 for i in 5000:
  await physics_frame
  for key in ["right","jump","use","duck","run"]:Input.action_release(key)
  var x=p.position.x
  if rendered and i in [400,1100,1700]:root.get_texture().get_image().save_png("res://docs/capturas/third_"+str(i)+".png")
  if g.nightmare.complete:
   print("THIRD PASS frames=",i," checkpoint=",g.checkpoint," captures=",g.captured)
   quit();return
  if g.delay>0:continue
  if x<851:Input.action_press("right")
  if x>766 and x<785:Input.action_press("duck")
  if x>835:Input.action_press("run")
  for obstacle in [773.,790.,809.,829.,849.]:
   if x<obstacle and x>obstacle-1.7 and p.is_on_floor() and i%18==0:Input.action_press("jump")
  if x>=850 and i%20==0:Input.action_press("use")
  if i%300==0:print("THIRD frame=",i," x=",snappedf(x,.1)," cp=",g.checkpoint," cap=",g.captured)
 printerr("THIRD FAIL x=",p.position.x," cp=",g.checkpoint," captures=",g.captured)
 quit(1)
