extends "res://scripts/systems/network_world.gd"

const Brain = preload("res://scripts/input/lane_bot.gd")
@export_range(0.05,0.45,0.01) var retreat_ratio := 0.22
@export_range(0.25,0.75,0.05) var tower_retreat_ratio := 0.50
@export_range(0.3,0.9,0.01) var ranged_spacing := 0.76
@export_range(0.2,0.7,0.01) var melee_spacing := 0.40
@export_range(0,1,0.05) var aim_prediction := 0.75
@export_range(0,0.5,0.01) var danger_reaction := 0.16
@export_range(0.2,1,0.05) var skill_interval := 0.55
@export_range(0,1500,15,"suffix:s") var siege_start := 780.0
@export_range(0,1500,15,"suffix:s") var siege_commit := 1020.0
@export_range(500,1500,25,"suffix:px") var defense_radius := 1080.0
@export_range(0,80,1,"suffix:px") var focus_margin := 24.0
@export_range(0,6,0.25,"suffix:s") var route_commitment := 2.5
@export_range(0,90,1,"suffix:px") var slam_buffer := 36.0
@export_range(0.2,0.95,0.05) var ally_shield_threshold := 0.65
@export_range(0,100,5,"suffix:px") var ally_focus_bonus := 35.0
@export_range(0,150,5,"suffix:px") var protect_bonus := 80.0
@export_range(0.1,0.75,0.05) var protect_health := 0.40
var brains := {}

# A ameaça já passou pela visibilidade e pelo alcance de reação de quem ajuda.
func threatens_ally(actor, enemy) -> bool:
	var combat = enemy.get_node("Combat")
	var reach := preload("res://scripts/systems/strike.gd").basic_reach(enemy,combat.definition)
	for ally in fighters:
		if ally==actor or progress.teams[ally]!=progress.teams[actor] or not living(ally) or at_base(ally):
			continue
		if ally.hp>ally.max_hp*protect_health or actor.position.distance_to(ally.position)>320:
			continue
		var delta_pos: Vector2 = ally.position-enemy.position
		if delta_pos.length()>reach+18 or combat.aim.dot(delta_pos.normalized())<0.55:
			continue
		if clear_path(enemy.position,ally.position):
			return true
	return false

func ally_pressuring(actor, enemy) -> bool:
	for id in brains:
		var ally = fighters[id]
		if ally==actor or progress.teams[ally]!=progress.teams[actor] or not living(ally):
			continue
		var brain = brains[id]
		if brain.fallback or brain.recalling or not is_instance_valid(brain.target) or brain.target!=enemy:
			continue
		if ally.position.distance_to(enemy.position)<=ally.get_node("Combat").definition.reach+24:
			return true
	return false

# A cobertura passa ao aliado disponível mais próximo quando o apoio morre.
func guard_slot(team: int) -> int:
	var support := team if brains.has(team) else 2
	if living(fighters[support]):
		return support
	var pick := -1
	var nearest := INF
	for slot in brains:
		var ally = fighters[slot]
		if slot%2!=team or not living(ally):
			continue
		var distance: float = _mirror(team,ally.position.x)
		if distance<nearest:
			nearest = distance
			pick = slot
	return pick

func covered_routes(team: int, except: int) -> Array:
	var count := [0,0]
	for slot in fighters.size():
		var ally = fighters[slot]
		if slot==except or slot%2!=team or not living(ally):
			continue
		if _mirror(team,ally.position.x)>defense_radius or absf(ally.position.y-MIDDLE)<160:
			continue
		count[int(ally.position.y>MIDDLE)] += 1
	return count

func ally_order(slot: int) -> String:
	if not brains.has(slot) or slot%2!=progress.local_team:
		return ""
	var bot = brains[slot]
	if not living(fighters[slot]):
		return "Revivendo"
	if bot.recalling:
		return "Retornando"
	if bot.fallback:
		return "Em cura" if at_base(fighters[slot]) else "Recuando"
	if bot.defending:
		return "Defesa da base"
	if bot.protecting and is_instance_valid(bot.target) and living(bot.target) and team_sees(bot.team,bot.target.position):
		return "Protegendo aliado"
	var route := "Topo" if bot.lane==0 else "Inferior"
	return "Cerco · "+route if bot.pushing else "Rota · "+route

func siege_route(team: int) -> int:
	for slot in brains:
		var bot = brains[slot]
		if bot.team==team and bot.pushing and not bot.fallback and living(fighters[slot]) and towers(1-team,bot.lane)==0:
			return bot.lane
	return -1

func _enter_tree() -> void:
	var picks: Array = get_node("/root/Music").get_meta("bot_picks",[0,1,2,3,4,5])
	prepare(picks,0,true)

func _ready() -> void:
	var actions: String = $Display/Summary/Actions.text
	super._ready()
	online_match = false
	link = null
	$Display/Summary/Actions.text = actions
	for i in range(1,fighters.size()):
		var p = fighters[i]
		p.get_node("Nameplate").tag = "BOT "
		brains[i] = Brain.new(i)

func _physics_process(delta: float) -> void:
	if finished:
		return
	for i in fighters.size():
		var p = fighters[i]
		var frame := InputFrame.new()
		if living(p):
			if not brains.has(i):
				frame = p.get_node("LocalInput").capture()
				var fire: InputFrame = p.get_node("Combat/Input").capture(p.get_node("Combat"))
				frame.aim = fire.aim
				frame.attack = fire.attack
				frame.skills = fire.skills
			else:
				frame = brains[i].think(self,p,delta)
		elif brains.has(i):
			brains[i].reset()
		var held: bool = brains[i].recalling if brains.has(i) else Input.is_action_pressed("build_menu")
		step_player(i,frame,held,delta)
		if finished:
			return
	super._physics_process(delta)

func remove_unit(unit) -> void:
	super.remove_unit(unit)
	if finished:
		for p in fighters:
			p.process_mode = Node.PROCESS_MODE_DISABLED
