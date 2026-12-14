extends SceneTree

const FOLDER := "res://../terreno/a001/"
const SHA := "b722deb125bc90a812ca6bfd7c862888bdbba1aa3b483217b4e51805df546fcb"


func _initialize() -> void:
	var path := ProjectSettings.globalize_path(FOLDER)
	var file := path + "v02/elyndor_a001_surface_4x4_v02.png"
	if FileAccess.get_sha256(file) != SHA:
		quit(1)
		return
	var source := Image.load_from_file(file)
	var refs := {
		"oeste": Rect2i(0,0,128,2048),
		"leste": Rect2i(1920,0,128,2048),
		"sul": Rect2i(0,1920,2048,128)
	}
	for key in refs:
		var strip := source.get_region(refs[key])
		var output := path + "v21/" + str(key) + ".png"
		if strip.save_png(output) != OK or Image.load_from_file(output).get_data() != strip.get_data():
			quit(1)
			return
	var guide := Image.create_empty(2048,2048,false,Image.FORMAT_RGB8)
	guide.fill(Color("10605d"))
	guide.fill_rect(Rect2i(0,0,2048,208),Color("a991da"))
	if guide.save_png(path+"v21/A4_mapa.png") != OK:
		quit(1)
		return
	print("OK O E S RGBA + A4")
	quit()
