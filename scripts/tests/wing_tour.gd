extends RefCounted
## Roteiro de aceitação. Só envia comandos do jogador.
var target=0
var index=0
var rest=0
var step=0
var last=-1
var order=[0,1,2]
var operations=[[17,21,25],[18,21,21],[17,17,19,21,21,23,23,25]]
var seal=[276,279,279]

func drive(x,goal,run=true):
	if absf(x-goal)<.55:return true
	Input.action_press("right" if goal>x else "left")
	if run and absf(x-goal)>2.1:Input.action_press("run")
	return false

func tick(g):
	var a=g.atrium
	var p=g.player
	var x=p.position.x
	if last!=step:
		print("wing stage ",step," mask ",a.mask," x ",x," keys ",a.keepsakes)
		last=step
	if a.transit>0 or p.frozen or p.dying:return
	if rest>0:
		rest-=1
		return
	var wing=order[target] if target<3 else 0
	var rel=x-a.BASE[wing]
	match step:
		0:
			if drive(x,a.DOORS[wing]):
				Input.action_press("use")
				step=1
		1:
			if index==operations[wing].size():
				index=0
				step=2
				return
			var goal=operations[wing][index]
			if drive(rel,goal) and p.is_on_floor():
				Input.action_press("use")
				index+=1
				rest=17
			if (wing==0 and rel>8.2 and rel<9.1) or (wing==1 and rel>11.2 and rel<12.1):
				Input.action_press("jump")
			if wing==2 and rel>6.08 and rel<10.12:Input.action_press("duck")
		2:
			if drive(rel,52.7):
				Input.action_press("use")
				step=3
				rest=36
			if wing!=1 and rel>31.7 and rel<35.76:Input.action_press("duck")
			for h in [[40.],[37.5,43.],[39.]][wing]:
				if rel>h-1.84 and rel<h-1.2:Input.action_press("jump")
		3:
			if drive(rel,47.4):
				Input.action_press("use")
				step=4
				rest=47
		4:
			if drive(rel,.28):
				Input.action_press("use")
				step=5
			if wing!=1 and rel<36.19 and rel>32.25:Input.action_press("duck")
			if wing==2 and rel<14.5 and rel>1.75:Input.action_press("duck")
			for h in [[10.,40.],[13.,37.5,43.],[39.]][wing]:
				if rel<h+1.8 and rel>h+1.05:Input.action_press("jump")
		5:
			target+=1
			step=0 if target<3 else 6
		6:
			if index==seal.size():
				step=7
				return
			if drive(x,seal[index]):
				Input.action_press("use")
				index+=1
				rest=18
		7:
			Input.action_press("right")
