extends SceneTree
func _initialize():
	run.call_deferred()
func run():
	var game=load("res://scenes/environments/Chapter.tscn").instantiate()
	game.testing=true
	root.add_child(game)
	await physics_frame
	Input.action_press("right")
	var peak=0.0
	for i in 170:
		if i==94: Input.action_press("jump")
		await physics_frame
		peak=maxf(peak,game.player.position.y)
	print(game.player.position," peak ",peak)
	quit(0 if peak>.98 and game.player.position.x>1 and game.player.is_on_floor() else 1)

