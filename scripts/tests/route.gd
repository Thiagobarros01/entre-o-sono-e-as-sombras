extends SceneTree
func _initialize():
	run.call_deferred()
func run():
	var game=load("res://scenes/environments/Chapter.tscn").instantiate()
	game.testing=true
	root.add_child(game)
	var p=game.player
	var stage=0
	var last=-1
	var hold=0
	var rendered=DisplayServer.get_name()!="headless"
	var cinema=OS.get_cmdline_user_args().has("--cinema")
	if rendered and not cinema:
		game.lights.lite=true
		root.scaling_3d_scale=.74
		game.lights.env.glow_enabled=false
	var started_capture=-1
	var start=Time.get_ticks_msec()
	var first_ok=false
	var taps=0
	var rest=0
	var notes=[134.,131.,137.,131.]
	var tour=preload('res://scripts/tests/wing_tour.gd').new()
	for i in 19000:
		await physics_frame
		var x=p.position.x
		var y=p.position.y
		if rendered and cinema and i in [2240,2850,2904,3400,4190,4617,5091,5260,5330]:
			root.get_texture().get_image().save_png("res://docs/capturas/extended%d.png"%i)
		if stage==7 and started_capture<0:started_capture=i
		if rendered and cinema and (i in [36,195,299,502,838,921,1035,1308,1412,1487,1850] or (started_capture>=0 and i==started_capture+33)):
			root.get_texture().get_image().save_png("res://docs/capturas/take%d.png"%i)
		if rendered and stage!=last and stage in [1,3,7,8,10,11,13]:
			root.get_texture().get_image().save_png("res://docs/capturas/viewroute%d.png"%stage)
		if stage!=last and rendered and stage>=15:
			root.get_texture().get_image().save_png('res://docs/capturas/path%d.png'%stage)
		if stage!=last or i%240==0:
			print(i," stage ",stage," p ",p.position," mom ",game.ai.actor.position.x," state ",game.ai.state," chest ",game.room.chest.position.x)
			last=stage
		for key in ["jump","use","right","left","run","duck"]:
			Input.action_release(key)
		if stage in [0,1,2,3,4,5,6,9,10,11,12,13]:Input.action_press("right")
		if stage in [9,10,11,12]:Input.action_press("run")
		match stage:
			0:
				if x>5.55:
					Input.action_press("use")
					stage=1
			1:
				if x>11.05:stage=2
			2:
				Input.action_press("use")
				if game.room.chest.position.x>14.92:stage=3
			3:
				if not p.grabbed:
					Input.action_press("jump")
					stage=4
			4:
				if y>.79 and p.is_on_floor():
					Input.action_press("jump")
					stage=5
			5:
				if game.checkpoint==1:stage=6
			6:
				if game.captured>0:stage=7
			7:
				if not p.dying:
					Input.action_press("right")
					if x>=21.86:
						Input.action_press("use")
						stage=8
			8:
				hold+=1
				if hold>5 and not p.hidden:break
				if game.ai.actor.position.x<20.89:
					Input.action_press("use")
					stage=9
			9:
				if x>35.14:
					Input.action_press("jump")
					stage=10
			10:
				if x>41.65:
					Input.action_press("jump")
					stage=11
			11:
				if x>46.95:stage=12
			12:
				Input.action_press("duck")
				if x>50.7:stage=13
			13:
				if game.finale>0:stage=14
			14:
				if game.finale>6.5:first_ok=game.ai.listened and game.captured==1 and y< -2
				if game.checkpoint==8:tour.tick(game)
				if game.checkpoint==3:stage=15
			15,16,17:
				var goal=[95.,99.,103.][stage-15]
				if x<goal-.67:Input.action_press("right")
				elif rest>0:rest-=1
				elif game.lower.machines.turns[stage-15]%4!=0:
					Input.action_press("use")
					rest=27
				else:stage+=1
			18:
				if x<133.31:Input.action_press("right")
				else:
					rest=283
					stage=19
			19:
				if rest>0:rest-=1
				elif taps>=4:stage=20
				elif absf(x-notes[taps])>.59:
					Input.action_press("left" if x>notes[taps] else "right")
				else:
					Input.action_press("use")
					taps+=1
					rest=26
			20:
				if x<147.48:Input.action_press("right")
				else:
					Input.action_press("use")
					stage=21
			21:
				Input.action_press("duck")
				Input.action_press("right")
				if x>154:stage=22
			22,23,24,25:
				Input.action_press("right")
				Input.action_press("run")
				if stage<25 and x>[168.14,174.14,180.14][stage-22]:
					Input.action_press("jump")
					stage+=1
				elif x>184.9:stage=26
			26:
				Input.action_press("right")
				Input.action_press("duck")
				if x>188.8:stage=27
			27:
				if x<194.34:Input.action_press("right")
				else:
					Input.action_press("use")
					stage=28
			28:
				if game.lower.ending.complete:break
	var ok=game.atrium.mask==7 and game.atrium.keepsakes==7 and first_ok and game.lower.ending.complete and game.checkpoint==7 and game.captured==1
	print("PASS " if ok else "FAIL ",p.position," captures ",game.captured," duration ms ",Time.get_ticks_msec()-start)
	game.audio.stop_all()
	await create_timer(.24,true,false,true).timeout
	quit(0 if ok else 1)
