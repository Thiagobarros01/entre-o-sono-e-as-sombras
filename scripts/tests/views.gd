extends SceneTree
func _initialize():
	run.call_deferred()
func run():
	var game=load("res://scenes/environments/Chapter.tscn").instantiate()
	game.testing=true
	root.add_child(game)
	await process_frame
	for x in [-2,12,22,26,51,57]:
		game.player.position.x=x
		if x==57:game.finale=3.6
		game.cam.position.x=x+1
		for i in 14:await process_frame
		root.get_texture().get_image().save_png("res://docs/capturas/view%d.png"%x)
		print("view ",x," fps ",Engine.get_frames_per_second())
	quit()
