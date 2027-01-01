extends Control

const GOLD = Color("ffcc74")
const AZURE = Color("53eff0")
const ROSE = Color("ff7287")
const INK = Color("14132b")
const INFO = [
	"Rota superior   •   Múmias avançam entre obeliscos e passagens verticais.",
	"Templo do eclipse   •   A tempestade de areia encobre o ritual central.",
	"Rota inferior   •   Escaravelhos disputam as pontes sobre o Nilo.",
	"Bases   •   Destrua as torres de uma rota para enfrentar a Esfinge Eterna."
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
		b.text = ["Obeliscos","Ritual","Nilo","Esfinges"][i]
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
	draw_string(font,Vector2(60,58),"PHARAOH.EXE",0,-1,36,GOLD)
	draw_string(font,Vector2(390,53),"EGITO     /     ESTUDO DE MAPA     •     FORA DA ROTAÇÃO",0,-1,15,Color("c1bada"))
	for i in 105:
		draw_rect(Rect2(0,80+i*4,size.x,4),Color("22183d").lerp(Color("ff9c50"),minf(1,i/69.0)))
	var sun := Vector2(576,185)
	for i in 9:
		draw_circle(sun,78+i*7,Color(1,0.59,0.22,0.043))
	draw_circle(sun,77,GOLD)
	draw_circle(sun+Vector2(2,-5),71,Color("281736"))
	for i in 64:
		draw_circle(Vector2(fposmod(i*139.2,1152),84+fposmod(i*93.9,113)),1,Color("ffe1a1"))
	for x in [90,335,817,1062]:
		var top := Vector2(x,140 if x in [335,817] else 200)
		poly([top,Vector2(x-204,364),Vector2(x+204,364)],Color("824355"))
		poly([top,Vector2(x-20,364),Vector2(x+204,364)],Color("462441"))
		poly([top,top+Vector2(-21,23),top+Vector2(21,23)],GOLD)
	for i in 6:
		var y := 336+i*22
		draw_rect(Rect2(0,y,1152,26),Color("6c3443").lerp(INK,i/5.0))
	draw_rect(Rect2(0,451,1152,49),Color("134461"))
	for i in 50:
		var pos := Vector2(fposmod(55*i+clock*18,1152),456+i%7*6)
		draw_line(pos,pos+Vector2(35,0),Color("347a88"),2)
	for lane in 2:
		var y := 218+lane*215
		var tint := GOLD if area==lane*2 else Color("92635b")
		draw_rect(Rect2(144,y,864,20),INK)
		draw_line(Vector2(144,y),Vector2(1008,y),tint,4)
		for x in [244,382,770,908]:
			var c := AZURE if x<576 else ROSE
			poly([Vector2(x-14,y),Vector2(x-9,y-52),Vector2(x,y-70),Vector2(x+9,y-52),Vector2(x+14,y)],INK)
			draw_line(Vector2(x,y-48),Vector2(x,y-12),c,4)
			draw_circle(Vector2(x,y-53),5,c)
			draw_rect(Rect2(x-19,y-5,38,6),c)
		for x in [300,852]:
			draw_dashed_line(Vector2(x,240),Vector2(x,429),Color("d6b489"),2,8)
			draw_rect(Rect2(x-32,328,64,7),GOLD)
	for side in [-1,1]:
		draw_set_transform(Vector2(576+side*461,340),0,Vector2(-side,1))
		var c := AZURE if side<0 else ROSE
		draw_rect(Rect2(-69,0,149,96),INK)
		draw_rect(Rect2(-75,-7,164,9),c)
		poly([Vector2(-70,-8),Vector2(-67,-61),Vector2(-33,-82),Vector2(31,-81),Vector2(46,-30),Vector2(81,-23),Vector2(81,-8)],Color("311d35"))
		poly([Vector2(-27,-47),Vector2(-12,-120),Vector2(47,-127),Vector2(61,-51)],GOLD)
		for j in 5:
			draw_line(Vector2(-11-j*3,-111+j*13),Vector2(41,-111+j*13),INK,6)
		poly([Vector2(9,-108),Vector2(53,-108),Vector2(63,-88),Vector2(49,-66),Vector2(24,-69)],Color("9d6043"))
		draw_line(Vector2(26,-97),Vector2(51,-93),c,5)
		draw_circle(Vector2(37,-120),9,c)
		draw_arc(Vector2.ZERO,77,0,PI,48,GOLD if area==3 else c,3)
	draw_set_transform(Vector2.ZERO)
	var center := Vector2(576,320)
	draw_rect(Rect2(456,355,240,14),INK)
	for i in 3:
		draw_arc(center,26+i*11,0,TAU,48,GOLD if area==1 else Color("cb8759"),2,true)
	draw_circle(center,15,AZURE)
	draw_circle(center,8,INK)
	if area==1:
		for i in 95:
			var pos := Vector2(400+fposmod(i*41+clock*90,330),260+fposmod(i*73,101))
			draw_line(pos,pos+Vector2(27,-4),Color("ffda874a"),2,true)
