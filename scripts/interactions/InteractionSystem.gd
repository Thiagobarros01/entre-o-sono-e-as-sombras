extends RefCounted
var stealth=preload("res://scripts/systems/StealthSystem.gd").new()
var puzzle=preload("res://scripts/interactions/PuzzleSystem.gd").new()
var door_open=false
func tick(g,dt):
	var p=g.player
	if p.frozen:return
	if Input.is_action_just_pressed("use"):
		if stealth.toggle(p):
			g.room.dressing.swing(stealth.spot)
			g.cue("creak",p.position)
		elif absf(p.position.x-5.8)<1.3:
			door_open=true
			g.gate.position.y=-6
			p.reach=.48
			g.cue("creak",p.position)
	if not p.hidden:puzzle.tick(p,dt)
	if door_open:g.room.hinge.rotation.y=move_toward(g.room.hinge.rotation.y,-.16,dt*2.45)
