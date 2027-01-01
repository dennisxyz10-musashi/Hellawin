extends "res://tests/world.gd"

func run() -> void:
	set_meta("playtest",true)
	var menu = load("res://scenes/ui/home.tscn").instantiate()
	root.add_child(menu)
	current_scene = menu
	menu.expedition.pressed.emit()
	await frames(16)
	world = current_scene
	if not world or world.name!="PharaohSolo":
		push_error("Entrada pelo menu")
		quit(1)
		return
	check(world.egyptian and not world.online_match,"Egito solo isolado")
	check(not world.get_node("Backdrop").visible and world.has_node("Temple"),"templo ativo")
	check(world.towers(1)==4 and world.towers(0)==4 and world.units.size()==25,"defesas e tropas")
	check(world.at_base() and world.hero.is_on_floor(),"base acessível")
	check(world.rules.resource_path.ends_with("pharaoh_exe.tres"),"regras do Egito")
	var core = find_unit(Kind.CORE,1,-1)
	var mini = world.get_node("Display/Minimap")
	check(mini.visible_markers().all(func(m): return not m.get("exposed",false)),"minimapa começa com as bases seladas")
	check(core.take_damage(99999)==0,"esfinge protegida")
	world.blood_moon_timer = 0.1
	world.step_waves(0.05)
	check(world.blood_moon_warning,"aviso da tempestade")
	world.step_waves(0.1)
	check(world.blood_moon_active and world.magic_bonus()>0,"ritual ativo")
	world.step_waves(world.rules.blood_moon_duration)
	check(not world.blood_moon_active and world.magic_bonus()==0,"fim do ritual")
	find_unit(Kind.TOWER,1,0,true).take_damage(99999)
	find_unit(Kind.TOWER,1,0).take_damage(99999)
	await frames(4)
	check(world.open_core(1) and world.clear_path(Vector2(2780,1156),Vector2(2900,1156)),"acesso à esfinge")
	check(mini.visible_markers().any(func(m): return m.team==1 and m.get("exposed",false)),"minimapa sinaliza abertura da base rival")
	core.take_damage(99999)
	await frames(5)
	check(world.finished and world.winner==0,"vitória")
	check(world.get_node("Display/Summary/MatchSummary").egyptian,"resultado identifica o Egito")
	check(MatchTelemetry.capture(world).mode=="Solo • Egito","histórico separado")
	root.get_node("SessionMenu")._select("Menu inicial")
	await frames(10)
	check(current_scene.name=="Home","retorno ao menu")
	quit(int(failed))
