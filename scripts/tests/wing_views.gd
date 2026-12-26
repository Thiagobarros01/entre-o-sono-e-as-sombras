extends SceneTree
func _initialize():run.call_deferred()
func run():
	var g=load("res://scenes/environments/Chapter.tscn").instantiate()
	g.testing=true
	root.add_child(g)
	g.restart(8)
	var a=g.atrium
	for x in [248,279,327,337,352,362,405,419,501,527,530]:
		a.wing=-1 if x<295 else (0 if x<380 else (1 if x<470 else 2))
		a.show_state()
		g.player.position=Vector3(x,.02,0)
		g.cam.position=Vector3(x+.65,3.75,9.1)
		if x==362:g.acting.play("Child","collect")
		if x==530:
			a.held=true
			a.show_state()
			a.watcher.wake(2,480)
			g.room.mother.position.x=533
		for j in (53 if x==530 else 20):await process_frame
		root.get_texture().get_image().save_png("res://docs/capturas/atrium%d.png"%x)
		print(x)
	quit()
