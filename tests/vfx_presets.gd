extends SceneTree

const VfxStyle = preload("res://scripts/systems/vfx_style.gd")
const VfxSpawner = preload("res://scripts/systems/vfx_spawner.gd")
const PRESET_NAMES := [
	"lycan", "vesper", "frank", "ankh", "phantom", "jack", "banshee",
	"cerberus", "saci", "curupira", "taurus", "medusa", "yeti", "boitata",
	"blood_moon", "sandstorm", "tower_fall", "gold_pickup",
]

var failed := false

func _initialize() -> void:
	run.call_deferred()

func check(ok: bool, label: String) -> void:
	print("OK " if ok else "FALHA ", label)
	failed = failed or not ok

func run() -> void:
	var host := Node2D.new()
	root.add_child(host)
	var loaded := 0
	var spawned := 0
	for p_name in PRESET_NAMES:
		var path := "res://assets/shared/vfx/presets/%s.tres" % p_name
		var res := load(path) as VfxStyle
		if res and res.family in VfxStyle.FAMILIES:
			loaded += 1
			var fx := VfxSpawner.spawn(host, Vector2.ZERO, res, false)
			if fx != null:
				spawned += 1
		else:
			print("FALHA preset invalido: ", p_name)
	check(loaded == PRESET_NAMES.size(), "todos os 18 presets VfxStyle carregados")
	check(spawned == PRESET_NAMES.size(), "todos os 18 presets instanciados pelo VfxSpawner")
	quit(1 if failed else 0)
