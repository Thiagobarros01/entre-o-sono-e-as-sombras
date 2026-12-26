extends SceneTree
func _initialize():run.call_deferred()
func run():
	var g=load("res://scenes/environments/Chapter.tscn").instantiate()
	g.testing=true
	root.add_child(g)
	g.restart(8)
	print("bank ",g.acting.missing," hinges ",g.atrium.pieces.dials)
	await physics_frame
	quit()
