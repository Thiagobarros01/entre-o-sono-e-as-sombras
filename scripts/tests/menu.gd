extends SceneTree
func _initialize():
	run.call_deferred()
func run():
	var g=load("res://scenes/environments/Chapter.tscn").instantiate()
	root.add_child(g)
	var m=g.menu
	g.save.path="user://teste_config.cfg"
	g.save.config=ConfigFile.new()
	await process_frame
	var ok=paused and m.visible
	m.settings()
	m.keys()
	m.listen("use")
	var ev=InputEventKey.new()
	ev.physical_keycode=KEY_F
	ev.keycode=KEY_F
	ev.pressed=true
	m._input(ev)
	ok=ok and InputMap.action_get_events("use")[0].physical_keycode==KEY_F
	m.defaults()
	m.start(1)
	await physics_frame
	ok=ok and not paused and g.player.position.x>19
	ev.keycode=KEY_ESCAPE
	m._input(ev)
	ok=ok and paused
	m.main()
	var cfg=ConfigFile.new()
	ok=ok and cfg.load(g.save.path)==OK and cfg.get_value("casa","checkpoint")==1
	m.panel.get_child(3).pressed.emit()
	ok=ok and g.checkpoint==1 and not paused
	for cp in range(3,8):
		m.start(cp)
		await physics_frame
		m.main()
		m.panel.get_child(3).pressed.emit()
		await physics_frame
		ok=ok and g.checkpoint==cp and absf(g.player.position.x-g.SPAWN[cp])<.1
		ok=ok and g.lower.machines.cleared==[cp>=4,cp>=5]
	m.start(7)
	g.player.position.x=194.53
	await physics_frame
	Input.action_press("use")
	await physics_frame
	Input.action_release("use")
	for i in 536:await physics_frame
	ok=ok and paused and m.panel.get_child(3).text=="Rever desfecho"
	m.start(0)
	ok=ok and not g.save.read("finished",true)
	print("PASS menu, remapeamento, pausa, save e continuar" if ok else "FAIL menu")
	quit(0 if ok else 1)
