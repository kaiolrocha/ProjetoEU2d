extends Node2D

const Formation = preload("res://terrain/abc/formation.gd")
const VIEWS = [[4096,-340,0.075],[640,-360,0.44],[2240,-472,0.31],[4416,-560,0.29],
		[640,125,0.46],[6510,-465,0.40],[7680,-449,0.35],[16320,-130,0.57],[12400,175,0.13]]
var terrain
var density := 4
var follow := true
var view := 1

func caption(title: String,x: float,y: float,size := 38):
	var label = Label.new()
	label.text = title
	label.position = Vector2(x,y)
	label.add_theme_font_size_override("font_size",size)
	label.modulate = Color("f5db9a")
	terrain.add_child(label)

func _ready():
	RenderingServer.set_default_clear_color(Color("193239"))
	assemble()
	select(1)
	follow = true

func assemble():
	if terrain:
		terrain.free()
	terrain = Formation.new()
	terrain.density = density
	add_child(terrain)
	terrain.terrace(0,0,64,0,6)
	terrain.terrace(8192,0,64,7,6)
	terrain.wall(0,-384,["C004","C002"],true)
	terrain.wall(16384,-384,["C010","C008"],true,256)
	caption("A   /   Superfícies",128,-606)
	caption("AB   /   Faixa de 4 u",248,410)
	for i in 8:
		var x = 128+i*128
		terrain.place("A%03d" % (i+1),Vector2(x,-448))
		caption("A%03d" % (i+1),x,-510,24)
	caption("B   /   Miolos e ajustes",1472,-896)
	caption("C   /   Leste",3456,-1056)
	caption("C   /   Oeste",3456,-608)
	var index := 0
	for id in Formation.ITEMS:
		var info = Formation.ITEMS[id]
		if info.family=="B":
			var x = 1456+(index%6)*278
			var y = -752+floori(index/6.0)*344
			terrain.place(id,Vector2(x,y))
			caption(id,x,y-42,25)
		else:
			var x = 3440+(index%6)*325
			var y = -912+floori((index-12)/6.0)*448
			terrain.place(id,Vector2(x,y),Vector2.ZERO)
			caption(id,x,y-42,25)
		index += 1
	caption("BC   /   4×4 + 8×8",6016,-784)
	for j in 3:
		terrain.place("B008",Vector2(6160+j*256,-640))
		terrain.place("B003",Vector2(6160+j*256,-384))
		terrain.patch(Vector2(6288+j*256,-384))
	terrain.wall(5952,-640,["C011","C009"],false,208)
	terrain.wall(7136,-640,["C005","C003"],false,208)
	caption("ABC   /   Quinas provisórias",7296,-832)
	terrain.terrace(7424,-640,4,2,0)
	terrain.wall(7424,-529,["C007","C012"],false,256)
	terrain.wall(7936,-529,["C001","C006"],false,256)
	caption("F3   /   Colisão",15920,-96)
	caption("Carga   /   8192 u",11072,-224,90)
	terrain.finish()

func select(n: int):
	view = n
	follow = false
	$Camera2D.position = Vector2(VIEWS[n][0],VIEWS[n][1])
	$Camera2D.zoom = Vector2.ONE*VIEWS[n][2]
	terrain.guides.visible = n==7

func _process(_delta):
	if follow:
		$Camera2D.position = $Player.position+Vector2(320,-92)
	$Interface/Help.text = "0–8 vistas   F seguir   F3 colisão   P perfil   +/− zoom    ·    %d px/u" % density

func _unhandled_key_input(e):
	if not e.is_pressed() or e.echo:
		return
	if e.keycode>=KEY_0 and e.keycode<=KEY_8:
		select(e.keycode-KEY_0)
	match e.keycode:
		KEY_F: follow = not follow
		KEY_F3: terrain.guides.visible = not terrain.guides.visible
		KEY_P:
			density = {2:4,4:8,8:2}[density]
			assemble()
			select(view)
		KEY_EQUAL,KEY_PLUS,KEY_KP_ADD: $Camera2D.zoom *= 1.25
		KEY_MINUS,KEY_KP_SUBTRACT: $Camera2D.zoom *= 0.8
