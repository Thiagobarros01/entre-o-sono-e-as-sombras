extends SceneTree
func _initialize():run.call_deferred()
func run():
	var g=load("res://scenes/environments/Chapter.tscn").instantiate()
	g.testing=true;root.add_child(g);g.restart(9)
	var rendered=DisplayServer.get_name()!="headless"
	if rendered:g.lights.lite=true
	var last=-1
	for frame in 12000:
		await physics_frame
		for key in ["right","left","jump","use","duck","run"]:Input.action_release(key)
		var p=g.player
		var x=p.position.x
		if g.delay>0:continue
		if frame%600==0:print("frame ",frame," x ",x," cp ",g.checkpoint," captures ",g.captured)
		if rendered and frame%180==0:
			await process_frame
			root.get_texture().get_image().save_png("res://docs/capturas/dream_play.png")
		if g.checkpoint>=13:
			print("DREAM PASS end to end, frames=",frame," captures=",g.captured)
			quit(0);return
		var target=697.
		if not g.dream.solved[0]:
			for i in 3:
				if g.dream.dial[i]!=g.dream.GOAL[i]:
					target=618+i*3;break
		elif not g.dream.solved[1]:target=645
		elif not g.dream.solved[2]:target=665
		if absf(x-target)>.5:Input.action_press("right" if x<target else "left")
		elif frame%24==0:Input.action_press("use")
		if x>639 and x<648:Input.action_press("duck")
		if x>670 and x<695:Input.action_press("run")
		for obstacle in [614.,638.,657.,678.,689.]:
			if x<obstacle and x>obstacle-1.65 and frame%40==0:Input.action_press("jump")
		if g.checkpoint!=last:
			print("checkpoint ",g.checkpoint);last=g.checkpoint
	printerr("DREAM FAIL x ",g.player.position.x)
	quit(1)
