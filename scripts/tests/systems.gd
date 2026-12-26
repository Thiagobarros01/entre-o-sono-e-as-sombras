extends SceneTree
var errors=0
func _initialize():
	run.call_deferred()
func check(ok,msg):
	print("ok " if ok else "FAIL ",msg)
	if not ok:errors+=1
func frames(n):
	for i in n:await physics_frame
func run():
	var g=load("res://scenes/environments/Chapter.tscn").instantiate()
	g.testing=true
	root.add_child(g)
	var p=g.player
	Input.action_press("right")
	await frames(270)
	check(p.position.x<6 and p.position.x>5.6,"porta fechada")
	Input.action_release("right")
	g.interact.puzzle.move_to(15)
	p.position=Vector3(15.43,.83,0)
	await frames(6)
	Input.action_press("use")
	await frames(2)
	Input.action_release("use")
	await frames(50)
	check(p.position.y>1.62 and p.position.x>16,"escalada")
	g.restart(1)
	await frames(6)
	g.ai.hear(22,9)
	check(g.ai.state==g.ai.State.SUSPICIOUS,"audicao")
	await frames(56)
	check(g.ai.state==g.ai.State.INVESTIGATE,"investigacao")
	g.restart(2)
	Input.action_press("right")
	await frames(28)
	Input.action_release("right")
	await frames(162)
	check(g.captured==1 and g.checkpoint==2 and absf(p.position.x-31.65)<.08,"captura e segundo checkpoint")
	g.restart(2)
	p.position=Vector3(47,.01,0)
	Input.action_press("right")
	await frames(16)
	check(p.position.x<47.49,"passagem baixa bloqueia em pe")
	Input.action_press("duck")
	await frames(142)
	check(p.position.x>50.56,"rastejar")
	quit(errors)
