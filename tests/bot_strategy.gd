extends SceneTree

var failed := false

func _initialize() -> void:
	run.call_deferred()

func check(ok: bool, label: String) -> void:
	print("OK " if ok else "FALHA ",label)
	failed = failed or not ok

func run() -> void:
	var w = load("res://scenes/maps/bot_graveyard.tscn").instantiate()
	root.add_child(w)
	current_scene = w
	await physics_frame
	var p = w.fighters[1]
	var b = w.brains[1]
	var s = p.get_node("Combat/Skills")
	p.position = Vector2(1700,696)
	w.hero.position = Vector2(1610,696)
	b.target = w.hero
	b.reaction = 1
	var kite = b.think(w,p,0.01)
	check(kite.attack and kite.move_x>0 and kite.aim.x<0,"Vesper recua mirando no inimigo")
	w.hero.position.x = 1535
	var hold = b.think(w,p,0.01)
	check(hold.attack and hold.move_x==0,"mantém distância na faixa ideal")
	w.hero.position.x = 1495
	var advance = b.think(w,p,0.01)
	check(advance.attack and advance.move_x<0,"avança atirando no limite de alcance")
	var frank = w.fighters[2]
	frank.position = Vector2(1625,696)
	var melee = w.brains[2]
	melee.target = p
	melee.reaction = 1
	var chase = melee.think(w,frank,0.01)
	check(chase.attack and chase.move_x>0,"Frank pressiona mesmo em alcance de ataque")
	melee.reset()
	w._home(2)
	w._home(0)
	w._home(1)
	w.progress.wallets[p] = 5000
	w.progress.xp[1] = w.progress.rules.xp_step*5
	w.progress.changed.emit()
	b.reset()
	b.think(w,p,0.1)
	var price := 0
	for item in s.inventory.slots:
		price += item.price
	check(price>0 and w.progress.wallets[p]==5000-price,"compras descontadas do ouro real")
	check(s.progress.talents.size()==2 and w.progress.talents.is_empty(),"talentos próprios nos níveis 3 e 6")
	check(w.progress.wallets[w.hero]==0 and w.skills.inventory.slots.is_empty(),"inventário do jogador intacto")
	p.position = Vector2(1700,696)
	w.hero.position = Vector2(1600,696)
	s.hp = int(p.max_hp*0.15)
	var retreat = b.think(w,p,0.3)
	check(retreat.move_x>0 and not b.recalling and retreat.attack and retreat.aim.x<0,"Vesper recua atirando no adversário visível fora das torres")
	w.hero.position = w.SPAWN
	var recall = b.think(w,p,0.3)
	check(b.recalling and recall.move_x==0,"canaliza retorno fora do perigo")
	w.step_player(1,recall,true,0.1)
	p.take_damage(5)
	check(w.seats[1].returning==0,"dano interrompe retorno")
	w._home(1)
	b.think(w,p,0.3)
	check(b.fallback and not b.recalling,"permanece em cura na base")
	s.hp = p.max_hp
	b.think(w,p,0.3)
	check(not b.fallback,"volta à batalha após cura")
	w.hero.position = Vector2(w.WIDTH-880,1596)
	b.think(w,p,0.3)
	check(b.lane==1,"reforça a rota inferior ameaçada")
	var inner = w.units.filter(func(u): return u.kind==w.Kind.TOWER and u.team==0 and not u.outer and u.lane==0)[0]
	p.position = Vector2(740,696)
	check(not b._valid(w,p,inner),"ignora torre selada")
	var tower = w.units.filter(func(u): return u.kind==w.Kind.TOWER and u.team==0 and u.outer and u.lane==0)[0]
	p.position = tower.position+Vector2(135,-24)
	s.hp = roundi(p.max_hp*0.4)
	b.reset()
	b.target = tower
	b.reaction = 1
	tower.focus = p
	tower.retaliation = 1
	var disengage = b.think(w,p,0.01)
	check(disengage.move_x>0 and disengage.attack,"sai atirando quando a torre foca o bot ferido")
	tower.retaliation = 0
	var escort = w.spawn(w.Kind.ZOMBIE,1,0,tower.position+Vector2(70,0))
	var covered = b.think(w,p,0.01)
	check(covered.move_x<=0 and covered.attack,"retoma cerco com cobertura de tropa")
	escort.position.x = w.WIDTH/2
	s.hp = s.maximum
	p.position = Vector2(740,696)
	for outer in [true,false]:
		for u in w.units.duplicate():
			if u.kind==w.Kind.TOWER and u.team==0 and u.lane==0 and u.outer==outer:
				u.take_damage(99999,true,0,p)
	await physics_frame
	var wing = w.brains[3]
	var partner = w.fighters[3]
	w._home(3)
	wing.lane = 1
	w.elapsed = w.siege_start-1
	wing._strategy(w,partner)
	check(not wing.pushing and wing.lane==1,"preserva a divisão inicial das rotas")
	w.elapsed = w.siege_start+1
	b.pushing = true
	b.lane = 0
	wing._strategy(w,partner)
	check(not wing.pushing and wing.lane==1,"não abandona rota sob invasão para seguir aliado")
	w.hero.position = w.SPAWN
	wing._strategy(w,partner)
	check(wing.pushing and wing.lane==0,"converge no cerco aliado quando a rota está segura")
	check(w.ally_order(3)=="" and w.ally_order(0)=="","Tab não revela ordens adversárias nem controla jogador")
	b.pushing = false
	wing.lane = 1
	w.elapsed = w.siege_commit+1
	wing._strategy(w,partner)
	check(wing.pushing and wing.lane==0,"reforço usa a rota aberta ao sair da base")
	check(w.siege_route(1)==0 and w.siege_route(0)==-1,"anuncia só o cerco dos aliados")
	partner.position = Vector2(755,696)
	wing.target = w.spawn(w.Kind.ZOMBIE,0,0,Vector2(785,720))
	wing.reaction = 1
	var passage = wing.think(w,partner,0.01)
	check(not passage.attack and passage.move_x==0,"não persegue tropa na passagem de cerco")
	wing.reset()
	check(not wing.pushing,"morte limpa a ordem de cerco")
	w._home(3)
	p.position = Vector2(610,1156)
	w.hero.position = Vector2(550,1156)
	var chosen = b._pick(w,p)
	check(chosen!=null and not w.is_fighter(chosen) and chosen.kind==w.Kind.CORE,"prioriza objetivo vulnerável")
	b.target = chosen
	b.pushing = true
	s.hp = roundi(p.max_hp*0.16)
	b._strategy(w,p)
	check(not b.fallback and not b.recalling,"atacante comprometido mantém pressão no núcleo")
	s.hp = s.maximum
	var blue = w.brains[2]
	w.fighters[2].position = w.SPAWN
	blue.think(w,w.fighters[2],0.3)
	check(blue.defending and not blue.pushing,"aliado protege o Guardião exposto")
	var other = w.brains[4]
	other._strategy(w,w.fighters[4])
	check(not other.pushing and w.siege_route(0)==-1,"não manda atacar uma base selada")
	check(w.ally_order(2)=="Defesa da base","Tab mostra defesa do aliado")
	check(w.guard_slot(0)==2,"apoio local recebe a guarda")
	w.fighters[2].active = false
	other._strategy(w,w.fighters[4])
	check(w.guard_slot(0)==4 and other.defending,"aliado assume defesa se apoio cair")
	check(w.ally_order(2)=="Revivendo","Tab informa aliado abatido")
	w.fighters[2].active = true
	other._strategy(w,w.fighters[4])
	check(not other.defending,"reserva libera defesa quando apoio retorna")
	p.position = Vector2(1500,696)
	blue.think(w,w.fighters[2],0.3)
	check(not blue.defending,"libera defesa quando acaba ameaça")
	escort.position = Vector2(610,720)
	blue._strategy(w,w.fighters[2])
	check(not blue.defending,"tropa isolada na rota não prende o apoio na base")
	escort.position.x = w.WIDTH/2
	p.position = Vector2(610,696)
	blue._strategy(w,w.fighters[2])
	check(blue.defending,"antecipa herói na rota sem torres")
	check(w.covered_routes(1,1)==[0,0],"não conta aliados na base nem rivais")
	blue.reset()
	var defender = w.fighters[2]
	defender.position = Vector2(1900,1596)
	p.position = Vector2(540,1156)
	blue.think(w,defender,0.3)
	check(blue.defending and blue.recalling,"defensor distante canaliza retorno")
	p.position = Vector2(1600,696)
	p.bleed_from(w.skills.hero.skill_a,func(victim,_amount): victim.take_damage(99999))
	p.ticks = 1
	p.next_tick = 0
	p.pull_time = 0.5
	p.step_movement(0.016,1,false,false,false)
	check(not p.active and p.pull_time==0.5 and w.seats[1].deaths==1,"sangramento fatal interrompe o movimento")
	w.queue_free()
	await process_frame
	quit(int(failed))
