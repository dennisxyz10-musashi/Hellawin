extends SceneTree

var failed := false
var arena

func _initialize() -> void:
	run.call_deferred()

func frames(count: int) -> void:
	for i in count:
		await physics_frame

func check(ok: bool, label: String) -> void:
	print("OK " if ok else "FALHA ", label)
	failed = failed or not ok

func send(event: InputEvent) -> void:
	event.device = 0
	Input.parse_input_event(event)
	Input.flush_buffered_events()

func key(code: Key, pressed: bool) -> void:
	var event := InputEventKey.new()
	event.keycode = code
	event.physical_keycode = code
	event.pressed = pressed
	send(event)

func pad(code: JoyButton, pressed: bool) -> void:
	var event := InputEventJoypadButton.new()
	event.button_index = code
	event.pressed = pressed
	send(event)

func axis(id: JoyAxis, value: float) -> void:
	var event := InputEventJoypadMotion.new()
	event.axis = id
	event.axis_value = value
	send(event)

func run() -> void:
	arena = load("res://scenes/maps/duel.tscn").instantiate()
	root.add_child(arena)
	current_scene = arena
	await frames(5)
	var a = arena.blue
	var b = arena.red
	check(a.hp == 320 and b.hp == 250,"dois perfis")
	key(KEY_W,true)
	await frames(2)
	key(KEY_W,false)
	check(arena.ready_blue and not arena.ready_red,"confirmação independente")
	pad(JOY_BUTTON_A,true)
	await frames(2)
	pad(JOY_BUTTON_A,false)
	check(a.active and b.active,"início")
	key(KEY_D,true)
	await frames(15)
	check(a.position.x > 270 and b.position.x == 912,"teclado isolado")
	key(KEY_D,false)
	await frames(14)
	var pos: float = a.position.x
	axis(JOY_AXIS_LEFT_X,-1.0)
	await frames(15)
	check(b.position.x < 890 and absf(a.position.x-pos) < 1,"controle isolado")
	axis(JOY_AXIS_LEFT_X,0)
	await frames(15)
	a.position.x = 490
	b.position.x = 580
	axis(JOY_AXIS_RIGHT_X,-1)
	axis(JOY_AXIS_TRIGGER_RIGHT,1)
	await frames(10)
	axis(JOY_AXIS_TRIGGER_RIGHT,0)
	check(a.hp == 302 and b.hp == 250, "tiro do J2")
	key(KEY_Q,true)
	await frames(9)
	key(KEY_Q,false)
	check(b.hp == 211 and a.hp==302, "investida do J1 sem dano próprio")
	await frames(9)
	check(absf(a.position.x-490-a.get_node("Combat/Skills").hero.skill_a.reach)<0.1,"Q perfura J2")
	key(KEY_A,true)
	await frames(30)
	key(KEY_A,false)
	check(a.position.x - b.position.x >= 31.9, "colisão entre heróis")
	key(KEY_ESCAPE,true)
	await frames(2)
	check(paused,"pausa")
	key(KEY_ESCAPE,false)
	await frames(2)
	key(KEY_ESCAPE,true)
	await frames(2)
	key(KEY_ESCAPE,false)
	check(not paused,"retomada")
	b.take_damage(999)
	await frames(3)
	check(arena.over and not a.active,"fim de duelo")
	pad(JOY_BUTTON_START,true)
	await frames(4)
	pad(JOY_BUTTON_START,false)
	check(not paused and current_scene.choosing and current_scene.blue.hp==320,"revanche com Start")
	change_scene_to_file("res://scenes/maps/teams.tscn")
	await frames(5)
	arena = current_scene
	key(KEY_T,true)
	await frames(2)
	key(KEY_T,false)
	check(arena.fighters[0].get_node("Combat").index==1,"J1 escolhe Vesper")
	key(KEY_W,true)
	await frames(2)
	key(KEY_W,false)
	check(arena.confirmed.size()==1 and arena.fighters[1].get_node("Combat").index!=1,"reserva de herói")
	for i in 5:
		Input.action_press("pad%d_jump"%i)
	await frames(3)
	var picks := {}
	for fighter in arena.fighters:
		picks[fighter.get_node("Combat").index] = true
	check(picks.size()==6 and not arena.choosing,"seis escolhas únicas")
	for i in 5:
		Input.action_release("pad%d_jump"%i)
	for i in range(3,6):
		arena.fighters[i].take_damage(999)
	await frames(3)
	check(arena.over and arena.get_node("Canvas/Status").text=="Azul venceu!","vitória 3v3")
	key(KEY_R,true)
	await frames(4)
	key(KEY_R,false)
	check(current_scene.choosing and current_scene.confirmed.is_empty(),"nova seleção")
	change_scene_to_file("res://scenes/maps/neon_graveyard.tscn")
	await frames(6)
	var shop = current_scene.get_node("Display/BuildMenu")
	current_scene.progress.wallets[current_scene.hero] = 1500
	pad(JOY_BUTTON_BACK,true)
	await process_frame
	pad(JOY_BUTTON_BACK,false)
	check(paused and shop.visible,"View abre loja")
	pad(JOY_BUTTON_DPAD_RIGHT,true)
	await process_frame
	pad(JOY_BUTTON_DPAD_RIGHT,false)
	check(shop.selection==1,"direcional seleciona Bloodfang")
	for index in [3,1]:
		for state in [true,false]:
			var click := InputEventMouseButton.new()
			click.position = shop.purchases[index].get_global_rect().get_center()
			click.button_index = MOUSE_BUTTON_LEFT
			click.pressed = state
			root.push_input(click,true)
			await process_frame
		check(shop.selection==index,"clique seleciona "+str(index))
	var motion := InputEventMouseMotion.new()
	motion.position = shop.purchases[7].get_global_rect().get_center()
	root.push_input(motion,true)
	await process_frame
	check(shop.selection==1 and shop.item_name.text=="Bloodfang","hover preserva seleção")
	shop.buy_button.grab_focus()
	await process_frame
	pad(JOY_BUTTON_A,true)
	await process_frame
	pad(JOY_BUTTON_A,false)
	await process_frame
	check(shop.bag.slots.size()==1,"compra com A")
	shop.sell_button.grab_focus()
	await process_frame
	pad(JOY_BUTTON_A,true)
	await process_frame
	pad(JOY_BUTTON_A,false)
	await process_frame
	check(shop.confirm.visible,"confirmação de revenda")
	pad(JOY_BUTTON_B,true)
	await process_frame
	pad(JOY_BUTTON_B,false)
	await process_frame
	check(not shop.confirm.visible and shop.bag.sales==0 and shop.bag.slots.size()==1,"B cancela venda")
	pad(JOY_BUTTON_BACK,true)
	await process_frame
	pad(JOY_BUTTON_BACK,false)
	check(not paused and not shop.visible,"View retoma partida")
	quit(int(failed))
