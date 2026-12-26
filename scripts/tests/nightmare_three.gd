extends SceneTree
func _initialize():run.call_deferred()
func run():
 var g=load("res://scenes/environments/Chapter.tscn").instantiate()
 g.testing=true;root.add_child(g);g.restart(13)
 var rendered=DisplayServer.get_name()!="headless"
 var args=OS.get_cmdline_user_args()
 var capture_dir=args[0] if not args.is_empty() else ""
 var captured_views={}
 var saw_sleepers=false
 var peak_tension=0.0
 var first_knuckle=INF
 var animated_hand=false
 var puzzle_step=0
 var hit_closed_gate=false
 var noise_capture=false
 var restored_load=false
 var passage=g.nightmare.passage
 var gallery=g.nightmare.gallery
 var wrong_pose_ticks=0
 var solved_again=false
 var gallery_capture=false
 var gallery_reset=false
 var gallery_open=false
 var p=g.player
 for i in 6500:
  await physics_frame
  for key in ["left","right","jump","use","duck","run"]:Input.action_release(key)
  var x=p.position.x
  if p.position.y < -2.0:
   printerr("THIRD FAIL player left the floor at ",p.position)
   quit(1);return
  if x>797 and x<825:
   saw_sleepers=saw_sleepers or g.nightmare.sleepers.visible
   peak_tension=maxf(peak_tension,g.nightmare.sleepers.tension)
   var knuckle: Node3D=g.nightmare.sleepers.limbs[1][0][1].joints[1][1]
   if is_inf(first_knuckle):first_knuckle=knuckle.rotation.x
   animated_hand=animated_hand or absf(knuckle.rotation.x-first_knuckle)>.09
  if rendered and not capture_dir.is_empty():
   for view in [763,777,782,798,811,824,839,846,854]:
    if view==763 and not gallery.aligned[0]:continue
    if view==782 and (not gallery.aligned[1] or not p.crouch):continue
    if view==777 and (gallery.suspicion<.52 or p.dying):continue
    if view==839 and (not passage.held or not p.crouch):continue
    if view==846 and not passage.unlocked:continue
    if view==854 and g.nightmare.leaving<1.18:continue
    if x>=view-2.85 and not captured_views.has(view):
     await RenderingServer.frame_post_draw
     var result=root.get_texture().get_image().save_png(capture_dir.path_join("quarto_%d.png" % view))
     if result!=OK:
      printerr("THIRD capture failed: ",result)
      quit(1);return
     captured_views[view]=true
  if g.nightmare.complete:
   var end_time: float = g.nightmare.leaving
   if not gallery_capture or not gallery_reset or not gallery_open or wrong_pose_ticks<48 or not saw_sleepers or not animated_hand or peak_tension<=0 or g.checkpoint!=14 or not passage.unlocked or not hit_closed_gate or not noise_capture or not restored_load:
    printerr("THIRD FAIL sleepers, gate, hazard or checkpoint not verified")
    quit(1);return
   g.capture()
   for frame in 103:await physics_frame
   if p.dying or g.checkpoint!=14 or absf(p.position.x-g.SPAWN[14])>.05:
    printerr("THIRD FAIL checkpoint recovery")
    quit(1);return
   print("THIRD PASS frames=",i," checkpoint=",g.checkpoint," captures=",g.captured,
    " mirrors=",gallery_open," gallery_reset=",gallery_reset,
    " gate_blocked=",hit_closed_gate," rail_reset=",restored_load," threshold=",end_time)
   quit();return
  if g.delay>0:
   if g.checkpoint==13 and not gallery_capture:
    if not gallery.investigation or gallery.suspicion<.99:
     printerr("THIRD FAIL capture outside the gallery patrol")
     quit(1);return
    gallery_capture=true
   if puzzle_step==2 and g.checkpoint==14 and not noise_capture:
    if passage.noise<.99 or g.checkpoint!=14:
     printerr("THIRD FAIL unexpected capture attending the rail")
     quit(1);return
    noise_capture=true
    puzzle_step=3
   continue
  if gallery_capture and not gallery_reset:
   gallery_reset=not gallery.aligned[0] and not gallery.aligned[1] and absf(x-g.SPAWN[13])<.05
   if not gallery_reset:
    printerr("THIRD FAIL mirrors did not reset")
    quit(1);return
  if not gallery.aligned[0]:
   if x<763.17:Input.action_press("right")
   if not gallery_capture and wrong_pose_ticks<48:
    Input.action_press("duck")
    if x>=763.17:
     wrong_pose_ticks+=1
     if gallery.frames[0]>.001:
      printerr("THIRD FAIL first mirror accepted crouching")
      quit(1);return
   continue
  if gallery_reset:solved_again=true
  if not gallery.aligned[1] and x>774.45:
   if gallery_capture:
    Input.action_press("duck")
    if x<782.68:Input.action_press("right")
   elif x<777.4:Input.action_press("right")
   continue
  if gallery.aligned[1] and solved_again:gallery_open=true
  if x>=833 or puzzle_step>0:
   match puzzle_step:
    0:
     if x>844.25 and p.is_on_wall():
      hit_closed_gate=not passage.unlocked
      puzzle_step=1
     else:Input.action_press("right")
    1:
     if x<836.1:
      Input.action_press("use")
      puzzle_step=2
     else:Input.action_press("left")
    2:
     Input.action_press("right")
    3:
     if not restored_load:
      restored_load=absf(passage.carriage.position.x-passage.START)<.02 and not passage.unlocked and not passage.held
      if not restored_load:
       printerr("THIRD FAIL rail did not reset after capture")
       quit(1);return
     if x>834.89:
      Input.action_press("use")
      puzzle_step=4
     else:Input.action_press("right")
    4:
     Input.action_press("duck")
     Input.action_press("right")
     if passage.unlocked:puzzle_step=5
    5:
     if x<853.16:Input.action_press("right")
     if x>847 and x<852:Input.action_press("run")
     if x>847.35 and x<849 and p.is_on_floor() and i%18==0:Input.action_press("jump")
     if absf(x-853.12)<.50 and i%20==0:Input.action_press("use")
   continue
  if x<851:Input.action_press("right")
  for obstacle in [773.,790.,809.,829.]:
   if x<obstacle and x>obstacle-1.7 and p.is_on_floor() and i%18==0:Input.action_press("jump")
  if i%300==0:print("THIRD frame=",i," x=",snappedf(x,.1)," cp=",g.checkpoint," cap=",g.captured)
 printerr("THIRD FAIL x=",p.position.x," cp=",g.checkpoint," captures=",g.captured," puzzle step=",puzzle_step," rail=",passage.carriage.position.x)
 quit(1)
