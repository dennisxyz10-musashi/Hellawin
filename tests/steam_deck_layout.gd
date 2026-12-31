extends SceneTree

var failed := false

func _initialize() -> void:
	run.call_deferred()

func check(ok: bool, label: String) -> void:
	print("OK " if ok else "FALHA ", label)
	failed = failed or not ok

func run() -> void:
	root.size = Vector2i(1280, 800)
	for path in [
		"res://scenes/ui/home.tscn",
		"res://scenes/ui/bots_select.tscn",
		"res://scenes/ui/private_lobby.tscn",
	]:
		var scene = load(path).instantiate()
		root.add_child(scene)
		current_scene = scene
		await physics_frame
		check(is_instance_valid(scene), "cena carrega em 1280x800: " + path.get_file())
		scene.queue_free()
		await physics_frame

	quit(1 if failed else 0)
