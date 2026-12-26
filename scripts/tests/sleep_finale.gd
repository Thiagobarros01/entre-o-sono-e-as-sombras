extends SceneTree

const Finale = preload("res://scripts/systems/SleepFinale.gd")
const Stage = Finale.Stage

func _initialize() -> void:
	run.call_deferred()

func save_frame(output: String, name: String) -> void:
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(output.path_join(name+".png"))

func run() -> void:
	var game = load("res://scenes/environments/Chapter.tscn").instantiate()
	game.testing=true
	root.add_child(game)
	game.restart(20)
	if game.final_room==null or game.player==null:
		quit(1)
		return
	var player = game.player
	var finale: Node3D = game.final_room
	var args := OS.get_cmdline_user_args()
	var output := args[0] if not args.is_empty() and DisplayServer.get_name()!="headless" else ""
	var completed := {}
	var phase := 0
	var controls: Array[float] = []
	var control_delay := 0
	var next_obstacle := 0
	var capture_checked := false
	var round_started := false
	var roar_at_portal := false
	var jump_points := [1134.49,1140.46,1148.88,1156.46,1164.91,1173.46]
	for frame in range(9500):
		await physics_frame
		for action in ["left","right","run","duck","jump","use"]:
			Input.action_release(action)
		var x: float=player.position.x
		if frame%500==0:
			print("VII trace ",frame," x=",x," y=",player.position.y," phase=",phase," stage=",finale.stage," capture=",game.captured)
		if not output.is_empty():
			var scenes := {
				"pesadelo":finale.stage==Stage.PORTRAIT and x>1100.7 and x<1102.4,
				"enigmas":finale.stage==Stage.LAMPS and x>1123.2,
				"levitacao":finale.stage==Stage.LEVITATION and finale.clock>1.84,
				"rugido":finale.stage==Stage.LEVITATION and finale.roared and finale.clock>1.27,
				"fuga":capture_checked and finale.stage==Stage.ESCAPE and x>1158.4,
				"portal":finale.stage==Stage.PORTAL and finale.clock>.21,
				"acordar":finale.stage==Stage.WAKE and finale.clock>1.14,
				"mae_costas":finale.stage==Stage.WAKE and finale.clock>12.2,
				"mae":finale.stage==Stage.WAKE and finale.clock>22.8,
				"mae_humana":finale.true_waking and finale.clock>29.04,
				"maos_dadas":finale.true_waking and finale.clock>33.15,
				"mao_ossea":finale.hand_reveal>.95 and finale.clock>35.4
			}
			for name in scenes:
				if scenes[name] and not completed.has(name):
					await save_frame(output,name)
					completed[name]=true
		if game.delay>0: continue
		match phase:
			0:
				var target: float=[1065.88,1074.48,1087.0][next_obstacle]
				if game.checkpoint==21:
					phase=1
				elif not game.dawn.finished:
					if x<target:
						Input.action_press("right")
						Input.action_press("run")
					elif next_obstacle<2:
						Input.action_press("duck")
						if game.dawn.pursuit<.025: next_obstacle+=1
					elif frame%11==0:
						Input.action_press("use")
			1:
				if x<1105.3:
					Input.action_press("right")
					continue
				controls=solve_portrait(finale.portrait_state,finale.portrait_goal)
				if controls.is_empty():
					printerr("VII no portrait moves")
					quit(1)
					return
				phase=2
			2:
				if finale.stage==Stage.LAMPS:
					controls=solve_lamps(finale,finale.lamp_state,finale.lamp_goal)
					if controls.is_empty():
						printerr("VII no lamp moves")
						quit(1)
						return
					phase=3
				elif control_delay<=0:
					control_delay=apply_controls(controls,x)
				else: control_delay-=1
			3:
				if finale.stage==Stage.LEVITATION:
					phase=4
				elif control_delay<=0:
					control_delay=apply_controls(controls,x)
				else: control_delay-=1
			4:
				if game.captured>0 and game.checkpoint==22:
					capture_checked=true
					phase=5
					next_obstacle=0
			5:
				if game.captured>1:
					printerr("VII obstacle run failed x=",x," frontier=",finale.frontier," jump=",next_obstacle)
					quit(1)
					return
				if finale.stage==Stage.ESCAPE:
					round_started=true
					Input.action_press("right")
					var low := (x>1145.67 and x<1148.13) or (x>1161.72 and x<1164.14) or (x>1178.71 and x<1181.14)
					Input.action_press("duck" if low else "run")
					if next_obstacle<jump_points.size() and x>=jump_points[next_obstacle]:
						Input.action_press("jump")
						next_obstacle+=1
				elif finale.stage==Stage.PORTAL:
					roar_at_portal=roar_at_portal or finale.roar_trail.playing
				elif game.checkpoint==23:
					phase=6
			6:
				if finale.finished:
					if capture_checked and round_started and roar_at_portal and next_obstacle==jump_points.size() and game.captured==1 and finale.spoken>=7 and finale.true_waking and finale.hand_reveal>=.99 and finale.scenery.linked_claw.visible and finale.scenery.bedside_mother.visible and not finale.scenery.skeletal_mother.visible:
						print("VI-VII PASS frames=",frame," jumps=",next_obstacle," capture=",game.captured," cp=",game.checkpoint," dialogue=",finale.spoken)
						quit(0)
						return
					break
	printerr("VII timed out or assertions failed phase=",phase," x=",player.position.x," stage=",finale.stage)
	quit(1)

func apply_controls(controls: Array[float], x: float) -> int:
	if controls.is_empty(): return 0
	var distance := controls[0]-x
	if absf(distance)>.29:
		Input.action_press("right" if distance>0 else "left")
		return 0
	Input.action_press("use")
	controls.pop_front()
	return 8

func solve_portrait(state: Array, goal: Array) -> Array[float]:
	for a in range(3):
		for b in range(3):
			for c in range(3):
				if [(state[0]+a+c)%3,(state[1]+b+a)%3,(state[2]+c+b)%3]==goal:
					var route: Array[float]=[]
					for i in range(3):
						for j in range([a,b,c][i]): route.append(Finale.PORTRAITS[i])
					return route
	return []

func solve_lamps(finale: Node3D, state: int, goal: int) -> Array[float]:
	for mask in range(1,32):
		var value := state
		var route: Array[float]=[]
		for i in range(5):
			if (mask & (1<<i))!=0:
				value ^= finale.toggle_mask(i)
				route.append(Finale.SWITCHES[i])
		if value==goal: return route
	return []
