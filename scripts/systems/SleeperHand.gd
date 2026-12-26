extends Node3D

var joints: Array[Array] = []
var handedness: float


func ellipsoid(parent: Node3D, at: Vector3, size: Vector3, surface: Material) -> MeshInstance3D:
	var node := MeshInstance3D.new()
	var mesh := SphereMesh.new()
	mesh.radial_segments = 16
	mesh.rings = 10
	node.mesh = mesh
	node.material_override = surface
	parent.add_child(node)
	node.position = at
	node.scale = size
	return node


func build(side: float, flesh: Material, keratin: Material) -> void:
	handedness = side
	ellipsoid(self, Vector3(0,-.12,.02), Vector3(.44,.45,.24), flesh)
	for finger in range(5):
		var thumb := finger == 4
		var x := handedness * (-.148 + finger*.098) if not thumb else -.185*handedness
		var hinge := Node3D.new()
		add_child(hinge)
		hinge.position = Vector3(x, -.265 + absf(x)*.2 if not thumb else -.123, .034)
		hinge.rotation.z = x * 1.7
		if thumb:
			hinge.rotation.z = -.77 * handedness
		var length: float = [.31,.37,.34,.27,.25][finger]
		var width: float = [.093,.105,.10,.082,.121][finger]
		var digit: Array[Node3D] = [hinge]
		var joint := hinge
		for segment in range(3):
			var segment_length: float = length * [.47,.31,.22][segment]
			var thickness: float = width * [1.0,.87,.74][segment]
			ellipsoid(joint,Vector3(0,-segment_length*.38,0),
				Vector3(thickness,segment_length+thickness*.70,thickness*.89),flesh)
			if segment == 2:
				ellipsoid(joint,Vector3(0,-segment_length*.60,thickness*.37),
					Vector3(thickness*.74,segment_length*.88,thickness*.32),keratin)
			else:
				var next := Node3D.new()
				joint.add_child(next)
				next.position.y = -segment_length
				joint = next
				digit.append(joint)
		joints.append(digit)
		if not thumb:
			ellipsoid(self,Vector3(x*.67,-.10,.115),Vector3(.032,.24,.043),flesh).rotation.z = x*.85


func pose(curl: float, phase: float) -> void:
	for i in range(joints.size()):
		var amount := clampf(curl + .15*sin(phase+i*.62), 0, 1)
		var joint: Array = joints[i]
		joint[0].rotation.x = -.12 - .61 * amount
		joint[1].rotation.x = -.13 - .94 * amount
		joint[2].rotation.x = -.09 - .67 * amount
