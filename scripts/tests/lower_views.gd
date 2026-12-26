extends SceneTree
func _initialize():
	run.call_deferred()
func run():
	var g=load("res://scenes/environments/Chapter.tscn").instantiate()
	g.testing=true
	root.add_child(g)
	for x in [98,119,133,148,153,175,195,198,199]:
		g.restart(3 if x<107 else (4 if x<140 else (5 if x<165 else (6 if x<189 else 7))))
		g.lower.arrival=0
		g.player.position=Vector3(x if x<195 else 194.33,.01,0)
		g.cam.position.x=g.player.position.x+1
		if x==153:
			g.lower.hunt.lure=true
			g.ai.switch(g.ai.State.INVESTIGATE)
			Input.action_press("duck")
		if x==175:
			g.lower.hunt.final_run=true
			g.ai.actor.position.x=171
			g.ai.look=1
			g.ai.actor.rotation.y=0
			g.ai.switch(g.ai.State.CHASE)
		if x>=198:
			g.lower.ending.phase=1
			g.lower.ending.age=2.1 if x==198 else 4.24
			g.lower.ending.start=g.player.position
			g.player.frozen=true
		for i in 24:await process_frame
		root.get_texture().get_image().save_png("res://docs/capturas/floor%d.png"%x)
		Input.action_release("duck")
		print("view ",x)
	quit()
