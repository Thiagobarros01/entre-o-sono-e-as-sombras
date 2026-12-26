extends CanvasLayer
var game
var panel=VBoxContainer.new()
var shade=ColorRect.new()
var pause_menu=false
var waiting=""
var page=""
var font=SystemFont.new()
var labels={"left":"Esquerda","right":"Direita","up":"Fundo","down":"Frente","jump":"Pular","run":"Correr","duck":"Agachar","use":"Interagir"}
func _ready():
	layer=8
	process_mode=Node.PROCESS_MODE_ALWAYS
	game=get_parent()
	font.font_names=PackedStringArray(["Georgia","Times New Roman"])
	add_child(shade)
	shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	shade.color=Color(.011,.027,.043,.58)
	add_child(panel)
	panel.position=Vector2(88,94)
	panel.add_theme_constant_override("separation",6)
	volume(game.save.read("volume",.8))
	video(game.save.read("lite",false))
	if game.save.read("full",false):DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN)
	home()
func clear(id):
	waiting=""
	page=id
	for c in panel.get_children():
		panel.remove_child(c)
		c.queue_free()
	panel.position.y=48 if id=="keys" else 112
func title(msg,size=43):
	var l=Label.new()
	l.text=msg
	l.add_theme_font_override("font",font)
	l.add_theme_font_size_override("font_size",size)
	l.add_theme_color_override("font_color",Color("eadabe"))
	panel.add_child(l)
func button(msg,cb):
	var b=Button.new()
	b.flat=true
	b.alignment=HORIZONTAL_ALIGNMENT_LEFT
	b.text=msg
	b.custom_minimum_size=Vector2(314,38)
	b.add_theme_font_size_override("font_size",21)
	b.add_theme_color_override("font_color",Color("bfd0d2"))
	b.add_theme_color_override("font_hover_color",Color("ffca84"))
	b.pressed.connect(cb)
	panel.add_child(b)
	return b
func home():
	get_tree().paused=true
	show()
	clear("home")
	title("E N T R E   O   S O N O",28)
	title("E AS SOMBRAS",58)
	title(" ",19)
	if pause_menu:
		button("Retomar",resume).grab_focus()
		button("Reiniciar trecho",start.bind(game.checkpoint))
	else:
		var cp=game.save.read("checkpoint",-1)
		var done=cp==7 and game.save.read("finished",false)
		var cont=button("Rever desfecho" if done else "Continuar",start.bind(cp))
		cont.disabled=cp<0
		var newgame=button("Novo jogo",start.bind(0))
		if cp<0:newgame.grab_focus()
		else:cont.grab_focus()
	button("Configurações",settings)
	if pause_menu:button("Menu principal",main)
	else:button("Créditos",credits)
	button("Sair",get_tree().quit)
func chapters():
	clear("chapters")
	title("Capítulos")
	for row in [["I - A casa",7],["II - A Vigília",9],["III - O quarto impossível",13],["IV - O reservatório dos que dormem",15],["V - O berçário vazio",17],["VI - Antes do amanhecer",19],["VII - O quarto que ficou",21]]:
		button(row[0],start.bind(row[1]))
	button("Voltar",settings)
func main():
	pause_menu=false
	game.restart(0)
	home()
func start(cp):
	if cp==21 and page=="chapters":game.final_room.new_puzzle_seed()
	if cp==0:game.save.write('finished',false)
	game.restart(cp)
	game.mark(cp)
	resume()
func resume():
	hide()
	get_tree().paused=false
func credits():
	clear("credits")
	title("Créditos")
	title("\nENTRE O SONO E AS SOMBRAS\nCapítulo I   ·   A casa\n\nConcepção    Thiago\nDesenvolvimento e arte procedural    Codex\nGodot 4.8    /    Blender 5.3\n",23)
	button("Voltar",home).grab_focus()
func volume(v):
	AudioServer.set_bus_volume_db(0,linear_to_db(maxf(v,.00001)))
func video(lite):
	game.lights.lite=lite
	get_viewport().scaling_3d_scale=.74 if lite else 1.0
	game.lights.env.glow_enabled=not lite
func toggle_video():
	video(not game.lights.lite)
	game.save.write("lite",game.lights.lite)
	settings()
func fullscreen():
	var full=DisplayServer.window_get_mode()!=DisplayServer.WINDOW_MODE_FULLSCREEN
	DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN if full else DisplayServer.WINDOW_MODE_WINDOWED)
	game.save.write("full",full)
	settings()
func settings():
	clear("settings")
	title("Configurações")
	title("Volume geral",23)
	var slider=HSlider.new()
	slider.max_value=1
	slider.step=.01
	slider.value=game.save.read("volume",.8)
	slider.value_changed.connect(func(v):volume(v);game.save.write("volume",v))
	panel.add_child(slider)
	slider.grab_focus()
	button("Vídeo   ·   "+("Econômico" if game.lights.lite else "Cinematográfico"),toggle_video)
	button("Alternar tela cheia",fullscreen)
	button("Controles",keys)
	button("Capítulos",chapters)
	button("Voltar",home)
func keys():
	clear("keys")
	title("Controles")
	for key in labels:
		var names=PackedStringArray()
		for code in game.bindings[key]:names.append(OS.get_keycode_string(code))
		button(labels[key]+"    ·    "+" / ".join(names),listen.bind(key))
	button("Restaurar padrões",defaults)
	button("Voltar",settings).grab_focus()
func defaults():
	game.bindings=game.defaults.duplicate(true)
	game.bind()
	game.save.write("keys",game.bindings)
	keys()
func listen(key):
	waiting=key
	panel.get_child(0).text="Pressione uma tecla"
func _input(e):
	if not (e is InputEventKey and e.pressed and not e.echo):return
	if waiting!="":
		if e.keycode!=KEY_ESCAPE:
			var code=e.physical_keycode
			for key in game.bindings:
				if key!=waiting and game.bindings[key].has(code):
					panel.get_child(0).text="Tecla em uso"
					return
			game.bindings[waiting]=[code]
			game.save.write("keys",game.bindings)
			game.bind()
		keys()
		get_viewport().set_input_as_handled()
	elif e.keycode==KEY_ESCAPE:
		get_viewport().set_input_as_handled()
		if not visible:
			pause_menu=true
			home()
		elif page!="home":home()
		elif pause_menu:resume()
