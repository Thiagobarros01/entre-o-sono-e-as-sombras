extends RefCounted
var spots=[-2.9,4,22,29.5,42,51]
var spot=0.0
func toggle(p):
	if p.hidden:
		p.hidden=false
		p.position.z=0
		p.reach=.24
		return true
	for x in spots:
		if absf(p.position.x-x)<.89 and p.position.y<.1:
			spot=x
			p.hidden=true
			p.position=Vector3(x,0,-.5)
			p.velocity=Vector3.ZERO
			return true
	return false
