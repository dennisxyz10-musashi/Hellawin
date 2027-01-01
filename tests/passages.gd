extends SceneTree

var failed := false
var world
var hero

func _initialize() -> void:
	run.call_deferred()

func frames(count: int) -> void:
	for i in count:
		await physics_frame

func check(ok: bool, label: String) -> void:
	print("OK " if ok else "FALHA ", label, " ",hero.position)
	failed = failed or not ok

func place(x: float, y: float) -> void:
	hero.position = Vector2(x,y)
	hero.velocity = Vector2.ZERO
	await frames(4)

func jump(down := false) -> void:
	Input.action_press("move_down" if down else "jump")
	await frames(2)
	Input.action_release("jump")
	Input.action_release("move_down")

func run() -> void:
	world = load("res://scenes/maps/neon_graveyard.tscn").instantiate()
	root.add_child(world)
	current_scene = world
	hero = world.hero
	var combat = hero.get_node("Combat")
	var tower
	world.countdown = 900
	for unit in world.units:
		unit.set_physics_process(false)
		if unit.team == 1 and unit.kind == world.Kind.TOWER and unit.outer and unit.lane == 1:
			tower = unit
	var camera := hero.get_node("Camera2D") as Camera2D
	await place(1500,696)
	await frames(60)
	var start_y: float = hero.position.y
	await jump()
	while hero.velocity.y<0:
		await physics_frame
	var height: float = start_y-hero.position.y
	var g: float = hero.profile.gravity
	var original := pow(hero.profile.jump_speed+g/120.0,2)/(2*g)
	check(absf(height-original*0.4375)<1,"salto físico em 43,75%")
	check(absf(camera.global_position.y-hero.position.y)<1,"câmera original")
	await frames(90)
	check(absf(camera.global_position.y-hero.position.y)<1,"câmera volta ao piso")
	await place(755,1156)
	await jump()
	while hero.velocity.y<0:
		await physics_frame
	check(absf(1156-hero.position.y-221)<2,"toque na passagem devolve 25% da perda")
	await frames(60)
	for x in world.PASSAGES:
		await place(x,696)
		for key in [KEY_S,KEY_DOWN,KEY_S,KEY_DOWN]:
			for pressed in [true,false]:
				var event := InputEventKey.new()
				event.keycode = key
				event.physical_keycode = key
				event.pressed = pressed
				Input.parse_input_event(event)
				Input.flush_buffered_events()
				await frames(2)
			await frames(48)
			if hero.position.y > 1595:
				break
		check(absf(hero.position.y-1596)<1,"descida " + str(x))
		for step in 4:
			Input.action_press("jump")
			await frames(96)
			Input.action_release("jump")
			await frames(3)
			if hero.position.y < 697:
				break
		check(absf(hero.position.y-696)<1,"subida " + str(x))
	for x in world.BRIDGES:
		await place(x,696)
		await jump(true)
		await frames(55)
		check(hero.position.y>950,"descida pela ponte "+str(x))
		await place(x,1596)
		Input.action_press("jump")
		await frames(96)
		Input.action_release("jump")
		await frames(3)
		check(hero.is_on_floor() and hero.position.y<1400,"subida pela ponte "+str(x))
	for x in [395,2949]:
		await place(x,696)
		await jump(true)
		await frames(35)
		check(absf(hero.position.y-696)<1,"base sólida "+str(x))
	await place(1672,696)
	await jump(true)
	await frames(35)
	check(absf(hero.position.y-986)<1,"descida central para a jungle")
	await place(1290,986)
	Input.action_press("move_right")
	var supported := true
	for i in 240:
		await physics_frame
		if not hero.is_on_floor() or absf(hero.position.y-986)>1:
			supported = false
			break
		if hero.position.x>=2054:
			break
	Input.action_release("move_right")
	check(supported and hero.position.x>=2054,"travessia horizontal da jungle sem buracos")
	for x in [1290,1412,1500,1582,1672,1762,1844,1932,2054]:
		await place(x,1296)
		for level in [986,696]:
			Input.action_press("jump")
			await frames(88)
			Input.action_release("jump")
			await frames(3)
			check(hero.is_on_floor() and absf(hero.position.y-level)<1,"subida jungle "+str(x))
		for level in [986,1296,1596]:
			await jump(true)
			await frames(47)
			check(hero.is_on_floor() and absf(hero.position.y-level)<1,"descida jungle "+str(x))
	await place(875,696)
	await jump(true)
	await frames(36)
	check(absf(hero.position.y-696)<1,"piso comum sólido")
	var mobile = get_nodes_in_group("one_way").filter(func(body): return body is AnimatableBody2D)[0]
	await place(mobile.position.x,894)
	await frames(15)
	var top: float = mobile.global_position.y - mobile.get_child(0).shape.size.y/2
	var feet: float = hero.global_position.y + hero.get_node("CollisionShape2D").shape.size.y/2
	check(hero.is_on_floor() and absf(feet-top)<1,"pouso na móvel")
	await jump(true)
	await frames(40)
	check(absf(hero.position.y-1156)<1,"descida na móvel")
	combat._select(1)
	for pair in [[1800,1800],[1800,2280],[2280,1800],[2280,2280]]:
		await place(pair[0],1596)
		var before: int = tower.hp
		combat.command(Vector2.RIGHT,true,false)
		await frames(3)
		hero.position.x = pair[1]
		await frames(52)
		var allowed: bool = pair[0]==2280 and pair[1]==2280
		check(tower.hp == before - (18 if allowed else 0), "tiro " + str(pair))
	var bag = world.skills.inventory
	bag.equip(bag.CATALOG[31],"Vesper")
	await place(2050,1596)
	var saved: int = tower.hp
	combat.command(Vector2.RIGHT,true,false)
	await frames(40)
	check(tower.hp==saved,"Mira não ignora defesa da torre")
	bag.sell(bag.CATALOG[31])
	await place(tower.position.x-150,1596)
	check(world.skills.cast(0,Vector2.RIGHT),"lança disparada perto da torre")
	await frames(52)
	check(tower.hp == tower.max_hp-18, "lança dentro do alcance não causa dano na torre")
	var plate = hero.get_node("Nameplate")
	world.skills.receive_damage(40)
	await frames(3)
	check(plate.caption == "Vesper" and is_equal_approx(plate.fraction, 0.84), "nome e vida reais")
	quit(int(failed))
