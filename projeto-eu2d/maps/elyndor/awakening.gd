extends Node2D

const Formation = preload("res://terrain/abc/formation.gd")
const ENV = "res://maps/elyndor/blockout_visual/"
# X, apoio, quantidade de superfícies. A última coluna termina em 9472.
const ROUTE = [
	[0,0,8],[1024,-32,3],[1408,-96,3],[1792,0,2],
	[2048,64,11],[3456,-32,3],[3840,-128,2],[4096,-224,3],
	[4480,-160,2],[4736,-64,10],[6016,32,11],[7424,-64,10],
	[8704,-160,2],[8960,-224,4]]
@export_enum("Econômico:2","Padrão:4","HD:8") var density := 4
var terrain = Formation.new()
var ridge = Formation.new()
var forests := []

func light_patch(center: Vector2, size: Vector2, color: Color, layer: int, radial := true):
	var tex = GradientTexture2D.new()
	tex.gradient = Gradient.new()
	tex.gradient.colors = PackedColorArray([color,Color(color,0)])
	tex.fill = GradientTexture2D.FILL_RADIAL if radial else GradientTexture2D.FILL_LINEAR
	tex.fill_from = Vector2(0.5,0.5 if radial else 1.0)
	tex.fill_to = Vector2(0.5,0.0)
	tex.width = 256
	tex.height = 256
	var glow = Sprite2D.new()
	glow.texture = tex
	glow.scale = size/256
	glow.position = center
	glow.z_index = layer
	glow.texture_filter = TEXTURE_FILTER_LINEAR
	add_child(glow)

func decoration(id: String, x: float, base: float, width: float, layer := -2):
	var sprite = Sprite2D.new()
	sprite.texture = load(ENV+id+"_blockout_visual.png")
	sprite.texture_filter = TEXTURE_FILTER_LINEAR
	sprite.scale = Vector2.ONE*width/sprite.texture.get_width()
	sprite.position = Vector2(x,base-sprite.texture.get_height()*sprite.scale.y/2)
	sprite.z_index = layer
	add_child(sprite)
	return sprite

func _ready():
	for f in [terrain,ridge]:
		f.density = density
		add_child(f)
	ridge.z_index = -4
	ridge.modulate = Color("8baeb6")
	terrain.shade = true
	for i in ROUTE.size():
		var r = ROUTE[i]
		terrain.terrace(r[0],r[1],r[2],i*5,8)
		light_patch(Vector2(r[0]+r[2]*64,r[1]+412),Vector2(r[2]*128,800),Color("061319fb"),1,false)
		for j in r[2]:
			var x = r[0]+j*128
			if (x/128)%3 != 1:
				decoration(["fern","flowers","grass","leaves"][(i+j*3)%4],x+57,r[1]+7,52+(i*17+j*13)%82,-1)
	# Faces de contenção e contrafortes fora do caminho.
	terrain.wall(0,-1152,["C004","C006","C005","C004","C002"],true,400)
	terrain.wall(9472,-1376,["C012","C011","C010","C012","C007"],true,400)
	for i in 5:
		terrain.place("B007",Vector2(-256,i*256))
		terrain.place("B009",Vector2(9472,i*256-224))
	terrain.finish()
	for cliff in [[1152,-320,["C008","C010","C009"],["C001","C005","C003"]],
			[3584,-576,["C012","C009","C011"],["C006","C004","C003"]],
			[5632,-352,["C007","C011","C008"],["C003","C004","C002"]],
			[7552,-448,["C010","C008","C007"],["C005","C002","C003"]]]:
		var x = cliff[0]
		var y = cliff[1]
		ridge.terrace(x,y,4,x/128,0)
		ridge.wall(x,y+111,cliff[2],false,256)
		ridge.wall(x+512,y+111,cliff[3],false,256)
		decoration("pillar",x+125,y+12,106,-5)
	# A camada distante é apenas cenário.
	for j in 4:
		ridge.place("B%03d" % (j+3),Vector2(3776,-465+j*128))
	ridge.patch(Vector2(3840,-337))
	ridge.finish()
	ridge.surfaces.body.collision_layer = 0
	ridge.surfaces.body.collision_mask = 0
	for item in [["roots",366,24,870],["stele",160,8,96],["pillar",947,9,108],
			["arch",1600,-80,446],["roots",2390,84,520],["pillar",3220,72,155],
			["stele",3610,-22,80],["arch",4250,-202,510],["flowers",4370,-215,108],
			["roots",5060,-40,726],["roots",5890,-45,450],["pillar",6240,43,172],
			["arch",6940,55,498],["stele",7300,42,92],["roots",8000,-40,814],
			["pillar",8800,-145,142],["arch",9220,-194,590],["stele",9250,-214,108]]:
		var sprite = decoration(item[0],item[1],item[2],item[3])
		if item[0]=="roots":
			sprite.modulate = Color("cadbd6")
			var crown = decoration("fern",item[1]-item[3]*0.08,sprite.position.y-sprite.texture.get_height()*sprite.scale.y/2+35,item[3]*0.42,-2)
			crown.modulate = Color("62796a")
			light_patch(Vector2(item[1]-item[3]*0.2,item[2]-item[3]*0.16),Vector2.ONE*item[3]*0.54,Color("4be4ee76"),-1)
	for x in [670,2710,4380,6420,8970]:
		light_patch(Vector2(x,-490),Vector2(1870,1530),Color("ffe1a993"),-6)
	for x in [1400,3750,5830,7840]:
		light_patch(Vector2(x,-240),Vector2(1330,1130),Color("6aaca956"),-3)
	for x in [40,1010,1880,3350,3910,4650,5890,7380,8660,9410]:
		var y = 0
		for r in ROUTE:
			if x>=r[0]:
				y = r[1]
		for i in 3:
			var plant = decoration(["fern","leaves","grass"][i],x+i*49,y+28,148-i*36,1)
			plant.modulate = Color("657569")
	for i in 2:
		var trees = decoration(["forest_far","forest_near"][i],0,0,4140,-9+i)
		forests.append(trees)
	var sky = ColorRect.new()
	sky.color = Color("779fa0")
	sky.position = Vector2(-2048,-2048)
	sky.size = Vector2(14500,4096)
	sky.z_index = -10
	add_child(sky)
	_process(0)

func _process(_delta):
	for i in forests.size():
		forests[i].position = Vector2(1000+($Camera2D.position.x-1000)*(0.94-i*0.04),-250+i*135)

func _unhandled_key_input(event):
	if event.is_pressed() and not event.echo and event.keycode==KEY_F3:
		terrain.guides.visible = not terrain.guides.visible
