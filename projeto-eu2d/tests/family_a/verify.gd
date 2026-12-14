extends SceneTree

var lab
var failed := false
var states := {}
var contacts := true


func _initialize() -> void:
	run.call_deferred()


func check(ok: bool, label: String) -> void:
	print("OK " if ok else "FAIL ", label)
	failed = failed or not ok


func steps(n: int, grounded := true) -> void:
	for k in n:
		await physics_frame
		var p = lab.player
		states[p.current_state] = true
		if grounded:
			contacts = contacts and p.is_on_floor() and absf(p.position.y)<0.1


func run() -> void:
	lab = load("res://tests/family_a/FamilyA.tscn").instantiate()
	root.add_child(lab)
	var map = lab.terrain
	check(not lab.mips and map.texture_filter==CanvasItem.TEXTURE_FILTER_LINEAR,"Linear sem mips")
	check(map.ITEMS.size()==8 and map.profile=="512","catálogo e padrão")
	for i in 8:
		var key := "A%03d" % (i+1)
		var info: Dictionary = map.ITEMS[key]
		check(info.id==key and FileAccess.get_sha256(ProjectSettings.globalize_path("res://../"+info.source))==info.sha256,key+" SHA")
		check(info.box==[128,128] and info.cells==[4,4] and info.scale*info.size[0]==128 and info.origin[1]*info.size[1]==info.support and info.margin+info.depth==128,key+" geometria")
		for width in ["256","512","1024"]:
			var record: Dictionary = info.textures[width]
			var tex: Texture2D = load(record.path)
			var img := tex.get_image()
			var bytes := img.get_data()
			var w := int(width)
			var opaque := true
			for j in range(roundi(w*info.origin[1])*w*4+3,w*w*4,4):
				if bytes[j]!=255:
					opaque = false
					break
			check(img.has_mipmaps() and img.get_format()==Image.FORMAT_RGBA8 and img.get_size()==Vector2i(w,w) and opaque and record.scale*w==128,key+" "+width+" RGBA8 núcleo+mips")
	check(map.ITEMS.A007.west=="rocha" and map.ITEMS.A007.east=="terra" and map.ITEMS.A008.west=="terra" and map.ITEMS.A008.east=="musgo","direções")
	var box := Rect2(0,0,128,128)
	check(map.Backing.area(box,115,box)==Rect2(0,111,128,17) and map.Backing.area(box,115,Rect2(32,0,64,120))==Rect2(32,111,64,9),"fechamento e recorte")
	for i in 8:
		lab.cursor = i
		lab.original = true
		lab.assemble()
		check(lab.source.visible and lab.source.texture.get_width()==2048 and lab.source.position.y==-13 and lab.source.scale==Vector2.ONE/16,"fonte %d"%(i+1))
	lab.original = false
	lab.select_mode(0)
	for key in [KEY_G,KEY_C,KEY_V,KEY_F,KEY_B,KEY_H,KEY_M,KEY_Z,KEY_E,KEY_PAGEDOWN]:
		var event := InputEventKey.new()
		event.keycode = key
		event.pressed = true
		lab._input(event)
	check(lab.grid and lab.colliders and not lab.guides and not map.closed and lab.bg==1 and not lab.get_node("HUD").visible and lab.mips and map.texture_filter==CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS and lab.camera.zoom.x==4 and map.profile=="1024" and lab.cursor==1,"controles de inspeção")
	map.closed = true
	lab.profile_index = 1
	lab.mips = false
	lab.select_mode(0)
	var other := ElyndorSurface.new()
	other.cell = Vector2i(3,3)
	map.pieces.append(other)
	map.rebuild()
	check(map.issues.size()==1 and map.occupancy.size()==16,"bloqueio de sobreposição")
	other.cell = Vector2i(5,0)
	other.id = "A005"
	map.rebuild()
	check(map.body.get_child_count()==2 and not map.occupancy.has(Vector2i(4,0)) and map.anchors[other.cell]=="A005","vazio, reposição e troca")
	map.pieces.pop_back()
	map.rebuild()
	check(map.occupancy.size()==16,"remoção")
	for mode in 5:
		lab.select_mode(mode)
		var valid := true
		for index in [8,6,64,3,1][mode]:
			lab.cursor = index
			lab.assemble()
			valid = valid and map.occupancy.size()==lab.count*16 and map.body.get_child_count()==1 and map.body.get_child(0).shape.size==Vector2(128*lab.count,128)
			if mode==2:
				valid = valid and map.anchors[Vector2i.ZERO]=="A%03d"%(1+floori(index/8.0)) and map.anchors[Vector2i(4,0)]=="A%03d"%(1+index%8)
		check(valid,"sequências modo %d"%(mode+1))
	check(map.textures.size()==8 and map.occupancy.size()==256,"2048 u / 8 texturas")
	lab.select_mode(5)
	await steps(20,false)
	Input.action_press("move_right")
	await steps(45)
	Input.action_press("run")
	await steps(205)
	check(lab.player.position.x>1450 and lab.player.current_state=="run","corrida entre módulos %s"%lab.player.position)
	Input.action_release("move_right")
	Input.action_release("run")
	await steps(50)
	Input.action_press("move_left")
	var x: float = lab.player.position.x
	await steps(30)
	check(contacts and lab.player.position.x<x,"apoio e inversão")
	states.erase("land")
	states.erase("jump_fall")
	Input.action_press("jump")
	await steps(8,false)
	Input.action_release("jump")
	await steps(95,false)
	Input.action_press("crouch")
	await steps(50)
	Input.action_release("crouch")
	Input.action_release("move_left")
	check(contacts and lab.player.is_on_floor() and states.has_all(["idle","walk","run_start","run","run_stop","jump_rise","jump_fall","land","crouch_walk"]),str(states))
	lab.select_mode(6)
	await steps(10,false)
	for i in range(2,lab.decor.get_child_count()):
		var sprite: Sprite2D = lab.decor.get_child(i)
		var img := sprite.texture.get_image()
		var y := floori(img.get_height()*0.5 - sprite.position.y/sprite.scale.y)
		var contact := 0
		for column in img.get_width():
			if img.get_pixel(column,y).a > 0.75:
				contact += 1
		check(contact >= 2,"base em contato %s (%d px)"%[sprite.texture.resource_path,contact])
	check(lab.decor.visible and lab.player.is_on_floor(),"ambiente")
	print("FAIL" if failed else "PASS")
	quit(int(failed))
