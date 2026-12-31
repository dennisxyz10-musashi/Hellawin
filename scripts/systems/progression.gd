extends Node2D

signal changed
const MILESTONES := [3, 6, 9, 15]
const TALENTS := ["Vampirismo", "Proteção", "Recarga rápida"]
@export var rules: ProgressionRules
var xp := [0, 0]
var teams := {}
var wallets := {}
var talents := {}
var inventories := {}
var drops := []
var clock := 0.0
var contributions := {}

func register(player: Node2D, team: int) -> void:
	teams[player] = team
	wallets.get_or_add(player, 0)
	if player.has_node("Combat/Skills"):
		inventories[player] = player.get_node("Combat/Skills").inventory

var local_team := 0
var owner_hero: Node2D

func level(team := -1) -> int:
	if team < 0:
		team = local_team
	return mini(15, 1 + floori(float(xp[team]) / rules.xp_step))

func multiplier(team: int) -> float:
	return 1.0 + rules.comeback if level(1-team) - level(team) >= rules.comeback_gap else 1.0

func record(victim: Node2D, player: Node2D, amount: int) -> void:
	if amount <= 0 or not teams.has(player):
		return
	var ledger: Array = contributions.get_or_add(victim, [])
	ledger.append([player, amount, clock])

func _present(player: Node2D, point: Vector2, radius: float) -> bool:
	return is_instance_valid(player) and (player.active if player.is_in_group("map_fighters") else player.is_visible_in_tree()) and player.global_position.distance_to(point) <= radius

func _pay(player: Node2D, base: int, finisher: Node2D = null) -> void:
	var team: int = teams[player]
	var value := roundi(base * multiplier(team))
	for ally in teams:
		if teams[ally] != team:
			continue
		wallets[ally] += value if ally == player else roundi(value * 0.30)
		if ally == finisher:
			wallets[ally] += roundi(value * 0.05)

func resolve(victim: Node2D, victim_team: int, neutral: bool, finisher: Node2D) -> void:
	var point := victim.global_position
	var amount := rules.neutral_gold if neutral else rules.creep_gold
	var present := {}
	var scores := {}
	for player in teams:
		if teams[player] != victim_team and _present(player, point, rules.radius):
			present[teams[player]] = true
			scores[player] = 0
	var best: Node2D
	var high := 0
	for entry in contributions.get(victim, []):
		var player = entry[0]
		if scores.has(player) and clock - entry[2] <= rules.credit_window:
			scores[player] += entry[1]
			if scores[player] > high:
				high = scores[player]
				best = player
	contributions.erase(victim)
	if best:
		_pay(best, amount, finisher if scores.has(finisher) else null)
	else:
		drops.append({"point": point, "value": roundi(amount * 0.4), "expires": clock + rules.lifetime})
		queue_redraw()
	var gain := rules.neutral_xp if neutral else rules.creep_xp
	var rates := [multiplier(0), multiplier(1)]
	for team in present:
		xp[team] = mini(14 * rules.xp_step, xp[team] + roundi(gain * rates[team]))
	changed.emit()

func _physics_process(delta: float) -> void:
	clock += delta
	for i in range(drops.size() - 1, -1, -1):
		var drop: Dictionary = drops[i]
		if clock >= drop.expires:
			drops.remove_at(i)
			queue_redraw()
			continue
		for player in teams:
			if _present(player, drop.point, rules.pickup_radius):
				drops.remove_at(i)
				_pay(player, drop.value)
				changed.emit()
				queue_redraw()
				break

func _draw() -> void:
	for drop in drops:
		draw_circle(to_local(drop.point), 10, Color("f8ac24"))
		draw_circle(to_local(drop.point), 6, Color("ffe488"), false, 2)

func next_choice() -> int:
	for milestone in MILESTONES:
		if level() >= milestone and not talents.has(milestone):
			return milestone
	return 0

func choose(milestone: int, choice: int) -> bool:
	if milestone == 0 or milestone != next_choice() or choice < 0 or choice >= TALENTS.size():
		return false
	talents[milestone] = choice
	changed.emit()
	return true

func buy(player: Node2D, index: int) -> bool:
	if not can_trade(player):
		return false
	var bag = inventories[player]
	if index < 0 or index >= bag.CATALOG.size():
		return false
	var item = bag.CATALOG[index]
	if wallets[player] < item.price or not bag.equip(item, player.get_node("Combat").definition.hero_name):
		return false
	wallets[player] -= item.price
	changed.emit()
	return true

func can_trade(player: Node2D) -> bool:
	return inventories.has(player) and player == (owner_hero if owner_hero else get_parent().hero) and get_parent().at_base(player)

func sell(player: Node2D, item: HellItem) -> bool:
	if not can_trade(player) or not inventories[player].slots.has(item):
		return false
	wallets[player] += inventories[player].sell(item)
	changed.emit()
	return true

func talent(index: int) -> float:
	var total := 0.0
	for milestone in talents:
		if talents[milestone] == index:
			total += rules.ascension_bonus if milestone == 15 else rules.talent_bonus
	return minf(total, 0.75)

func growth() -> float:
	return 1.0 + (level()-1) * rules.growth
