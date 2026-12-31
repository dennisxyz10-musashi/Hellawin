extends SceneTree

const InputBindings = preload("res://scripts/systems/input_bindings.gd")
var failed := false

func _initialize() -> void:
	run.call_deferred()

func check(ok: bool, label: String) -> void:
	print("OK " if ok else "FALHA ", label)
	failed = failed or not ok

func run() -> void:
	var orig := InputBindings.get_primary_key("skill_a")
	check(orig == KEY_Q, "tecla padrao de skill_a e Q")
	check(InputBindings.rebind_key("skill_a", KEY_Z), "remapeia skill_a para Z")
	check(InputBindings.get_primary_key("skill_a") == KEY_Z, "leitura confirma Z")

	var tmp := "user://test_controls_tmp.cfg"
	check(InputBindings.save_bindings(tmp), "salva controles em user://")
	InputBindings.rebind_key("skill_a", KEY_Q)
	check(InputBindings.load_bindings(tmp), "recarrega controles salvos")
	check(InputBindings.get_primary_key("skill_a") == KEY_Z, "tecla Z restaurada do arquivo")

	InputBindings.rebind_key("skill_a", orig)
	DirAccess.remove_absolute(ProjectSettings.globalize_path(tmp))
	quit(1 if failed else 0)
