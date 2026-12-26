extends RefCounted
var config=ConfigFile.new()
var path="user://casa.cfg"
func _init():
	config.load(path)
func read(key,fallback):
	return config.get_value("casa",key,fallback)
func write(key,value):
	config.set_value("casa",key,value)
	if config.save(path)!=OK:push_warning("Falha ao salvar")
