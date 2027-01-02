extends SceneTree

const VfxStyle = preload("res://scripts/systems/vfx_style.gd")
const VfxSpawner = preload("res://scripts/systems/vfx_spawner.gd")
var failed := false

func _initialize() -> void:
	run.call_deferred()

func check(ok: bool, label: String) -> void:
	print("OK " if ok else "FALHA ", label)
	failed = failed or not ok

func run() -> void:
	check(VfxStyle.FAMILIES.size() == 20, "todas as 20 familias modulares cadastradas")
	var all_tex := true
	for fam in VfxStyle.FAMILIES:
		if VfxSpawner.texture_for(fam) == null:
			all_tex = false
			print("FALHA textura ausente para ", fam)
	check(all_tex, "todas as 20 familias possuem textura CC0 valida")

	var host := Node2D.new()
	root.add_child(host)
	var st := VfxStyle.new()
	st.family = &"Fire"
	st.particle_amount = 20
	st.primary_color = Color("ff853e")
	var fx := VfxSpawner.spawn(host, Vector2(120, 80), st, false)
	check(fx != null and fx.get_child_count() == 1, "spawn cria no VFX modular")

	VfxSpawner.quality_scale = 0.65
	check(VfxSpawner.effective_particles(20, false) == 13, "perfil medio (Steam Deck) reduz particulas para 65%")
	check(VfxSpawner.effective_particles(20, true) == 6, "reduced_motion reduz particulas para 30%")
	VfxSpawner.quality_scale = 1.0

	var aura_st := VfxStyle.new()
	aura_st.family = &"Aura"
	var aura_fx := VfxSpawner.spawn(host, Vector2.ZERO, aura_st)
	check(aura_fx != null and aura_fx.z_index == -1, "auras renderizam atras do personagem (z_index -1)")

	quit(1 if failed else 0)
