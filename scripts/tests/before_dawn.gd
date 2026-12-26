extends SceneTree

func _initialize() -> void:
	run.call_deferred()

func run() -> void:
	var chapter = load("res://scenes/environments/Chapter.tscn").instantiate()
	chapter.testing=true
	root.add_child(chapter)
	chapter.restart(18)
	var player = chapter.player
	var vault = chapter.dawn
	var args := OS.get_cmdline_user_args()
	var output := args[0] if not args.is_empty() else ""
	var phase := 0
	var shots := {}
	var second_capture := false
	var cover_index := 0
	var nursery_cover := 0
	var final_frames := 0
	for frame in range(8400):
		await physics_frame
		for key in ["left","right","duck","run","use"]:
			Input.action_release(key)
		var x: float = player.position.x
		if not output.is_empty() and DisplayServer.get_name()!="headless":
			var spot := {
				"porta": chapter.checkpoint==19 and x>=1030 and x<1031,
				"vigia": phase==2 and vault.notice>.74,
				"tear": phase==4 and x>1055.5,
				"suspensa": phase==5 and vault.pursuit>.74,
				"quarto": vault.finished and final_frames>=80
			}
			for key in spot:
				if spot[key] and not shots.has(key):
					await RenderingServer.frame_post_draw
					root.get_texture().get_image().save_png(output.path_join(key+".png"))
					shots[key]=true
		if chapter.delay>0.0:
			continue
		if frame%600==0: print("VI frame ",frame," x=",x," cp=",chapter.checkpoint," fase=",phase," capturas=",chapter.captured)
		if player.position.y < -1.0:
			printerr("VI floor failure at ",player.position)
			quit(1)
			return
		match phase:
			0:
				if x<997.0: Input.action_press("right")
				elif not chapter.nursery.solved[1]:
					if frame%17==0: Input.action_press("use")
				else: phase=1
			1:
				if chapter.checkpoint==19:
					if x<1029.8 or x>1031.0:
						printerr("V exit did not reach VI threshold: ",x)
						quit(1)
						return
					phase=2
				elif not chapter.nursery.finished:
					var next_x: float = [1008.55,1017.15,1025.0][nursery_cover]
					if x<next_x:
						Input.action_press("right")
						Input.action_press("run")
					elif nursery_cover<2:
						Input.action_press("duck")
						if chapter.nursery.alert<.025: nursery_cover+=1
					elif frame%8==0: Input.action_press("use")
			2:
				if chapter.captured==1:
					if chapter.checkpoint!=19 or x>1030.5 or vault.charge!=0.0:
						printerr("VI entrance checkpoint failed")
						quit(1)
						return
					phase=3
				elif x<1044.35: Input.action_press("right")
			3:
				if x<1052.15:
					Input.action_press("right")
					Input.action_press("duck")
				else: phase=4
			4:
				if x<1056:
					Input.action_press("right")
				elif vault.charge<1.0:
					Input.action_press("use")
				elif x<1063.25: Input.action_press("right")
				else: phase=5
			5:
				if chapter.captured>=2 and x<1064:
					if chapter.checkpoint!=20 or vault.charge!=1.0:
						printerr("VI mid checkpoint lost loom progress")
						quit(1)
						return
					second_capture=true
					phase=6
				elif x<1070.45: Input.action_press("right")
			6:
				if chapter.captured>2:
					printerr("VI safe route was intercepted at ",x)
					quit(1)
					return
				var target: float = [1065.88,1074.48,1087.0][cover_index]
				if x<target:
					Input.action_press("right")
					Input.action_press("run")
				elif cover_index<2:
					Input.action_press("duck")
					if vault.pursuit<.025: cover_index+=1
				elif frame%9==0: Input.action_press("use")
		if vault.finished:
			final_frames+=1
			if final_frames>=85:
				if not second_capture or chapter.captured!=2 or chapter.checkpoint!=20:
					printerr("VI skipped encounter assertions")
					quit(1)
					return
				print("V-VI PASS frames=",frame," captures=",chapter.captured," cp=",chapter.checkpoint,
					" loom=",vault.charge," covers=",cover_index," dawn=",vault.finished)
				quit(0)
				return
	printerr("VI timeout phase=",phase," x=",player.position.x," threat=",vault.pursuit)
	quit(1)
