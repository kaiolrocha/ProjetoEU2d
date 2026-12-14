extends SceneTree

func _initialize() -> void:
	var folder := ProjectSettings.globalize_path("res://../terreno/a001/v02/")
	var source := Image.load_from_file(folder + "elyndor_a001_surface_4x4_v02.png")
	assert(source.get_size() == Vector2i(2048, 2048) and source.get_format() == Image.FORMAT_RGBA8)
	# Interpolar cores com peso de cobertura, sem alterar o original.
	source.convert(Image.FORMAT_RGBAF)
	for y in 2048:
		for x in 2048:
			var c := source.get_pixel(x, y)
			source.set_pixel(x, y, Color(c.r*c.a, c.g*c.a, c.b*c.a, c.a))
	for width in [1024, 512, 256, 128]:
		var img := Image.create_from_data(2048, 2048, false, source.get_format(), source.get_data())
		img.resize(width, width, Image.INTERPOLATE_LANCZOS)
		for y in width:
			for x in width:
				var c := img.get_pixel(x, y)
				if c.a > 0:
					img.set_pixel(x, y, Color(c.r/c.a, c.g/c.a, c.b/c.a, c.a))
				else:
					img.set_pixel(x, y, Color.TRANSPARENT)
		img.convert(Image.FORMAT_RGBA8)
		if img.save_png(folder + "a001_%d.png" % width) != OK:
			quit(1)
			return
	quit()
