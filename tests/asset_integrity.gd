extends SceneTree

# Validate the originals, the runtime copies and the bundled license notices.
func _initialize() -> void:
	var failed := false
	var notices := FileAccess.get_file_as_string("res://assets/shared/CREDITS.txt")
	for legal in ["lucide/LICENSE","fonts/oxanium/OFL.txt","fonts/exo2/OFL.txt"]:
		var original := FileAccess.get_file_as_string("res://assets/third_party/"+legal).replace("\r","").strip_edges()
		if original.is_empty() or not notices.replace("\r","").contains(original):
			push_error("Aviso ausente "+legal)
			failed = true
		else:
			print("OK licença ",legal)
	for row in [["kenney_particles","vfx/textures","png",18],["lucide","icons","svg",12],["fonts/oxanium","ui/fonts","ttf",1],["fonts/exo2","ui/fonts","ttf",1]]:
		var folder: String = "res://assets/third_party/"+row[0]+"/"
		var count := 0
		for file in DirAccess.get_files_at(folder):
			if file.get_extension()!=row[2]:
				continue
			var target: String = "res://assets/shared/"+row[1]+"/"+file
			var matches := FileAccess.get_sha256(folder+file)==FileAccess.get_sha256(target)
			if row[2]=="svg":
				matches = FileAccess.get_file_as_string(folder+file).replace("currentColor","#ffffff").replace("\r","")==FileAccess.get_file_as_string(target).replace("\r","")
			if not matches or not ResourceLoader.exists(target) or load(target)==null:
				push_error("Revisar "+target)
				failed = true
			else:
				count += 1
		if count!=row[3]:
			failed = true
			push_error("Inventário divergente "+row[0])
		else:
			print("OK importação ",row[0]," ",count)
	quit(int(failed))
