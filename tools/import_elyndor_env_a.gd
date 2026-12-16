extends SceneTree

## Executar com --headless --path projeto-eu2d --script ../tools/import_elyndor_env_a.gd
## Larguras nativas múltiplas de 16. A sobra lateral vira a transição entre períodos.
const OUTPUT := "res://sprites/environment/ancient_forest/env_a/"
const SOURCES := {
	"env_a01_chat": ["ENV 01 CHAT.png", 1280],
	"env_a01_gemini": ["ENV 01 GEMINI.jpeg", 2048],
	"env_a02_chat": ["ENG 02 CHAT.png", 1408],
	"env_a02_gemini": ["ENV 02 GEMINI.png", 2176],
	"env_a03_chat": ["ENV 03 CHAT.png", 1376],
	"env_a03_gemini": ["ENV 03 GEMINI.png", 2176],
	"env_a04_chat": ["ENV 04 CHAT.png", 1408],
	"env_a04_gemini": ["ENV 04 GEMINI.png", 2176],
}


func _initialize() -> void:
	var source_dir := ProjectSettings.globalize_path("res://").path_join("../arte-conceitual")
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(OUTPUT))
	for id in SOURCES:
		var source := Image.load_from_file(source_dir.path_join(SOURCES[id][0]))
		if source == null or not prepare(source, SOURCES[id][1], OUTPUT + id + ".png"):
			push_error("Falha na preparação de " + id)
			quit(1)
			return
	quit()


func prepare(source: Image, width: int, path: String) -> bool:
	var height := width * 9 / 16
	var overlap := source.get_width() - width
	var top := (source.get_height() - height) / 2
	if source.get_size() * 4 != Vector2i(4, 3) * source.get_width() or top < 0 or overlap < 2:
		return false
	# O enquadramento central remove as barras de A03 GEMINI e A04 CHAT.
	var strip := source.get_region(Rect2i(0, top, width, height))
	if strip.get_format() == Image.FORMAT_RGBA8:
		var rgba := strip.get_data()
		for i in range(3, rgba.size(), 4):
			if rgba[i] <= 5:
				rgba.encode_u32(i - 3, 0)
		strip.set_data(width, height, false, Image.FORMAT_RGBA8, rgba)

	# O primeiro texel continua o último. Mistura em alfa pré-multiplicado
	# só na área comum para evitar contaminar folhas com o RGB do vazio.
	for x in overlap:
		var t := smoothstep(0.0, overlap - 1, x)
		for y in height:
			var end := source.get_pixel(width + x, top + y)
			var start := strip.get_pixel(x, y)
			var alpha := lerpf(end.a, start.a, t)
			var pixel := Color.TRANSPARENT
			if alpha > 5.0 / 255.0:
				pixel = end.lerp(start, t * start.a / alpha)
				pixel.a = alpha
			strip.set_pixel(x, y, pixel)
	print(path, " ", strip.get_size(), " escala ", 4096.0 / width)
	return strip.save_png(path) == OK
