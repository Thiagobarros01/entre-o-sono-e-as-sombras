extends SceneTree
func _initialize(): run.call_deferred()
func run():
	var g=load("res://scenes/environments/Chapter.tscn").instantiate()
	g.testing=true
	root.add_child(g)
	g.restart(15)
	var p=g.player
	var level=g.underhouse
	var nursery=g.nursery
	var blocked_frames=0
	var caught_in_nursery=false
	var shelter_index=0
	var args=OS.get_cmdline_user_args()
	var folder=args[0] if not args.is_empty() else ""
	var phase=0
	var captures=0
	var reset=false
	var cover_frames=0
	var cover_verified=false
	var visible_warning=false
	var hatch=false
	var views={}
	var exit_started=false
	for frame in 11500:
		await physics_frame
		for key in ["left","right","use","duck","run","jump"]: Input.action_release(key)
		if p.position.y < -1:
			printerr("IV fell ",p.position)
			quit(1)
			return
		if not folder.is_empty() and DisplayServer.get_name() != "headless":
			for pair in [[884,0],[910,3],[918,4],[936,5],[955,6],[968,7],[976,8],[997,9],[1012,10],[1025,11]]:
				if p.position.x>=pair[0]-.8 and not views.has(pair[1]):
					await RenderingServer.frame_post_draw
					root.get_texture().get_image().save_png(folder.path_join("subsolo_%d.png"%pair[1]))
					views[pair[1]]=true
		if phase==1 and g.captured>0 and g.delay<=0:
			captures=g.captured
			phase=2
		if g.delay>0: continue
		if frame%600==0: print("IV trace ",frame," ",p.position," cp ",g.checkpoint," criatura ",level.creature.position.x," noise ",level.noise," phase ",phase," grabbed ",p.grabbed," frozen ",p.frozen," velocity ",p.velocity)
		match phase:
			0:
				if p.position.x<884: Input.action_press("right")
				else: phase=1
			1:
				visible_warning=visible_warning or level.noise>=.38
				if not cover_verified and p.position.x>=916.0:
					Input.action_press("duck")
					cover_frames+=1
					if cover_frames>45:
						cover_verified=level.noise<.08 and g.captured==0
						if not cover_verified:
							printerr("IV failed to recover in cover")
							quit(1)
							return
				else: Input.action_press("right")
			2:
				reset=level.valve_turns<.02 and not level.safe and p.position.x<886
				if not reset:
					printerr("valve failed reset ",level.valve_turns," ",level.safe," ",p.position," ",g.checkpoint)
					quit(1)
					return
				if p.position.x<884: Input.action_press("right")
				else: phase=3
			3:
				if p.position.x<910.4: Input.action_press("right")
				else: phase=31
			31:
				if not level.safe: Input.action_press("use")
				else: phase=4
			4:
				if level.level<.45:
					printerr("water failed to rise")
					quit(1)
					return
				if p.position.x<918: Input.action_press("right")
				elif not level.settled: Input.action_press("right")
				else: phase=5
			5:
				hatch=level.hatch.position.y>4.5
				if not hatch:
					printerr("hatch did not open")
					quit(1)
					return
				if p.position.x<936: Input.action_press("right")
				else: phase=6
			6:
				if p.position.x<955: Input.action_press("right")
				else: Input.action_press("use")
			7:
				if p.position.x<981.52:
					Input.action_press("right")
				else:
					blocked_frames+=1
					Input.action_press("right")
					if blocked_frames>36:
						if p.position.x>982 or nursery.solved[0]:
							printerr("V first gate bypassed")
							quit(1)
							return
						phase=8
			8:
				if p.position.x>976.3: Input.action_press("left")
				elif not nursery.solved[0]:
					if frame%18==0: Input.action_press("use")
				else: phase=9
			9:
				if p.position.x<996.9: Input.action_press("right")
				elif not nursery.solved[1]:
					if frame%18==0: Input.action_press("use")
				else: phase=10
			10:
				if caught_in_nursery: phase=11
				elif p.position.x<1011.0: Input.action_press("right")
			11:
				var shelter_x: float = [1008.55,1017.15,1025.0][shelter_index]
				if p.position.x<shelter_x:
					Input.action_press("run")
					Input.action_press("right")
				elif shelter_index<2:
					Input.action_press("duck")
					if nursery.alert<.03: shelter_index+=1
				elif frame%8==0: Input.action_press("use")
		if not folder.is_empty() and DisplayServer.get_name() != "headless" and nursery.alert>.82 and not views.has(12):
			await RenderingServer.frame_post_draw
			root.get_texture().get_image().save_png(folder.path_join("cuidador.png"))
			views[12]=true
		if level.exiting: exit_started=true
		if phase==6 and exit_started and g.checkpoint==17:
			if not (reset and cover_verified and visible_warning and hatch and captures==1):
				printerr("IV missed a route assertion")
				quit(1)
				return
			print("IV PASS and V entry x=",p.position.x)
			phase=7
		if phase==10 and g.captured>1 and g.checkpoint==18 and p.position.x<989:
			if not nursery.solved[0] or nursery.solved[1]:
				printerr("V checkpoint failed to restore the shutters")
				quit(1)
				return
			caught_in_nursery=true
			phase=9
		if nursery.finished:
			if not (caught_in_nursery and nursery.solved[0] and nursery.solved[1] and blocked_frames>36):
				printerr("V missed a route assertion")
				quit(1)
				return
			print("IV-V PASS frames=",frame," captures=",g.captured," cp=",g.checkpoint,
				" lamp1=",nursery.solved[0]," lamp2=",nursery.solved[1]," blocked=",blocked_frames)
			quit(0)
			return
	printerr("IV-V timeout phase=",phase," x=",p.position.x," water=",level.level," alert=",nursery.alert)
	quit(1)
