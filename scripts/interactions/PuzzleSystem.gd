extends RefCounted
var block
var chest
var side=1
func setup(game):
	chest=game.room.chest
	block=game.solid(Vector3(12,.41,0),Vector3(1.28,.82,1.4))
	game.solid(Vector3(16.98,.82,0),Vector3(2.57,1.64,2))
	for x in [37,43.5]:game.solid(Vector3(x,.36,0),Vector3(1.13,.72,2))
	game.solid(Vector3(49,1.68,0),Vector3(3.02,1.97,2))
	game.solid(Vector3(-5,2,0),Vector3(.4,5,3))
	for i in range(23):
		game.solid(Vector3(54.275+i*.55,-.265*(i+1)-.16,0),Vector3(.55,.32,3))
func move_to(x):
	block.position.x=x
	chest.position.x=x
func tick(p,dt):
	var dx=chest.position.x-p.position.x
	if not Input.is_action_pressed("use") or absf(dx)>1.16 or p.position.y>.08 or p.crouch or p.frozen:
		p.grabbed=false
		return
	if not p.grabbed:side=sign(dx)
	p.grabbed=true
	p.face=side
	var dir=Input.get_axis("left","right")
	var limit=15.04 if side>0 else 14.54
	move_to(clampf(block.position.x+dir*dt*1.4,9.4,limit))
	p.position.x=block.position.x-side*.855
