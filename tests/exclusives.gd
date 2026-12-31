extends SceneTree
var failed := false

func _initialize() -> void:
	run.call_deferred()

func check(ok: bool, label: String) -> void:
	print("OK " if ok else "FALHA ",label)
	failed = failed or not ok

func run() -> void:
	var w = load("res://scenes/maps/neon_graveyard.tscn").instantiate()
	root.add_child(w)
	current_scene = w
	await physics_frame
	var h = w.hero
	var p = w.progress
	var s = w.skills
	var menu = w.get_node("Display/BuildMenu")
	var combat = h.get_node("Combat")
	var bag = s.inventory
	p.wallets[h]=30000
	for kit in 4:
		combat._select(kit)
		for i in range(20+6*kit,26+6*kit):
			var item = bag.CATALOG[i]
			menu._select(i)
			var gold: int = p.wallets[h]
			check(p.buy(h,i) and bag.value(item.id)==item.value and p.wallets[h]==gold-item.price and menu.item_name.text==item.title,item.title)
		check(bag.slots.size()==6 and not p.buy(h,0),"limite compartilhado")
		if kit==0:
			check(is_equal_approx(bag.value("pack_fury")+s.hero.ultimate.ally_haste,0.18),"aura da alcateia")
		if kit==1:
			var before: int = s.hp
			s.cast(1,Vector2.RIGHT)
			check(s.hp==before-23,"Pacto Estável")
		if kit==2:
			check(s.maximum==552,"Chassi Blindado")
		if kit==3:
			s.cast(1,Vector2.RIGHT)
			check(is_equal_approx(s.buff,s.hero.skill_b.duration+1) and is_equal_approx(s.cooldowns[s.hero.skill_b],s.hero.skill_b.cooldown*0.85),"Turbo e Fuga do Vento")
		combat._select(5)
		for item in bag.slots.duplicate():
			check(bag.value(item.id)==0 and p.sell(h,item) and not p.buy(h,bag.CATALOG.find(item)),"inativo e vendável "+item.title)
	change_scene_to_file("res://scenes/main.tscn")
	await scene_changed
	await physics_frame
	var arena = current_scene.get_node("CombatTraining")
	var actor = arena.get_node("Hero")
	var target = arena.get_node("Target")
	combat = actor.get_node("Combat")
	s = combat.get_node("Skills")
	bag = s.inventory
	for kit in 4:
		combat._select(kit)
		for i in range(20+6*kit,26+6*kit):
			bag.equip(bag.CATALOG[i],s.hero.hero_name)
		s.update_stats()
		actor.position = Vector2(510 if kit in [0,1] else 480,506)
		actor.velocity = Vector2.ZERO
		target.reset()
		target.position = Vector2(630,494)
		target.velocity = Vector2.ZERO
		await frames(4)
		match kit:
			0:
				s.cast(0,Vector2.RIGHT)
				await frames(19)
				check(target.ticks==5,"Garras de Prata Negra")
				s.receive_damage(100)
				var before: int = s.hp
				s._deal(target,50)
				check(s.hp==before+5,"Presas Sanguinárias")
			1:
				var extra = target.duplicate()
				extra.position.x = 710
				arena.add_child(extra)
				s.cast(0,Vector2.RIGHT)
				await frames(25)
				check(target.hp==332 and extra.hp==322,"Lança Carmesim no segundo alvo")
				check(is_equal_approx(actor.wings,0.15),"Asas de Polímero")
				extra.queue_free()
			2:
				s.cast(1,Vector2.RIGHT)
				await frames(4)
				check(s.grab_target==target,"Gancho além de 120 px")
				var before: int = target.hp
				s.receive_damage(100)
				check(target.hp==before-12 and s.hp==s.maximum-90,"Sobrecarga e resistência física")
				check(is_equal_approx(s.charge,1.30),"Bobina de Tesla")
				await frames(140)
			3:
				s.cast(0,Vector2.RIGHT)
				await frames(16)
				check(target.stun>0.50,"Gorro Cibernético")
				target.reset()
				target.position = Vector2(630,494)
				target.velocity = Vector2.ZERO
				s.cast(2,Vector2.RIGHT)
				await frames(160)
				check(is_equal_approx(target.slow_amount,0.45),"Ciclone Cortante")
		for item in bag.slots.duplicate():
			bag.sell(item)
	quit(int(failed))

func frames(count: int) -> void:
	for i in count:
		await physics_frame
