extends Control

const ART = preload("res://assets/art/pharaoh_exe.png")
const GOLD = Color("ffcc74")
const AZURE = Color("53eff0")
const ROSE = Color("ff7287")
const INK = Color("14132b")
const INFO = [
	"Topo   •   Atravesse as pontes e use S ou seta para baixo no piso turquesa para descer.",
	"Templo   •   Suba pela plataforma da Esfinge com W ou seta para cima. As laterais levam às pontes.",
	"Rota inferior   •   Duas torres de Anúbis sobre as catacumbas e barreiras holográficas.",
	"Bases   •   Destrua as duas torres da mesma rota para abrir o caminho até a Esfinge Eterna."
]
var area := 1
var clock := 0.0
var detail := Label.new()
var back := Button.new()
var opener: Button

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	for i in 4:
		var b := Button.new()
		b.text = ["Rota superior","Templo","Catacumbas","Bases"][i]
		b.position = Vector2(62+i*185,532)
		b.size = Vector2(174,40)
		b.focus_entered.connect(select.bind(i))
		b.pressed.connect(select.bind(i))
		add_child(b)
	detail.position = Vector2(62,588)
	detail.modulate = GOLD
	add_child(detail)
	back.text = "Voltar   ·   Esc"
	back.position = Vector2(909,532)
	back.size = Vector2(180,40)
	back.pressed.connect(close)
	add_child(back)
	hide()

func open(button: Button) -> void:
	opener = button
	get_parent().menu.hide()
	show()
	get_child(1).grab_focus()
	select(1)

func select(i: int) -> void:
	area = i
	detail.text = INFO[i]
	queue_redraw()

func close() -> void:
	hide()
	get_parent().menu.show()
	opener.grab_focus()

func _input(event: InputEvent) -> void:
	if visible and event.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		close()

func _process(delta: float) -> void:
	if visible and not get_node("/root/Music").reduced_motion:
		clock += delta
		queue_redraw()

func poly(points: Array,c: Color) -> void:
	draw_colored_polygon(PackedVector2Array(points),c)

func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO,size),INK)
	var font := ThemeDB.fallback_font
	draw_string(font,Vector2(60,54),"PHARAOH.EXE",0,-1,36,GOLD)
	draw_string(font,Vector2(390,49),"EGITO     /     SOLO EXPERIMENTAL     •     FORA DA ROTAÇÃO",0,-1,15,Color("c1bada"))
	var frame := Rect2(44, 72, size.x - 88, 444)
	draw_texture_rect(ART, frame, false)
	draw_rect(frame, GOLD, false, 2.0)
	var highlights := [
		Rect2(frame.position.x + frame.size.x * 0.17, frame.position.y + frame.size.y * 0.25, frame.size.x * 0.66, frame.size.y * 0.21),
		Rect2(frame.position.x + frame.size.x * 0.34, frame.position.y + frame.size.y * 0.44, frame.size.x * 0.32, frame.size.y * 0.29),
		Rect2(frame.position.x + frame.size.x * 0.17, frame.position.y + frame.size.y * 0.65, frame.size.x * 0.66, frame.size.y * 0.22),
		Rect2(frame.position.x + 6, frame.position.y + frame.size.y * 0.08, frame.size.x * 0.16, frame.size.y * 0.80),
	]
	if area >= 0 and area < highlights.size():
		var hl: Rect2 = highlights[area]
		draw_rect(hl, Color(GOLD, 0.12))
		draw_rect(hl, Color(GOLD, 0.85), false, 2.5)
		if area == 3:
			var rhl := Rect2(frame.end.x - 6 - hl.size.x, hl.position.y, hl.size.x, hl.size.y)
			draw_rect(rhl, Color(ROSE, 0.14))
			draw_rect(rhl, Color(ROSE, 0.85), false, 2.5)
	if area == 1:
		for i in 65:
			var pos := Vector2(frame.position.x + frame.size.x * 0.34 + fposmod(i*41+clock*90, frame.size.x * 0.32),
				frame.position.y + frame.size.y * 0.45 + fposmod(i*73, frame.size.y * 0.27))
			draw_line(pos, pos + Vector2(24, -4), Color("ffda8755"), 2, true)
