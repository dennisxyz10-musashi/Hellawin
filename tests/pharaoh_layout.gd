extends SceneTree

const PharaohLayout = preload("res://scripts/systems/pharaoh_layout.gd")
var failed := false

func _initialize() -> void:
	run.call_deferred()

func check(ok: bool, label: String) -> void:
	print("OK " if ok else "FALHA ", label)
	failed = failed or not ok

func run() -> void:
	check(ResourceLoader.exists(PharaohLayout.ART_PATH), "arte pharaoh_exe.png existe")
	var towers := PharaohLayout.tower_positions()
	check(towers.size() == 8, "exatamente 8 torres (2 por lane em cada lado)")
	var blue_outer := 0
	var red_outer := 0
	for t in towers:
		if t.outer and t.team == 0:
			blue_outer += 1
		elif t.outer and t.team == 1:
			red_outer += 1
	check(blue_outer == 2 and red_outer == 2, "2 torres externas azuis e 2 vermelhas")
	check(PharaohLayout.CORES.size() == 2 and PharaohLayout.JUNGLE_SPHINX.size() == 3, "2 Faraos Living Core e 3 neutros da Esfinge")
	quit(1 if failed else 0)
