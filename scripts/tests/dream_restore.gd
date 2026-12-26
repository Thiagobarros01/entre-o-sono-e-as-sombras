extends SceneTree
func _initialize():run.call_deferred()
func run():
	var g=load("res://scenes/environments/Chapter.tscn").instantiate()
	g.testing=true;root.add_child(g)
	g.save.path="user://dream_validation.cfg"
	g.restart(7)
	g.testing=false
	g.lower.ending.phase=1
	g.lower.ending.age=8.7
	g.lower.ending.tick(.016)
	assert(g.checkpoint==9,"Transição do capítulo I")
	g.testing=true
	for cp in [9,10,11,12]:
		g.restart(cp)
		assert(g.player.position.x==g.SPAWN[cp])
		g.capture()
		for f in 103:await physics_frame
		assert(not g.player.dying)
		assert(g.checkpoint==cp)
		assert(g.dream.solved[0]==(cp>=10))
		assert(g.dream.solved[1]==(cp>=11))
		assert(g.dream.solved[2]==(cp>=12))
	print("DREAM RESTORE PASS transição e captura nos quatro checkpoints")
	quit()
