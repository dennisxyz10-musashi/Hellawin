extends SceneTree

const HellawinTheme = preload("res://scripts/systems/hellawin_theme.gd")
var failed := false

func _initialize() -> void:
	run.call_deferred()

func check(ok: bool, label: String) -> void:
	print("OK " if ok else "FALHA ", label)
	failed = failed or not ok

func run() -> void:
	var theme := HellawinTheme.build()
	check(theme is Theme, "Theme HELLAWIN construido")
	check(theme.default_font != null, "fonte OFL Exo2 carregada")
	check(theme.get_font("font", "HeaderLarge") != null, "fonte OFL Oxanium carregada")
	check(theme.get_stylebox("normal", "Button") is StyleBoxFlat, "estilo de botao configurado")
	check(theme.get_stylebox("focus", "Button") is StyleBoxFlat, "foco de controle configurado")
	check(theme.get_stylebox("panel", "Panel") is StyleBoxFlat, "painel HELLAWIN configurado")
	quit(1 if failed else 0)
