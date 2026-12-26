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
	print("PASS menu, remapeamento, pausa, save e continuar" if ok else "FAIL menu")
	quit(0 if ok else 1)
