extends "res://scripts/systems/world.gd"

# Um único mundo simula todas as equipes. Réplicas não executam física de combate.
const Fighter = preload("res://scripts/systems/duelist.gd")
const Economy = preload("res://scripts/systems/progression.gd")
const Effects = preload("res://scripts/systems/duel_effects.gd")
const Snapshot = preload("res://scripts/systems/fighter_snapshot.gd")
var effects := Effects.new()
var public_builds: Array = []
var fighters := []
var seats := []
var local_slot := 0
var authority := false
var sequence := 0
var platforms := []
var replicas := {}
var opened := [-1.0,-1.0]
var paused_for_peer := false
var link

func prepare(heroes: Array, slot: int, server: bool) -> void:
	if heroes.size()==6:
		# A cena compartilha o recurso com os modos menores. Nunca acumular bônus.
		rules = rules.duplicate()
		rules.tower_hp = roundi(rules.tower_hp*rules.tower_hp_3v3)
		rules.core_hp = roundi(rules.core_hp*rules.core_hp_3v3)
	local_slot = slot
	authority = server
	for i in heroes.size():
		var body = $Hero
		if i!=slot:
			body = preload("res://scenes/heroes/test_hero.tscn").instantiate()
			body.name = "Player%d" % i
			body.add_child($Hero/Combat.duplicate(6))
			add_child(body)
		body.set_script(Fighter)
		body.z_index = 5
		var team := i%2
		body.position = Vector2(_mirror(team,180-42*floori(i/2.0)),SPAWN.y)
		body.collision_layer = (4 if team==0 else 64) if server else 0
		body.collision_mask = (9 if team==0 else 33) if server else 0
		body.add_to_group("map_fighters")
		if server:
			body.add_to_group("duelists")
			body.add_to_group("training_targets")
		fighters.append(body)
		seats.append({"pick":heroes[i],"home":body.position,"dead":0.0,"heal":0.0,
			"returning":0.0,"interrupted":false,"kills":0,"jungle":0,"deaths":0})

func _ready() -> void:
	link = get_parent()
	online_match = true
	blood_moon_timer = rules.blood_moon_interval
	progress.local_team = local_slot%2
	progress.owner_hero = hero
	progress.set_physics_process(authority)
	effects.setup(hero.get_node("Combat").roster)
	if fighters.size()>=4:
		$Display.add_child(preload("res://scripts/squad_strip.gd").new())
	$Display/Summary/Actions.text = "Voltando à sala em instantes    •    Esc para voltar agora"
	for i in fighters.size():
		var p = fighters[i]
		var combat = p.get_node("Combat")
		var s = combat.get_node("Skills")
		var team := i%2
		progress.register(p,team)
		var account = progress
		if p!=hero:
			p.add_to_group("no_reticle")
			account = Economy.new()
			account.rules = progress.rules
			account.local_team = team
			account.owner_hero = p
			account.xp = progress.xp
			account.teams = progress.teams
			account.inventories = progress.inventories
			account.wallets = progress.wallets
			add_child(account)
			account.set_physics_process(false)
			account.changed.connect(s.update_stats)
		s.progress = account
		progress.changed.connect(s.update_stats)
		combat._select(seats[i].pick)
		s.damaged.connect(_hurt.bind(i))
		p.active = authority
		p.get_node("LocalInput").set_physics_process(false)
		combat.get_node("Input").set_physics_process(false)
		combat.get_node("Input").set_process_input(p==hero)
		combat.set_physics_process(authority)
		s.set_physics_process(authority)
		if not authority:
			s.remove_from_group("hero_skills")
			p.visible = p==hero
		var plate = p.get_node("Nameplate")
		plate.tag = "J%d " % (i+1)
		plate.team_color = Color("63e4ff") if team==0 else Color("ff667a")
	_setup_map(authority)
	for child in get_children():
		if child is AnimatableBody2D:
			platforms.append(child)
			if not authority:
				child.set_physics_process(false)
	if authority:
		send_wave()

func players_in_world() -> Array:
	return fighters

func is_fighter(body) -> bool:
	return progress.teams.has(body)

func living(body) -> bool:
	return body.active and body.hp>0

func at_base(player = null) -> bool:
	var p = hero if player==null else player
	return not finished and p.hp>0 and _mirror(progress.teams[p],p.position.x)<SAFE_GATE

func spawn(kind: int, team: int, lane: int, point: Vector2):
	var unit = super.spawn(kind,team,lane,point)
	sequence += 1
	unit.network_id = sequence
	return unit

func remove_unit(unit) -> void:
	if unit.finisher and unit.kind<=Kind.NEUTRAL:
		var slot := fighters.find(unit.finisher)
		if slot>=0:
			seats[slot]["jungle" if unit.kind==Kind.NEUTRAL else "kills"] += 1
	super.remove_unit(unit)
	if unit.kind==Kind.TOWER and open_core(unit.team) and opened[1-unit.team]<0:
		opened[1-unit.team] = elapsed

func valid_hit(source,target) -> bool:
	if finished or not living(source) or target.get_parent()!=self or target.hp<=0:
		return false
	if source.collision_layer==target.collision_layer:
		return false
	if is_fighter(target) and (not living(target) or protected(target.position)):
		return false
	return true

func _hit_player(player,amount: int) -> void:
	if living(player) and not protected(player.position):
		player.take_damage(amount)

func _hurt(i: int) -> void:
	var p = fighters[i]
	var seat: Dictionary = seats[i]
	if seat.returning>0 and p==hero:
		skills.feedback.emit("Retorno interrompido por dano")
	seat.returning = 0.0
	seat.interrupted = true
	if p.hp>0 or not p.active:
		return
	seat.deaths += 1
	seat.dead = minf(progress.rules.return_cap,rules.respawn_delay+(progress.level(i%2)-1)*progress.rules.return_per_level)
	p.active = false
	p.hide()
	p.get_node("CollisionShape2D").set_deferred("disabled",true)
	var kit = p.get_node("Combat/Skills")
	kit.grab_target = null
	kit.grab_time = 0.0
	kit._end_rush()
	p.process_mode = Node.PROCESS_MODE_DISABLED

func _home(i: int) -> void:
	var p = fighters[i]
	var s = p.get_node("Combat/Skills")
	p.position = seats[i].home
	p.velocity = Vector2.ZERO
	p.rooted = 0
	p.pull_time = 0
	p.snare = 0
	s._end_rush()
	s.previous = p.position
	p.reset_passage()
	seats[i].returning = 0.0

func step_player(i: int, frame: InputFrame, held: bool, delta: float) -> void:
	var p = fighters[i]
	var seat: Dictionary = seats[i]
	var combat = p.get_node("Combat")
	var s = combat.get_node("Skills")
	if not p.active:
		seat.dead = maxf(0,seat.dead-delta)
		if seat.dead<=0:
			_home(i)
			s.equip(s.hero)
			s.hp = s.maximum
			p.ticks = 0
			p.stun = 0
			p.weakened = 0
			p.get_node("CollisionShape2D").set_deferred("disabled",false)
			p.active = true
			p.process_mode = Node.PROCESS_MODE_INHERIT
			p.show()
		return
	frame.apply_movement(p,delta)
	if not living(p):
		return
	if p.can_act():
		frame.apply_combat(combat)
	if at_base(p):
		seat.returning = 0.0
		if s.hp<s.maximum:
			seat.heal += delta*rules.base_heal_per_second*s.maximum
			s._heal(int(seat.heal))
			seat.heal -= int(seat.heal)
	elif held and not seat.interrupted:
		seat.returning += delta
		if seat.returning+0.00001>=rules.recall_seconds:
			_home(i)
	else:
		seat.returning = 0.0
	seat.interrupted = false

func trade(i: int, action: int, index: int, tier: int) -> bool:
	if not authority or finished or paused_for_peer or i<0 or i>=fighters.size():
		return false
	var p = fighters[i]
	if not at_base(p):
		return false
	var account = p.get_node("Combat/Skills").progress
	var bag = account.inventories[p]
	match action:
		0: return account.buy(p,index)
		1: return index>=0 and index<bag.CATALOG.size() and account.sell(p,bag.CATALOG[index])
		2: return account.choose(tier,index)
	return false

func team_sees(team: int, point: Vector2) -> bool:
	var zone := zone_at(point)
	if zone<0:
		return true
	for i in range(team,fighters.size(),2):
		if living(fighters[i]) and zone_at(fighters[i].position)==zone:
			return true
	return false

func update_local() -> void:
	var seat: Dictionary = seats[local_slot]
	recall = seat.returning
	respawn = seat.dead
	last_hits = seat.kills
	deaths = seat.deaths
	jungle_kills = seat.jungle
	opened_at = opened[local_slot%2]

func _physics_process(delta: float) -> void:
	update_camera()
	if not authority or finished:
		return
	elapsed += delta
	step_waves(delta)
	update_local()
	var team := local_slot%2
	for p in fighters:
		p.visible = living(p) and (progress.teams[p]==team or team_sees(team,p.position))
	for unit in units:
		unit.visible = unit.team==team or team_sees(team,unit.position)
	for child in get_children():
		if child.get_script() in Effects.TYPES:
			child.visible = team_sees(team,child.position)

func pack_bag(p) -> Array:
	var bag = p.get_node("Combat/Skills").inventory
	var ids := PackedByteArray()
	for item in bag.slots:
		ids.append(bag.CATALOG.find(item))
	return [ids,bag.sales]

# Equipamentos são públicos mesmo na névoa. Não inclui coordenadas, vida ou ouro.
func build_for(i: int) -> Array:
	if not authority:
		return public_builds[i] if i<public_builds.size() else [PackedByteArray(),{}]
	var p = fighters[i]
	return [pack_bag(p)[0],p.get_node("Combat/Skills").progress.talents.duplicate()]

func snapshot(slot: int) -> Dictionary:
	var team := slot%2
	var actors := {}
	var builds := []
	for i in fighters.size():
		var p = fighters[i]
		builds.append(build_for(i))
		if i%2!=team and (not living(p) or not team_sees(team,p.position)):
			continue
		var state := Snapshot.capture(p)
		if i!=slot:
			state[-1] = 0.0 # A confirmação de dano pertence apenas ao autor.
		if not team_sees(team,state[7]):
			state[7] = Vector2.ZERO
		if not team_sees(team,state[17]):
			state[16] = 0.0
			state[17] = Vector2.ZERO
		actors[i] = [state,p.max_hp,pack_bag(p),p.active]
	var rows := PackedFloat32Array()
	for u in units:
		if u.team!=team and not team_sees(team,u.position):
			continue
		var beam: Vector2 = u.beam if u.flash>0 and team_sees(team,u.beam) else u.position
		# O mesmo campo transporta o aviso positivo ou a reverberação negativa.
		var phase: float = u.warning if u.warning>0 else -u.slam_left
		var mark: Vector2 = u.marked if phase!=0 and team_sees(team,u.marked) else Vector2.ZERO
		rows.append_array(PackedFloat32Array([u.network_id,u.kind,u.team,u.lane,u.position.x,u.position.y,
			u.velocity.x,u.hp,u.max_hp,int(u.outer),int(u.empowered),u.flash,beam.x,beam.y,
			phase if mark!=Vector2.ZERO else 0,mark.x,mark.y,u.stun,u.snare,JUNGLE.find(u.home)]))
	var coins := []
	for drop in progress.drops:
		if team_sees(team,drop.point):
			coins.append(drop.point)
	var fx := effects.capture(self,team)
	var seat: Dictionary = seats[slot]
	var player = fighters[slot]
	return {"builds":builds,"actors":actors,"units":rows,"fx":fx,"coins":coins,"xp":progress.xp.duplicate(),
		"gold":progress.wallets[player],"talents":player.get_node("Combat/Skills").progress.talents.duplicate(),
		"score":[seat.dead,seat.returning,seat.deaths,seat.kills,seat.jungle,opened[team]],
		"clock":[elapsed,wave,countdown,blood_moon_timer,blood_moon_active,blood_moon_warning,winner],
		"towers":tower_count.duplicate(true),"platforms":platforms.map(func(p): return p.position)}

func _sync_units(rows: PackedFloat32Array) -> void:
	var kept := {}
	for j in range(0,rows.size(),20):
		var id := int(rows[j])
		var u = replicas.get(id)
		var point := Vector2(rows[j+4],rows[j+5])
		var side := int(rows[j+2])
		if not u:
			u = Unit.new()
			var camp := int(rows[j+19])
			u.configure(self,int(rows[j+1]),side,int(rows[j+3]),JUNGLE[camp] if camp>=0 else point)
			u.network_id = id
			u.collision_layer = 0
			u.collision_mask = 0
			u.remove_from_group("training_targets")
			add_child(u)
			u.set_physics_process(false)
		kept[id] = u
		u.position = point
		u.team = side
		u.tint = [Color("52ddff"),Color("ff526b"),Color("c58bff")][side]
		u.lane = int(rows[j+3])
		u.velocity.x = rows[j+6]
		u.hp = int(rows[j+7])
		u.max_hp = int(rows[j+8])
		u.outer = rows[j+9]>0
		u.empowered = rows[j+10]>0
		u.flash = rows[j+11]
		u.beam = Vector2(rows[j+12],rows[j+13])
		u.warning = maxf(0,rows[j+14])
		u.slam_left = maxf(0,-rows[j+14])
		u.marked = Vector2(rows[j+15],rows[j+16])
		u.stun = rows[j+17]
		u.snare = rows[j+18]
		u.queue_redraw()
	for id in replicas:
		if not kept.has(id):
			replicas[id].queue_free()
	replicas = kept
	units = kept.values()

func apply_snapshot(packet: Dictionary) -> void:
	if authority or finished:
		return
	public_builds = packet.get("builds",[])
	var time: Array = packet.clock
	elapsed = time[0]
	wave = time[1]
	countdown = time[2]
	blood_moon_timer = time[3]
	blood_moon_active = time[4]
	blood_moon_warning = time[5]
	winner = time[6]
	finished = winner>=0
	tower_count = packet.towers
	for key in gates.keys():
		if (key.y==2 and open_core(key.x)) or (key.y in [0,1] and towers(key.x,key.y)==0):
			gates[key].queue_free()
			gates.erase(key)
	for i in platforms.size():
		platforms[i].position = packet.platforms[i]
	_sync_units(packet.units)
	effects.sync(self,packet.fx)
	progress.xp = packet.xp
	progress.wallets[hero] = packet.gold
	progress.talents = packet.talents
	progress.clock = elapsed
	progress.drops.clear()
	for point in packet.coins:
		progress.drops.append({"point":point})
	progress.queue_redraw()
	for i in fighters.size():
		var p = fighters[i]
		if not packet.actors.has(i):
			p.hide()
			continue
		var row: Array = packet.actors[i]
		p.visible = row[3]
		var stats = p.get_node("Combat/Skills")
		stats.maximum = row[1]
		var bag = stats.inventory
		bag.slots.clear()
		bag.paid.clear()
		for id in row[2][0]:
			var item = bag.CATALOG[id]
			bag.slots.append(item)
			bag.paid[item.id] = item.price
		bag.sales = row[2][1]
		Snapshot.apply(p,row[0])
	var score: Array = packet.score
	respawn = score[0]
	recall = score[1]
	deaths = score[2]
	last_hits = score[3]
	jungle_kills = score[4]
	opened_at = score[5]
	if $Display/BuildMenu.visible:
		$Display/BuildMenu._refresh()
