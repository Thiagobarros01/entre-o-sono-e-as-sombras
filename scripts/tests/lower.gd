extends SceneTree
var fails=0
func _initialize():run.call_deferred()
func frames(n):
	for i in n:await physics_frame
func tap():
	Input.action_press("use")
	await frames(2)
	Input.action_release("use")
	await frames(12)
func check(condition,label):
	if not condition:fails+=1
	print("OK " if condition else "FAIL ",label)
func run():
	var g=load("res://scenes/environments/Chapter.tscn").instantiate()
	g.testing=true
	root.add_child(g)
	var p=g.player
	var m=g.lower.machines
	g.restart(3)
	p.position.x=106
	Input.action_press("right")
	await frames(60)
	Input.action_release("right")
	check(p.position.x<107,"grade da caldeira")
	g.restart(4)
	p.position.x=131
	await frames(12)
	await tap()
	check(m.progress==0 and not m.cleared[1],"erro na sequência")
	p.position.x=134
	await tap()
	check(m.progress==1,"primeiro acerto")
	await frames(565)
	check(m.progress==0 and m.cleared[0],"repetição das pistas")
	g.restart(5)
	p.position.x=151
	await frames(176)
	check(g.captured==1 and g.checkpoint==5 and p.position.x<144,"captura sem distração")
	g.restart(6)
	p.position.x=165.1
	await frames(175)
	check(g.captured==2 and g.checkpoint==6 and p.position.x<164,"retomada da última fuga")
	g.restart(7)
	await frames(8)
	check(g.lower.stage.hands.size()==2 and g.lower.stage.rabbit.visible,"quarto final e ponteiros")
	p.position.x=194.6
	await tap()
	await frames(530)
	check(g.lower.ending.complete and p.hug>.98,"desfecho")
	g.restart(0)
	check(not g.lower.ending.complete and not g.lower.stage.rabbit.visible and p.hug==0,"novo jogo limpo")
	quit(fails)
