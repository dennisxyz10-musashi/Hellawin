extends RefCounted

# Só o anfitrião executa colisões. No convidado os mesmos desenhos recebem
# valores de apresentação, sem executar launch(), movimento ou dano.
const Strike = preload("res://scripts/systems/strike.gd")
const Pumpkin = preload("res://scripts/systems/pumpkin.gd")
const Wave = preload("res://scripts/systems/shockwave.gd")
const Flash = preload("res://scripts/q_effect.gd")
const Number = preload("res://scripts/systems/damage_number.gd")
const TYPES = [Strike, Pumpkin, Wave, Flash, Number]
const FIELDS = [
	["direction","speed","distance_left","end","pierces","tornado","effect_time","fade_left"],
	["mode","age","radius","burst","seconds","origin","travel","height"],
	["side","traveled","age","tail","stopped"],
	["direction","age","trail"],
	["text","tint","life","max_life"]
]

var copies := {}
var profiles := {}

func setup(roster: Array) -> void:
	profiles.clear()
	for hero in roster:
		profiles[hero.kit] = hero

func capture(arena,team := -1) -> Array:
	var effects := []
	for child in arena.get_children():
		var kind := TYPES.find(child.get_script())
		if kind < 0 or child.is_queued_for_deletion():
			continue
		if team>=0:
			if not arena.team_sees(team,child.position):
				continue
			if child.has_meta("caster") and not arena.team_sees(team,child.get_meta("caster")):
				continue
			if child.get_script()==Flash and not arena.team_sees(team,child.position+child.trail):
				continue
		var kit := -1
		match TYPES[kind]:
			Strike: kit = child.stats.kit
			Flash: kit = child.profile.kit
			Wave: kit = HeroDefinition.Kit.FRANK
		var row := [child.get_instance_id(),kind,child.position,child.z_index,kit]
		for field in FIELDS[kind]:
			row.append(child.get(field))
		effects.append(row)
	return effects

func sync(arena: Node, effects: Array) -> void:
	var live := {}
	for row in effects:
		var id: int = row[0]
		var kind: int = row[1]
		if kind < 0 or kind >= TYPES.size():
			continue
		var legacy_bomb: bool = TYPES[kind] == Pumpkin and row.size() == 9
		if not legacy_bomb and row.size()!=5+FIELDS[kind].size():
			continue
		var node = copies.get(id)
		if not node:
			node = TYPES[kind].new()
			node.process_mode = Node.PROCESS_MODE_DISABLED
			match TYPES[kind]:
				Strike: node.stats = profiles[row[4]]
				Flash: node.profile = profiles[row[4]]
				Wave: node.skill = profiles[row[4]].ultimate
			arena.add_child(node)
		live[id] = node
		node.position = row[2]
		node.z_index = row[3]
		for i in range(row.size()-5):
			node.set(FIELDS[kind][i],row[5+i])
		node.queue_redraw()
	for id in copies:
		if not live.has(id):
			copies[id].queue_free()
	copies = live
