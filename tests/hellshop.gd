extends SceneTree
var failed := false

func _initialize() -> void:
	run.call_deferred()

func check(ok: bool,label: String) -> void:
	print("OK " if ok else "FALHA ", label)
	failed = failed or not ok

func frames(n: int) -> void:
	for i in n:
		await physics_frame

func run() -> void:
	var w = load("res://scenes/maps/neon_graveyard.tscn").instantiate()
	root.add_child(w)
	current_scene = w
	await frames(5)
	var h = w.hero
	var p = w.progress
	var s = w.skills
	var bag = s.inventory
	var shop = w.get_node("Display/BuildMenu")
	p.wallets[h] = 10000
	h.position.x = 750
	check(not p.buy(h,0),"compra fora da base recusada")
	Input.action_press("build_menu")
	await frames(90)
	s.receive_damage(100)
	await frames(100)
	check(not w.at_base() and not shop.visible,"dano interrompe F")
	await frames(87)
	Input.action_release("build_menu")
	check(w.at_base() and s.hp > s.maximum-100 and s.hp < s.maximum,"retorno e cura gradual")
	s.receive_damage(999)
	await frames(90)
	check(s.hp==s.maximum,"base invulnerável")
	for i in 20:
		shop._select(i)
		var item = bag.CATALOG[i]
		check(shop.preview.texture.resource_path.ends_with("/"+str(item.id)+".png") and shop.details.text == item.description and shop.purchases[i].icon == item.icon,item.title)
	for i in 6:
		check(p.buy(h,i),"compra "+str(i))
	check(not p.buy(h,6) and not p.buy(h,0),"limite de seis")
	for amount in [225,112,67,67]:
		var gold: int = p.wallets[h]
		check(p.sell(h,bag.CATALOG[0]) and p.wallets[h]==gold+amount,"revenda "+str(amount))
		check(not p.sell(h,bag.CATALOG[0]) and p.buy(h,0),"recompra")
	var tower = w.units[6]
	for i in h.get_node("Combat").roster.size():
		h.get_node("Combat")._select(i)
		check(tower.is_structure() and s._deal(tower,100,true,s.hero.ultimate)==0,"ultimate "+s.hero.hero_name)
	w.queue_free()
	await process_frame
	var arena = load("res://scenes/maps/teams.tscn").instantiate()
	root.add_child(arena)
	current_scene = arena
	for prefix in ["key_","pad0_","pad1_","pad2_","pad3_","pad4_"]:
		Input.action_press(prefix+"jump")
	await frames(4)
	check(not arena.choosing and arena.fighters.size()==6,"seis confirmações independentes")
	var lycan = arena.fighters[0].get_node("Combat/Skills")
	var ally = arena.fighters[1].get_node("Combat/Skills")
	var enemy = arena.fighters[3].get_node("Combat/Skills")
	arena.fighters[1].position = arena.fighters[0].position + Vector2(52,0)
	lycan.ultimate = 4
	await frames(10)
	check(is_equal_approx(lycan.attack_rate(),1.25) and is_equal_approx(ally.attack_rate(),1.10) and is_equal_approx(enemy.attack_rate(),1.0),"aura do Lycan")
	lycan.inventory.equip(bag.CATALOG[17],"Lycan")
	ally.inventory.equip(bag.CATALOG[17],"Vesper")
	check(is_equal_approx(ally.attack_rate(),1.20),"Warbeat sem duplicar")
	quit(int(failed))
