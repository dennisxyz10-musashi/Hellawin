extends SceneTree

const NetReconnect = preload("res://scripts/systems/net_reconnect.gd")
var failed := false

func _initialize() -> void:
	run.call_deferred()

func check(ok: bool, label: String) -> void:
	print("OK " if ok else "FALHA ", label)
	failed = failed or not ok

func run() -> void:
	var world = load("res://scenes/maps/neon_graveyard.tscn").instantiate()
	root.add_child(world)
	current_scene = world
	await physics_frame

	var hero = world.hero
	var combat = hero.get_node("Combat")
	var skills = combat.get_node("Skills")
	combat._select(1) # Vesper
	hero.position = Vector2(920, 700)
	skills.hp = 140
	world.progress.wallets[hero] = 650
	world.progress.talents[3] = 1
	skills.inventory.equip(skills.inventory.CATALOG[0], combat.definition.hero_name)

	var recon := NetReconnect.new()
	var saved := recon.save_player("tok_p1", hero, world.progress)
	check(recon.has_state("tok_p1") and saved.hero_index == 1 and saved.hp == 140, "salva estado de combate ao desconectar")

	# Simular reset/perda antes da reconexao
	combat._select(0)
	hero.position = Vector2.ZERO
	skills.hp = 1
	world.progress.wallets[hero] = 0
	world.progress.talents.clear()
	skills.inventory.slots.clear()
	skills.inventory.paid.clear()

	check(recon.restore_player("tok_p1", hero, world.progress), "restaura jogador ao reconectar")
	check(combat.index == 1 and hero.position == Vector2(920, 700), "restaura heroi e posicao")
	check(skills.hp == 140 and world.progress.wallets[hero] == 650, "restaura vida e Gold")
	check(skills.inventory.slots.size() == 1 and world.progress.talents.get(3, -1) == 1, "restaura inventario e talentos")
	check(not recon.has_state("tok_p1"), "limpa estado temporario apos restauracao")

	quit(1 if failed else 0)
