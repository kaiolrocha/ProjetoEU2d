extends Node2D

const SurfaceMap = preload("res://terrain/family_a/surface_map.gd")
const ITEMS = preload("catalog.gd").ITEMS
const CELL = SurfaceMap.CELL
const ROUTE = [1,6,2,7,3,8,4,5,1,3,6,5,2,1,4,6,3]
var density := 4
var surfaces = SurfaceMap.new()
var tiles := []
var textures := {}
var solids := StaticBody2D.new()
var guides := Node2D.new()
var ids := {}
var shade := false
var chunks := {}

func _ready():
	texture_filter = TEXTURE_FILTER_LINEAR
	texture_repeat = TEXTURE_REPEAT_DISABLED
	surfaces.closed = false
	surfaces.profile = str(density*128)
	add_child(surfaces)
	add_child(solids)
	add_child(guides)
	guides.z_index = 10
	guides.hide()
	guides.draw.connect(_guides)

func place(id: String, at: Vector2, pivot = null):
	ids[id] = true
	if SurfaceMap.ITEMS.has(id):
		assert(at == at.snapped(Vector2.ONE*CELL))
		var part = ElyndorSurface.new()
		part.cell = Vector2i(at/CELL)
		part.id = id
		surfaces.pieces.append(part)
		return
	var info: Dictionary = ITEMS[id]
	if not textures.has(id):
		textures[id] = load(info.textures.get(str(density),info.textures["4"]))
	var offset = Vector2(info.origin[0],info.origin[1]) if pivot == null else pivot
	tiles.append([id,Rect2(at-offset, Vector2.ONE*info.width)])

func finish():
	surfaces.rebuild()
	assert(surfaces.issues.is_empty())
	for child in chunks.values():
		child.free()
	chunks.clear()
	# Camadas preservam a ordem inclusive nas bordas de cada região.
	var groups := {}
	for tile in tiles:
		var key = Vector2i(floori(tile[1].position.x/1024),int(tile[0].begins_with("C")))
		if not groups.has(key):
			groups[key] = []
		groups[key].append(tile)
	for key in groups:
		var region = Node2D.new()
		chunks[key] = region
		region.draw.connect(_paint.bind(region,groups[key]))
		add_child(region)
		move_child(region,0 if key.y==0 else surfaces.get_index())

func _paint(region, group):
	for tile in group:
		var box: Rect2 = tile[1]
		var tint = Color.WHITE
		if shade and tile[0]=="B008":
			tint = Color("a99e90")
		region.draw_texture_rect(textures[tile[0]],box,false,tint)

func _guides():
	for body in [solids,surfaces.body]:
		for c in body.get_children():
			var box = Rect2(c.position-c.shape.size/2,c.shape.size)
			guides.draw_rect(box,Color("26eaca42"))
			guides.draw_rect(box,Color("88ffdb"),false,2)
	for tile in tiles:
		guides.draw_rect(tile[1],Color("ffce7955"),false,1)

func solid(box: Rect2):
	var c = CollisionShape2D.new()
	c.shape = RectangleShape2D.new()
	c.shape.size = box.size
	c.position = box.get_center()
	solids.add_child(c)

# A linha x é a face externa, não a borda transparente da matriz.
func wall(x: int, y: int, stack: Array, physical := false, backing := 0):
	var side = ITEMS[stack[0]].orientation
	assert(side in ["E","O"])
	var start := y
	for id in stack:
		assert(ITEMS[id].orientation == side)
		# Um núcleo recuado mantém o vazio da face e fecha a junta de tamanhos mistos.
		if backing>0:
			for j in int(ITEMS[id].width/128):
				for k in range(64,backing,128):
					place("B005",Vector2(x-k-128 if side=="E" else x+k,y+j*128))
		place(id,Vector2(x-ITEMS[id].width if side=="E" else x,y))
		y += ITEMS[id].width
	if physical:
		solid(Rect2(x-96 if side=="E" else x,start,96,y-start))

# A faixa B começa 4 u antes do fim da pintura de A.
func terrace(x: int, y: int, count: int, seed_value: int, depth := 4):
	for i in count:
		place("A%03d" % ROUTE[(seed_value+i)%ROUTE.size()],Vector2(x+i*128,y))
	for j in depth:
		var i := 0
		while i < count:
			var k = (seed_value+i*3+j*5+i/4)%4
			if shade and k==1 and j==0:
				k = 2
			var big = i+1<count and j%2==0 and j+1<depth
			if j%2==1 and i<count-count%2:
				i += 2
				continue
			place("B%03d" % ((7 if big else 3)+k),Vector2(x+i*128,y+111+j*128))
			i += 2 if big else 1

func patch(at: Vector2):
	for i in 2:
		place(["B002","B002 Terra"][i],at+Vector2(i*64,0))
		for j in 4:
			place(["B001 Terra","B001"][(i+j)%2],at+Vector2(j*32,64+i*32))
