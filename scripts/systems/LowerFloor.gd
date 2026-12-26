extends Node3D
var stage=preload("res://scripts/systems/LowerScenery.gd").new()
var machines=preload("res://scripts/interactions/MemoryPuzzles.gd").new()
var hunt=preload("res://scripts/monsters/BellHunt.gd").new()
var ending=preload("res://scripts/systems/ReturnHome.gd").new()
var game
var arrival=0.
var backstop

func setup(g):
	game=g
	add_child(stage)
	stage.setup(g)
	add_child(machines)
	machines.setup(g)
	hunt.setup(g,stage)
	ending.setup(g,stage)
	backstop=g.solid(Vector3(86,2,0),Vector3(.34,5,3))

func reset(cp):
	stage.reset(cp)
	machines.reset(cp)
	hunt.reset(cp)
	ending.reset()
	arrival=1.18 if cp==3 else 0
	backstop.position.x=188.86 if cp>=7 else 86.

func tick(dt):
	if arrival>0:
		arrival=maxf(0,arrival-dt)
		game.fx.material.set_shader_parameter("fade",smoothstep(0,1.18,arrival))
	var x=game.player.position.x
	stage.tick(dt)
	machines.tick(dt)
	hunt.tick(dt)
	if game.delay>0:return
	match game.checkpoint:
		3:
			if x>109 and machines.cleared[0]:game.mark(4)
		4:
			if x>142 and machines.cleared[1]:game.mark(5)
		5:
			if x>162.5 and hunt.open:game.mark(6)
		6:
			if x>189.64:
				game.mark(7)
				backstop.position.x=188.86
		7:ending.tick(dt)
