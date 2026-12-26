extends SceneTree
func _initialize():
	run.call_deferred()
func run():
	var g=load("res://scenes/environments/Chapter.tscn").instantiate()
	root.add_child(g)
	for key in g.room.mats: print(key," ",g.room.mats[key].albedo_color)
	for i in 12:await process_frame
	root.get_texture().get_image().save_png("res://docs/capturas/viewmenu.png")
	g.menu.settings()
	g.menu.keys()
	g.menu.credits()
	g.menu.home()
	g.testing=true
	g.menu.start(0)
	for i in 65:await process_frame
	root.get_texture().get_image().save_png("res://docs/capturas/viewstart.png")
	for lite in [true,false]:
		g.menu.video(lite)
		for i in 20:await process_frame
		var t=Time.get_ticks_msec()
		for i in 90:await process_frame
		print("lite=",lite," frames/sec ",90000.0/(Time.get_ticks_msec()-t)," draws ",Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME))
	g.menu.pause_menu=true
	g.menu.home()
	g.menu.resume()
	quit()
