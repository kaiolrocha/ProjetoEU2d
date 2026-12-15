extends SceneTree

var level
var p
var states := {}
var failed := false

func _initialize():
	run.call_deferred()

func check(ok,label):
	print("OK " if ok else "FAIL ",label)
	failed = failed or not ok

func steps(n):
	for i in n:
		await physics_frame
		states[p.current_state] = true

func strike(action):
	var e = InputEventAction.new()
	e.action = action
	e.pressed = true
	Input.parse_input_event(e)
	await steps(2)
	e.pressed = false
	Input.parse_input_event(e)
	await steps(66)

func run():
	level = load("res://maps/elyndor/elyndor_blockout_v02.tscn").instantiate()
	root.add_child(level)
	current_scene = level
	p = level.get_node("Player")
	await steps(45)
	var ids = level.terrain.ids.duplicate()
	ids.merge(level.ridge.ids)
	check(ids.size()==32,str(ids.keys()))
	check(p.is_on_floor() and p.health.current_hp==100,"clareira")
	for e in level.get_node("Enemies").get_children():
		check(e.is_on_floor(),e.name)
	Input.action_press("move_left")
	await steps(105)
	Input.action_release("move_left")
	await steps(20)
	check(p.position.x>0 and p.position.x<40,"face E "+str(p.position))
	Input.action_press("jump")
	await steps(3)
	Input.action_release("jump")
	await steps(90)
	check(p.is_on_floor() and p.position.x>0,"salto junto à parede")
	p.health.take_damage(DamageHit.new(10,p.position+Vector2.RIGHT*120,Vector2.LEFT))
	await steps(70)
	check(p.position.x>0 and states.has("hurt"),"impacto junto à parede")
	Input.action_press("move_right")
	Input.action_press("crouch")
	await steps(50)
	Input.action_release("crouch")
	await steps(40)
	Input.action_press("run")
	await steps(65)
	Input.action_release("run")
	Input.action_release("move_right")
	await steps(70)
	await strike("attack")
	await strike("kick")
	check(states.has_all(["walk","run_start","run","run_stop","jump_rise","land","crouch_walk","attack_1","kick_1"]),str(states))
	p.health.take_damage(DamageHit.new(999))
	await steps(330)
	check(p.health.is_alive() and p.position.distance_to(Vector2(320,0))<1,"morte e retorno")
	Input.action_press("move_right")
	var reached = 0
	var lowest = 100
	var defeated := {}
	for frame in 6000:
		await steps(1)
		Input.action_release("jump")
		for e in level.get_node("Enemies").get_children():
			if e.health.is_dead():
				defeated[e.name] = true
			var distance = e.position.x-p.position.x
			if e.health.is_alive() and distance>0 and distance< (198 if e.name=="RootCentipede" else 106):
				if frame%60==0:
					print(e.name," ",distance," ",e.health.current_hp," ",p.current_state)
				if frame%5==0:
					for down in [true,false]:
						var ev = InputEventAction.new()
						ev.action = "kick"
						ev.pressed = down
						Input.parse_input_event(ev)
		lowest = mini(lowest,p.health.current_hp)
		if p.health.is_dead() or p.position.y>200:
			break
		if reached<level.ROUTE.size()-1:
			var r = level.ROUTE[reached+1]
			if p.position.x>r[0]+24:
				reached += 1
				print("trecho ",reached," ",p.position," hp ",p.health.current_hp)
			elif r[1]<level.ROUTE[reached][1] and p.position.x>r[0]-70 and p.is_on_floor() and p.current_state in ["walk","idle"] and frame%3==0:
				Input.action_press("jump")
		if p.position.x>9452:
			break
	Input.action_release("move_right")
	await steps(30)
	check(defeated.size()==4,"combate "+str(defeated))
	check(reached==13 and p.position.x>9430 and p.position.x<9472 and p.is_on_floor(),"percurso "+str(p.position)+" HP mínimo "+str(lowest))
	print("FAIL" if failed else "PASS")
	quit(int(failed))
