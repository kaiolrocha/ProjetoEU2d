extends SceneTree

const DIR := "res://../terreno/a001/v02/"
const SOURCE := "elyndor_a001_surface_4x4_v02.png"
const SHA := "b722deb125bc90a812ca6bfd7c862888bdbba1aa3b483217b4e51805df546fcb"
var folder := OS.get_environment("TEMP").path_join("a001_v21")
var lab
var failed := false


func check(ok: bool, label: String) -> void:
	print("OK " if ok else "FAIL ", label)
	failed = failed or not ok


func _initialize() -> void:
	run.call_deferred()


func shot(label: String) -> void:
	for i in 3:
		await RenderingServer.frame_post_draw
	if root.get_texture().get_image().save_png(folder.path_join(label+".png")) != OK:
		failed = true


func verify_alpha(w: int, expected: int) -> void:
	var file := SOURCE if w == 2048 else "a001_%d.png" % w
	var img := Image.load_from_file(ProjectSettings.globalize_path(DIR+file))
	var before := img.get_data()
	lab.prepare_image(img)
	var after := img.get_data()
	var partial := 0
	var valid := true
	for i in range((208*w >> 11)*w*4+3, before.size(), 4):
		if before[i] < 255:
			partial += 1
			if w == 2048:
				valid = valid and before[i] == 254
			else:
				before[i] = 255
	check(valid and partial == expected and before == after, "%d alpha %d RGB + margin" % [w,partial])


func run() -> void:
	DirAccess.make_dir_recursive_absolute(folder)
	Engine.max_fps = 0
	lab = load("res://tests/a001/v21/A001v21.tscn").instantiate()
	root.add_child(lab)
	print(RenderingServer.get_video_adapter_name(), " ", root.size)
	check(FileAccess.get_sha256(ProjectSettings.globalize_path(DIR+SOURCE)) == SHA, "SHA-256")
	check(lab.images[0].get_width() == 512 and lab.mips, "512 + mips")
	for w in [2048,1024,512,256]:
		verify_alpha(w,{2048:128,1024:1962,512:2036,256:1602}[w])
	check(lab.fill_rect(Rect2(32,0,64,120)) == Rect2(32,111,64,9), "clip faces")
	check(not lab.fill_rect(Rect2(0,0,128,96)).has_area(), "empty")
	lab.bg = 2
	lab.get_node("HUD").hide()
	lab.guides = false
	for mode in 4:
		lab.select_mode(mode)
		lab.zoom_index = [3,2,0,2][mode]
		lab.refresh()
		for k in 12:
			await physics_frame
		check(lab.shape.shape.size == lab.physical_box().size and lab.shape.disabled == (mode == 0) and lab.find_children("*","CollisionShape2D",true,false).filter(func(n): return n.get_parent() is StaticBody2D).size() == 1, "box %d" % mode)
		await shot(["individual","quatro","dezesseis","sola"][mode])
		if mode == 0:
			lab.closed = false
			lab.refresh()
			await shot("aberto")
			lab.closed = true
		if mode == 1:
			lab.guides = true
			lab.get_node("HUD").show()
			lab.refresh()
			await shot("guias")
			lab.get_node("HUD").hide()
			lab.guides = false
	var p = lab.player
	check(p.is_on_floor() and absf(p.position.y)<0.1, "idle %s" % p.position)
	Input.action_press("move_right")
	for k in 45:
		await physics_frame
	check(p.is_on_floor() and p.current_state == "walk","walk %s" % p.position)
	await shot("andar")
	Input.action_press("run")
	var contact := true
	for k in 160:
		await physics_frame
		contact = contact and p.is_on_floor() and absf(p.position.y)<0.1
		if k == 51:
			await shot("corrida")
	check(contact and p.current_state == "run" and p.position.x>1024,"run %s" % p.position)
	Input.action_release("run")
	Input.action_release("move_right")
	lab.select_mode(2)
	lab.player.hide()
	for index in [1,2,3]:
		lab.load_width(index)
		for z in [0,2]:
			lab.zoom_index = z
			lab.refresh()
			for phase in 3:
				lab.camera.position.x = 1024 + phase*0.5/(2*lab.camera.zoom.x)
				await shot("pan_%d_%d_%d" % [lab.WIDTHS[index],z,phase])
	print("FAIL" if failed else "PASS")
	quit(int(failed))
