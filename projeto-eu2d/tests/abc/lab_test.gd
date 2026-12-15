extends SceneTree

func _initialize():
	run.call_deferred()

func run():
	var lab = load("res://tests/abc/TerrainABC.tscn").instantiate()
	root.add_child(lab)
	current_scene = lab
	var player = lab.get_node("Player")
	var ok := true
	for d in [4,2,8]:
		if d!=4:
			lab.density = d
			lab.assemble()
		await physics_frame
		var terrain = lab.terrain
		ok = ok and terrain.ids.size()==32 and terrain.surfaces.issues.is_empty()
		for id in terrain.textures:
			var item = terrain.ITEMS[id]
			var actual = 4 if d==8 and id in ["C010","C011"] else d
			ok = ok and terrain.textures[id].get_width()==item.width*actual
		print(d," px/u · ",terrain.surfaces.body.get_child_count()," pisos · ",terrain.solids.get_child_count()," paredes")
	for i in 15:
		await physics_frame
	Input.action_press("move_right")
	Input.action_press("run")
	for i in 5200:
		await physics_frame
		if not player.is_on_floor() or absf(player.position.y)>0.1:
			ok = false
			break
		if player.position.x>16364:
			break
	Input.action_release("move_right")
	Input.action_release("run")
	print("Laboratório ",player.position)
	ok = ok and player.position.x>16364 and player.position.x<16384
	print("PASS" if ok else "FAIL")
	quit(int(not ok))
