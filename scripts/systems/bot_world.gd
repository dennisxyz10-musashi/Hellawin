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
var brains := {}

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
