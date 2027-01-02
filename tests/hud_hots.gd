extends SceneTree

var failed := false

func _initialize() -> void:
	run.call_deferred()

func check(ok: bool, label: String) -> void:
	print("OK " if ok else "FALHA ", label)
	failed = failed or not ok

class MockCombat extends Node2D:
	var remaining := 0.25
	var aim := Vector2.RIGHT

class MockSkills extends Node2D:
	var hero: HeroDefinition
	var slots := []
	var cooldowns := {}
	var hp := 260
	var maximum := 320
	var inventory
	var pending_slot := -1
	var input_grace := 0.15
	var silence := 0.0
	var ultimate := 0.0
	var buff := 0.0
	var charge := 0.65
	var shield := 45
	var shield_time := 2.0
	var slow_time := 0.0
	var grab_time := 0.0
	func grip_candidate():
		return null
	func possession_candidate(_aim: Vector2):
		return null
	var extra := {"myths": {"zone_left": 0.0}, "head": 1, "resonance": 2, "ELEMENTS": ["Fogo", "Gelo", "Raio"]}
	func equip(def: HeroDefinition) -> void:
		hero = def
		slots = [def.skill_a, def.skill_b, def.ultimate]
	func health_cost(spell) -> int:
		return spell.health_cost if spell and spell.get("health_cost") != null else 0

class MockHero extends Node2D:
	var stun := 0.0
	var rooted := 0.0
	var snare := 0.0
	func is_on_floor() -> bool:
		return true

class MockWorld extends Node2D:
	enum Kind { CORE, TOWER, CREEP, NEUTRAL }
	const SLAM_RADIUS := 140.0
	var hero: MockHero
	var units := []
	var wave := 3
	var countdown := 14.0
	var elapsed := 195.0
	var recall := 0.0
	var egyptian := false
	var blood_moon_active := false
	var blood_moon_warning := false
	var blood_moon_timer := 0.0
	var online_match := false
	var finished := false
	var overview := false
	var respawn := 0.0
	var rules := {"recall_seconds": 3.5, "blood_moon_bonus": 0.25, "warning_time": 1.2}
	var _in_base := false
	func towers(_team: int, _lane := -1) -> int:
		return 2 if _lane >= 0 else 4
	func at_base(_p = null) -> bool:
		return _in_base

class MockDisplay extends CanvasLayer:
	func _clock(seconds: float) -> String:
		return "%02d:%02d" % [int(seconds / 60), int(seconds) % 60]

func run() -> void:
	var Icons = preload("res://scripts/ability_icons.gd")
	var HudScript = preload("res://scripts/match_hud.gd")
	var ProgScript = preload("res://scripts/systems/progression.gd")
	var InvScript = preload("res://scripts/systems/inventory.gd")

	var world := MockWorld.new()
	var hero := MockHero.new()
	hero.name = "Hero"
	var combat := MockCombat.new()
	combat.name = "Combat"
	var skills := MockSkills.new()
	skills.name = "Skills"
	skills.inventory = InvScript.new()
	combat.add_child(skills)
	hero.add_child(combat)
	world.hero = hero
	world.add_child(hero)

	var progress = ProgScript.new()
	progress.name = "Progression"
	progress.rules = preload("res://data/rules/progression.tres")
	world.add_child(progress)
	progress.register(hero, 0)
	progress.wallets[hero] = 420

	var display := MockDisplay.new()
	display.name = "Display"
	var bottom := ColorRect.new()
	bottom.name = "Bottom"
	display.add_child(bottom)
	var build_menu := Control.new()
	build_menu.name = "BuildMenu"
	build_menu.visible = false
	display.add_child(build_menu)
	world.add_child(display)

	var roster := [
		preload("res://data/heroes/lycan.tres"),
		preload("res://data/heroes/vesper.tres"),
		preload("res://data/heroes/frank.tres"),
		preload("res://data/heroes/saci.tres"),
		preload("res://data/heroes/phantom.tres"),
		preload("res://data/heroes/ankh.tres"),
		preload("res://data/heroes/banshee.tres"),
		preload("res://data/heroes/cerberus.tres"),
		preload("res://data/heroes/jack.tres"),
		preload("res://data/heroes/taurus.tres"),
		preload("res://data/heroes/boitata.tres"),
		preload("res://data/heroes/medusa.tres"),
		preload("res://data/heroes/yeti.tres"),
	]
	skills.equip(roster[0])
	root.add_child(world)

	var hud = HudScript.new()
	hud.name = "CombatHUD"
	display.add_child(hud)
	for _i in 3:
		await process_frame

	check(not bottom.visible, "barra inferior antiga ocultada para layout flutuante HotS")
	check(hud.portrait_btn != null and hud.portrait_btn.visible, "botão do retrato inferior esquerdo visível")
	check(hud.talent_drawer != null and not hud.talent_drawer.visible, "menu suspenso de talentos começa fechado")

	# Nivel 3 -> clica no retrato -> abre menu suspenso -> escolhe talento -> fecha
	progress.xp[0] = progress.rules.xp_step * 2
	for _i in 2:
		await process_frame
	check(hud.level == 3 and progress.next_choice() == 3, "nível 3 com talento disponível")
	hud.portrait_btn.pressed.emit()
	await process_frame
	check(hud.talent_drawer.visible, "clique no retrato abre o menu suspenso de talentos")
	check(root.get_visible_rect().encloses(hud.talent_drawer.get_global_rect()), "menu suspenso totalmente dentro da tela")
	hud._pick_talent(3, 1)
	await process_frame
	check(progress.talents.get(3, -1) == 1, "talento escolhido pelo menu suspenso")
	check(not hud.talent_drawer.visible, "menu suspenso fecha automaticamente após escolha")

	# Testa os 13 heróis no HUD (Nv. 3 com Ult travada e Nv. 12 com Ult liberada + Teleporte F)
	for def in roster:
		skills.equip(def)
		progress.xp[0] = progress.rules.xp_step * 2
		world.recall = 0.0
		world._in_base = true
		hud.queue_redraw()
		await process_frame
		progress.xp[0] = progress.rules.xp_step * 11
		world.recall = 1.6
		world._in_base = false
		skills.cooldowns[def.skill_a] = 2.4
		hud.queue_redraw()
		await process_frame
		var p_q = Icons.palette(def.kit, Icons.SLOT_Q)
		var p_ult = Icons.palette(def.kit, Icons.SLOT_ULT)
		check(p_q.size() == 3 and p_ult.size() == 3, "ícones e desenho OK para " + def.hero_name)

	var p_recall = Icons.palette(0, Icons.SLOT_RECALL)
	check(p_recall.size() == 3, "ícone de teleporte à base [F] validado")
	world.queue_free()
	quit(1 if failed else 0)
