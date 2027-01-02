extends Node2D

const GOLD := Color("ffcc78")
const TEAL := Color("67fff2")
const INK := Color("1a1532")
const ART = preload("res://assets/art/pharaoh_exe.png")
const SEAL = preload("res://assets/shared/vfx/textures/magic_03.png")
const SUN = preload("res://assets/shared/vfx/textures/flare_01.png")
@onready var arena = get_parent()
@onready var settings = get_node("/root/Music")
var ritual := Node2D.new()
var ritual_phase := 0.0
var ritual_time := 0.0
var last_stage := -1

func _ready() -> void:
	# Mantenha a arquitetura estática em cache durante a animação do céu.
	add_child(ritual)
	ritual.draw.connect(_draw_ritual)
	queue_redraw.call_deferred()

func _process(delta: float) -> void:
	var stage := 2 if arena.blood_moon_active else (1 if arena.blood_moon_warning else 0)
	ritual_time += delta
	if stage==last_stage and ritual_time<1.0/24:
		return
	if not settings.reduced_motion:
		ritual_phase += ritual_time
	ritual_time = 0.0
	last_stage = stage
	ritual.queue_redraw()

func _draw_ritual() -> void:
	_draw_camps()
	_draw_gates()
	var sun := Vector2(1672,407)
	var power := 0.0
	if last_stage==1:
		power = clampf(1-arena.blood_moon_timer/maxf(1,arena.rules.blood_moon_warning),0,1)
	elif last_stage==2:
		power = 1.0
	var hue := TEAL.lerp(Color("ff762b"),power)
	if power>0:
		ritual.draw_rect(Rect2(-720,0,4784,2000),Color("cd4210",power*0.10))
		ritual.draw_texture_rect(SUN,Rect2(sun-Vector2.ONE*460,Vector2.ONE*920),false,Color(GOLD,power*0.48))
	if settings.detail>0:
		for i in 16:
			var angle := TAU*i/16+ritual_phase*0.055
			var axis := Vector2.from_angle(angle)
			var point := sun+axis*289
			ritual.draw_arc(sun,289,angle+0.04,angle+0.34,12,Color(GOLD,0.50),2,true)
			ritual.draw_circle(point,3+power*3,Color(GOLD,0.88))
	if settings.detail>0:
		for side in 2:
			var origin := Vector2(1672,405)
			var axis := Vector2.from_angle(PI*0.5+(1 if side==0 else -1)*0.53)
			for j in 3:
				var ray := axis.rotated((j-1)*0.15+0.035*sin(ritual_phase*0.6+j))
				var wing := ray.orthogonal()*(22+12*j)
				var base := origin+ray*284
				var end := origin+ray*620
				ritual.draw_colored_polygon(PackedVector2Array([base-wing*0.15,base+wing*0.15,end+wing,end-wing]),Color(GOLD,0.045+0.045*power))
	for x in [1260,2084]:
		var altar := Vector2(x,1010)
		ritual.draw_texture_rect(SUN,Rect2(altar-Vector2.ONE*62,Vector2.ONE*124),false,Color(hue,0.56))
		for j in 3:
			var phase := fposmod(ritual_phase*0.55+j/3.0,1)
			var p := altar+Vector2(sin(phase*TAU)*8,-15-65*phase)
			ritual.draw_arc(p,4+2*power,0,TAU,4,Color(hue,1-phase),2,true)
	if last_stage==1:
		ritual.draw_arc(sun,279,-PI/2,-PI/2+TAU*power,96,Color("ffdd8c"),6,true)

func _draw_gates() -> void:
	for side in 2:
		var tint := Color("66faff") if side==0 else Color("ff718d")
		var x: float = arena._mirror(side,arena.BASE_GATE)
		for lane in 3:
			var y: float = arena.MIDDLE if lane==2 else arena.FLOORS[lane]
			var locked: bool = arena.gates.has(Vector2i(side,lane))
			var seal := Vector2(x,y-88)
			if not locked:
				var forward := -1.0 if side==0 else 1.0
				for j in 2:
					var tip := seal+Vector2(forward*(j*14+4),0)
					var base := tip-Vector2(forward*10,0)
					ritual.draw_polyline(PackedVector2Array([base+Vector2.UP*12,tip,base+Vector2.DOWN*12]),GOLD,3,true)
				continue
			ritual.draw_rect(Rect2(x-13,y-174,26,174),Color(tint,0.11))
			for sign_x in [-1,1]:
				var foot := Vector2(x+sign_x*13,y)
				ritual.draw_line(foot,foot+Vector2.UP*174,Color(tint,0.57),1.5,true)
			ritual.draw_circle(seal,21,INK)
			ritual.draw_arc(seal,20,0,TAU,6,tint,2,true)
			ritual.draw_texture_rect(preload("res://assets/shared/icons/lock.svg"),Rect2(seal-Vector2.ONE*10,Vector2.ONE*20),false,tint)
			if lane<2:
				var towers: int = arena.towers(side,lane)
				for j in 2:
					var bead := seal+Vector2((j*2-1)*7,31)
					ritual.draw_circle(bead,6,INK)
					ritual.draw_circle(bead,4,tint if j<towers else Color("534159"))

func _draw_camps() -> void:
	var font := ThemeDB.fallback_font
	for i in arena.JUNGLE.size():
		var home: Vector2 = arena.JUNGLE[i]
		var remaining: float = arena.camps.get(home,0.0)
		var tone: Color = [Color("ffab59"),Color("85fff5"),Color("c1ff75")][i]
		var center := home+Vector2.DOWN*39
		ritual.draw_circle(center,20,INK)
		ritual.draw_arc(center,19,0,TAU,6,Color("b57949"),2,true)
		if remaining<=0:
			ritual.draw_arc(center,12,0,TAU,4,tone,2,true)
			ritual.draw_circle(center,4,tone)
			continue
		var ready := 1-clampf(remaining/maxf(0.01,arena.rules.neutral_return),0,1)
		ritual.draw_arc(center,16,-PI/2,-PI/2+TAU*ready,32,tone,2.5,true)
		ritual.draw_string(font,center+Vector2(-16,5),str(ceili(remaining)),HORIZONTAL_ALIGNMENT_CENTER,32,14,Color.WHITE)
		var rise := clampf(1-remaining/4,0,1)
		if rise>0 and settings.detail>0:
			ritual.draw_texture_rect(SUN,Rect2(home-Vector2(66,86),Vector2(132,132)),false,Color(tone,0.64*rise))
			for j in 3:
				var offset := fposmod(ritual_phase*0.8+j/3.0,1.0)
				ritual.draw_set_transform(home+Vector2.UP*offset*54,0,Vector2(1,0.24))
				ritual.draw_arc(Vector2.ZERO,34-offset*12,0,TAU,28,Color(tone,rise*(1-offset)),2,true)
			ritual.draw_set_transform(Vector2.ZERO)

func _draw() -> void:
	draw_rect(Rect2(-900,-900,5200,4000),INK)
	# Recortes da arte do menu excluem as torres e tropas pintadas.
	draw_rect(Rect2(-900,560,5200,1100),Color("211a39"))
	draw_texture_rect_region(ART,Rect2(0,52,3344,665),Rect2(390,0,1140,227),Color("d6c6e7"))
	for side in 2:
		var x := 0 if side==0 else 2796
		draw_texture_rect_region(ART,Rect2(x,52,548,665),Rect2(0 if side==0 else 1772,0,148,150),Color("958eb5"))
		var wall_x := -720 if side==0 else 3344
		for j in 3:
			draw_texture_rect_region(ART,Rect2(wall_x,52+j*665,720,665),Rect2(0 if side==0 else 1772,0,148,150),Color("514369"))
		for column in [arena._mirror(side,0),arena._mirror(side,548)]:
			draw_rect(Rect2(column-23,52,46,665),INK)
			draw_rect(Rect2(column-16,52,32,665),Color("69425a"))
			for j in 9:
				var mark := Vector2(column,98+j*70)
				draw_arc(mark,11,0,TAU,4,GOLD,2,true)
				draw_circle(mark,4,TEAL if side==0 else Color("ff697a"))
	for i in 20:
		draw_rect(Rect2(0,617+5*i,3344,6),Color(INK,i/22.0))
	for i in 16:
		var x := 44+i*218
		draw_rect(Rect2(x,836,76,834),Color("302040"))
		for j in 6:
			draw_rect(Rect2(x-8,850+j*120,92,8),Color("905465"))
		draw_rect(Rect2(x-24,784,124,64),Color("462643"))
		draw_rect(Rect2(x-24,820,124,9),Color("c6724a"))
		for step in 4:
			var v := Vector2(x+38,916+step*120)
			draw_arc(v,22,0,TAU,5,Color("b16b48"),3)
			draw_line(v-Vector2(0,15),v+Vector2(0,15),Color("d88354"),4)
			draw_texture_rect(SUN,Rect2(v-Vector2(82,82),Vector2(164,164)),false,Color("ff8a3744"))
	draw_rect(Rect2(-900,1420,5200,600),Color("122643"))
	for i in 190:
		draw_line(Vector2(i*133%3400,1420+i*47%405),Vector2(i*133%3400+25+i%77,1420+i*47%405),Color("43b7ca47"),3)
	draw_texture_rect_region(ART,Rect2(0,1620,3344,336),Rect2(300,691,1320,128),Color("9889b9"))
	draw_texture_rect_region(ART,Rect2(1260,1010,824,310),Rect2(777,448,366,137),Color("ad99b6"))
	for x in [1260,2084]:
		draw_rect(Rect2(x-16,1010,32,310),INK)
		draw_rect(Rect2(x-11,1010,22,310),Color("805147"))
		for i in 5:
			var diamond := Vector2(x,1041+60*i)
			draw_arc(diamond,9,0,TAU,4,GOLD,2,true)
			draw_circle(diamond,3,TEAL)
	for side in 2:
		var x := 0 if side==0 else 2888
		draw_texture_rect_region(ART,Rect2(x,750,456,430),Rect2(0 if side==0 else 1700,387,220,208),Color("82759a"))
		var border: float = arena._mirror(side,456)
		draw_rect(Rect2(border-15,748,30,432),INK)
		draw_rect(Rect2(border-9,748,18,432),Color("8d5747"))
		for i in 6:
			var p := Vector2(border,780+70*i)
			draw_arc(p,10,0,TAU,4,GOLD,2,true)
		for path_x in [755,1025]:
			_channel(arena._mirror(side,path_x),720,1620)
	_channel(1672,720,1010)
	_channel(1672,1320,1620)
	for child in arena.get_children():
		if not child is StaticBody2D or child.get_child_count()==0:
			continue
		var shape = child.get_child(0)
		if not shape is CollisionShape2D or not shape.shape is RectangleShape2D or shape.shape.size.y!=12:
			continue
		var width: float = shape.shape.size.x
		var pos: Vector2 = child.position-Vector2(width/2,6)
		var edge := TEAL if shape.one_way_collision else GOLD
		var depth := 21 if shape.one_way_collision else 68
		draw_rect(Rect2(pos,Vector2(width,depth)),INK)
		draw_rect(Rect2(pos+Vector2(2,9),Vector2(width-4,depth-13)),Color("734151"))
		draw_line(pos,pos+Vector2(width,0),edge,5)
		draw_line(pos+Vector2(0,depth),pos+Vector2(width,depth),Color(edge,0.52),3)
		if shape.one_way_collision:
			draw_rect(Rect2(pos+Vector2(3,5),Vector2(width-6,12)),Color("164553"))
		var pieces := maxi(1,roundi(width/69.0))
		for i in pieces:
			var v := pos+Vector2(width*(i+0.5)/pieces,depth*0.5)
			if shape.one_way_collision:
				draw_polyline(PackedVector2Array([v+Vector2(-7,-3),v+Vector2(0,3),v+Vector2(7,-3)]),edge,2,true)
			else:
				draw_line(v+Vector2(-25,-23),v+Vector2(-25,23),INK,2)
				draw_arc(v,12,0,TAU,4,Color("ce8251"),3)
				draw_circle(v,4,GOLD)
		if child.has_meta("jump_height"):
			var pad := Vector2(child.position.x,pos.y)
			draw_texture_rect_region(ART,Rect2(pad-Vector2(42,1),Vector2(84,23)),Rect2(924,332,78,24))
	# Friso sob o piso da cripta, sem cobrir os combatentes.
	draw_rect(Rect2(1260,1341,824,58),Color("1b1329"))
	for side in [-1,1]:
		for j in 5:
			var p := Vector2(1672+side*(40+j*79),1350)
			draw_polyline(PackedVector2Array([p,p+Vector2(side*32,16),p+Vector2(side*63,0)]),Color("99603f"),3,true)
	draw_line(Vector2(1260,1399),Vector2(2084,1399),GOLD,2)
	for x in [180,1672,3164]:
		var point := Vector2(x,1080 if x!=1672 else 905)
		draw_texture_rect(SEAL,Rect2(point-Vector2(85,85),Vector2(170,170)),false,Color(TEAL,0.68))
		draw_texture_rect(SUN,Rect2(point-Vector2(142,142),Vector2(284,284)),false,Color(TEAL,0.35))

func _channel(x: float, top: float, bottom: float) -> void:
	draw_rect(Rect2(x-39,top,78,bottom-top),Color("39f9ea11"))
	for side in [-1,1]:
		draw_line(Vector2(x+side*39,top),Vector2(x+side*39,bottom),Color("85fff935"),2)
	for i in range(1,int((bottom-top)/70)):
		var p := Vector2(x,bottom-70*i)
		draw_polyline(PackedVector2Array([p+Vector2(-10,5),p+Vector2(0,-3),p+Vector2(10,5)]),Color("82fff999"),3,true)
