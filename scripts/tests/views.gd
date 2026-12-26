extends SceneTree
func _initialize():
	run.call_deferred()
func run():
	var game=load("res://scenes/environments/Chapter.tscn").instantiate()
	game.testing=true
	root.add_child(game)
	await process_frame
	game.player.waking=0
	for x in [-2,9,13,22,26,51,57]:
		game.restart(0 if x<18 else (1 if x<30 else 2))
		game.player.waking=0
		game.player.position=Vector3(x,.01,0)
		game.room.memory.age=-1.0 if x==9 else 9.0
		if x==26:game.room.mother.position.x=29.6
		if x==57:game.finale=3.39
		game.cam.position.x=x+1
		if x==22:
			game.room.mother.position.x=23.43
			game.interact.stealth.toggle(game.player)
		for i in (40 if x==22 else 18):await process_frame
		root.get_texture().get_image().save_png("res://docs/capturas/cinema%d.png"%x)
		print("view ",x," fps ",Engine.get_frames_per_second())
	quit()
