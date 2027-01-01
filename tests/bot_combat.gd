extends SceneTree

const Tactics = preload("res://scripts/input/bot_combat.gd")
var failed := false

func _initialize() -> void:
	run.call_deferred()

func check(ok: bool,label: String) -> void:
	print("OK " if ok else "FALHA ",label)
	failed = failed or not ok

func run() -> void:
	var w = load("res://scenes/maps/bot_graveyard.tscn").instantiate()
	root.add_child(w)
	current_scene = w
	await physics_frame
	var p = w.fighters[1]
	var enemy = w.hero
	var combat = p.get_node("Combat")
	var s = combat.get_node("Skills")
	var b = w.brains[1]
	p.position = Vector2(1700,696)
	enemy.position = Vector2(1600,696)
	enemy.velocity = Vector2(0,-230)
	b.target = enemy
	b.reaction = 1
	b.cast_delay = 0
	var response = b.think(w,p,0.01)
	check(response.has_skill(1),"Vesper prepara o pacto com vida alta")
	s.hp = roundi(s.maximum*0.38)
	b.cast_delay = 0
	response = b.think(w,p,0.01)
	check(response.has_skill(0) and response.aim.y<0,"Vesper poupa vida e antecipa o salto")
	check(Tactics.aim(Vector2.LEFT*90,enemy.velocity,0,1)==Vector2.LEFT,"corpo a corpo mira diretamente")
	s.hp = s.maximum
	s.silence = 1
	check(Tactics.choose(w,p,enemy,true)==-1,"silêncio bloqueia decisão de conjurar")
	s.silence = 0
	combat._select(2)
	check(Tactics.choose(w,p,enemy,true)==1,"Frank usa o agarrão a 100 px")
	enemy.position.x = 1665
	check(Tactics.choose(w,p,enemy,true)==0,"Frank lança alvo próximo")
	enemy.position.x = 1520
	check(Tactics.choose(w,p,enemy,true)==-1,"Frank guarda Q e E fora de alcance")
	combat._select(4)
	var creep = w.spawn(w.Kind.ZOMBIE,0,0,Vector2(1610,720))
	b.target = creep
	b.cast_delay = 0
	response = b.think(w,p,0.01)
	check(response.has_skill(1),"Phantom escolhe uma tropa para possuir")
	response.apply_combat(combat)
	check(creep.team==1 and creep.possession>0,"posse efetiva")
	combat._select(5)
	s.hp = roundi(s.maximum*0.5)
	check(Tactics.choose(w,p,enemy,true)==1,"Ankh prioriza proteção")
	enemy.position.x = 1660
	check(Tactics.retreat_skill(p,enemy)==1,"Ankh protege a retirada sob ameaça")
	s.shield = 20
	check(Tactics.retreat_skill(p,enemy)==-1,"Ankh preserva o escudo ativo")
	enemy.position.x = 1520
	s.hp = s.maximum
	combat._select(6)
	check(Tactics.choose(w,p,enemy,true)==0,"Banshee reserva o empurrão")
	w.progress.xp[1] = w.progress.rules.xp_step*11
	check(Tactics.choose(w,p,enemy,true)==0,"ultimate curta fora do alcance")
	enemy.position.x = 1640
	check(Tactics.choose(w,p,enemy,true)==2,"Banshee usa ultimate perto do alvo")
	check(Tactics.retreat_skill(p,enemy)==-1,"preserva o empurrão além do alcance")
	enemy.position.x = 1660
	s.hp = roundi(s.maximum*0.15)
	b.fallback = true
	b.reaction = 1
	b.cast_delay = 0
	response = b.think(w,p,0.01)
	check(response.has_skill(1) and not response.attack and response.move_x>0,"Banshee afasta o perseguidor sem parar a retirada")
	response.apply_combat(combat)
	check(enemy.pull_time>0 and enemy.goal.x<enemy.position.x,"empurrão afasta o perseguidor")
	check(Tactics.retreat_skill(p,enemy)==-1,"respeita a recarga da defesa")
	s.hp = s.maximum
	b.reset()
	combat._select(7)
	enemy.position.x = 1520
	check(Tactics.choose(w,p,enemy,true)==2,"Cerberus combina as cabeças")
	combat._select(8)
	check(Tactics.choose(w,p,enemy,true)==0,"Jack usa barragem a distância")
	combat._select(3)
	check(Tactics.choose(w,p,enemy,true)==0,"Saci não desperdiça furacão longe do alvo")
	combat._select(0)
	check(Tactics.choose(w,p,enemy,true)==-1,"Lycan preserva investida fora do alcance")
	enemy.position.x = 1680
	check(Tactics.retreat_skill(p,enemy)==1,"Lycan enfraquece perseguidor próximo")
	s.silence = 1
	check(Tactics.retreat_skill(p,enemy)==-1,"retirada respeita silêncio")
	s.silence = 0
	combat._select(10)
	enemy.position.x = p.position.x-120
	s.cooldowns.clear()
	s.cooldowns[s.hero.skill_a] = 1.0
	s.cooldowns[s.hero.ultimate] = 1.0
	var victim = enemy.get_node("Combat/Skills")
	var saved_hp: int = victim.hp
	victim.hp = victim.maximum
	check(Tactics.choose(w,p,enemy,true)==-1,"Boitatá conserva distância contra alvo saudável")
	victim.hp = 35
	check(Tactics.choose(w,p,enemy,true)==1,"Boitatá tenta finalizar com a espiral")
	victim.hp = saved_hp
	s.ultimate = 1
	check(Tactics.choose(w,p,enemy,true)==1,"espiral aproxima a aura de fogo")
	s.ultimate = 0
	enemy.position.x = p.position.x-30
	check(Tactics.choose(w,p,enemy,true)==1,"espiral reage ao contato corpo a corpo")
	combat._select(0)
	var boss = w.units.filter(func(u): return u.kind==w.Kind.CORE and u.team==0)[0]
	boss.marked = p.position-Vector2(40,0)
	boss.warning = w.rules.warning_time
	check(Tactics.evade(w,p,1)==0,"tempo de reação")
	boss.warning = 0.25
	check(Tactics.evade(w,p,1)==1,"sai da marca pelo lado mais próximo")
	check(Tactics.evade(w,p,0)==0,"ignora golpe aliado")
	boss.marked.x -= 160
	check(Tactics.evade(w,p,1)==0,"não se desvia fora da área")
	var old_pos: Vector2 = p.position
	p.position = Vector2(290,1156)
	boss.marked = Vector2(320,1156)
	check(Tactics.evade(w,p,1)==1,"não tenta escapar pela barreira azul")
	var red = w.units.filter(func(u): return u.kind==w.Kind.CORE and u.team==1)[0]
	var old_enemy: Vector2 = enemy.position
	enemy.position = Vector2(w.WIDTH-290,1156)
	red.marked = Vector2(w.WIDTH-320,1156)
	red.warning = 0.25
	check(Tactics.evade(w,enemy,0)==-1,"não tenta escapar pela barreira vermelha")
	p.position = old_pos
	enemy.position = old_enemy
	red.warning = 0
	boss.warning = 0
	var snapshot = preload("res://scripts/systems/fighter_snapshot.gd")
	s.shield_time = 1.7
	s.pending_slot = 1
	s.grab_time = 0.4
	p.rooted = 0.3
	combat.full_cycle = 0.52
	var state := snapshot.capture(p)
	var remote = w.fighters[3]
	snapshot.apply(remote,state)
	var copy = remote.get_node("Combat/Skills")
	check(copy.shield_time==1.7 and copy.pending_slot==1 and copy.grab_time==0.4,"réplica recebe tempos e habilidade pendente")
	check(remote.rooted==0.3 and remote.get_node("Combat").full_cycle==0.52,"réplica recebe controle e ciclo de ataque")
	creep.position = Vector2(2100,696)
	test_support(w)
	quit(int(failed))

func test_support(w) -> void:
	var blue = w.fighters[0]
	var red = w.fighters[1]
	var ally = w.fighters[2]
	var skills = blue.get_node("Combat/Skills")
	var partner = ally.get_node("Combat/Skills")
	blue.position = Vector2(1510,696)
	red.position = Vector2(1610,696)
	ally.position = Vector2(1540,696)
	blue.get_node("Combat")._select(4)
	red.get_node("Combat")._select(4)
	var other = red.get_node("Combat/Skills")
	check(skills.cast(0,Vector2.RIGHT) and skills.rift_center.is_equal_approx(red.position),"fenda azul atravessa aliado e alcança vermelho")
	check(other.cast(0,Vector2.LEFT) and other.rift_center.is_equal_approx(ally.position),"fenda vermelha encontra primeiro azul")
	red.position = Vector2(1420,696)
	var reach: float = skills.hero.skill_a.reach
	check(skills._rift_point(Vector2.LEFT,skills.hero.skill_a).is_equal_approx(blue.position+Vector2.LEFT*reach),"fenda segue até o limite sem revelar o adversário escondido")
	blue.get_node("Combat")._select(2)
	check(not skills.grip_candidate(),"agarrão respeita a névoa")
	ally.position.x = 1380
	check(skills.grip_candidate()==red,"visão compartilhada libera agarrão")
	ally.position.x = 1540
	blue.get_node("Combat")._select(4)
	var hidden = w.spawn(w.Kind.ZOMBIE,1,0,Vector2(1410,696))
	check(not skills.cast(1,Vector2.LEFT) and skills.cooldowns.get(skills.hero.skill_b,0)==0,"posse sem tropa visível preserva recarga")
	var right = w.spawn(w.Kind.ZOMBIE,1,0,Vector2(1610,696))
	var left = w.spawn(w.Kind.SKELETON,1,0,Vector2(1460,696))
	check(skills.possession_candidate(Vector2.LEFT)==left and skills.possession_candidate(Vector2.RIGHT)==right,"mira escolhe entre tropas visíveis")
	var nearer = w.spawn(w.Kind.ZOMBIE,1,0,Vector2(1580,696))
	right.position.y = blue.position.y
	nearer.position.y = blue.position.y
	check(skills.possession_candidate(Vector2.RIGHT)==nearer,"empate na direção favorece a tropa mais próxima")
	red.position.x = 1650
	check(Tactics.choose(w,blue,red,true)==1,"Phantom busca uma tropa enquanto Q recarrega")
	check(skills.cast(1,Vector2.LEFT) and left.team==0 and right.team==1 and hidden.team==1,"posse muda só a tropa escolhida")
	blue.get_node("Combat")._select(5)
	partner.hp = roundi(partner.maximum*0.4)
	skills.shield = 120
	skills.shield_time = 2
	check(Tactics.choose(w,blue,right,false)==1,"Ankh protege aliado ferido contra tropas")
	check(skills.cast(1,Vector2.RIGHT) and partner.shield==skills.hero.skill_b.damage,"bênção protege o aliado")
	check(skills.shield==120 and skills.shield_time==2,"bênção preserva proteção superior sem estendê-la")
	skills.cooldowns.clear()
	check(Tactics.choose(w,blue,right,false)==-1,"Ankh economiza a bênção se o aliado já tem escudo")
	partner.shield_time = 7
	partner._apply_blessing(skills.hero.skill_b)
	check(partner.shield==skills.hero.skill_b.damage and partner.shield_time==7,"bênçãos iguais não somam nem encurtam a proteção")
	partner.shield = 1
	partner._apply_blessing(skills.hero.skill_b)
	check(partner.shield==skills.hero.skill_b.damage and partner.shield_time==skills.hero.skill_b.duration,"escudo menor é substituído sem transferir duração")
