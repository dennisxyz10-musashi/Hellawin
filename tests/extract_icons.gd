extends SceneTree

# Extração da prancha original nas coordenadas das ilustrações, sem os rótulos.
func _initialize() -> void:
	var source := Image.load_from_file("res://assets/art/items.jpg")
	var ids := ["hellclaw", "bloodfang", "overdrive", "bonebreaker", "hexcore", "time_rift", "soulpiercer", "soul_eater", "ironhide", "spellguard", "titan_heart", "unbound", "ghoststep", "reanimator", "last_stand", "bounty_hunter", "voodoo_circuit", "warbeat", "soulkeeper", "hellbanner"]
	var columns := [243,678,1114,1549]
	var rows := [57,513,985,1460,1937]
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://assets/art/items"))
	for i in ids.size():
		var icon := source.get_region(Rect2i(columns[i%4]-167,rows[i/4],334,334))
		if icon.save_png("res://assets/art/items/" + ids[i] + ".png") != OK:
			quit(1)
			return
	quit()
