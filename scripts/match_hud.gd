extends Control

const UI = preload("res://scripts/interface_style.gd")
const TEAMS := [Color("59dcff"),Color("ff788f")]
@onready var w = get_parent().get_parent()
@onready var s = w.get_node("Hero/Combat/Skills")
@onready var progress = w.get_node("Progression")
@onready var audio = get_node("/root/Sfx")
@onready var music = get_node("/root/Music")
var hp_tail := 1.0
var time := 0.0
var level := 0
var gold := -1
var towers := [4,4]
var moon := false
var banner := ""
var life := 0.0
var banner_color := UI.GOLD

func _ready() -> void:
	mouse_filter = MOUSE_FILTER_IGNORE
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

func _notice(caption: String,tint: Color,event: String) -> void:
	banner = caption
	banner_color = tint
	life = 2.2
	audio.play(event)

func _process(delta: float) -> void:
	if not s.hero:
		return
	var team: int = progress.local_team
	var now: int = progress.level()
	var balance: int = progress.wallets[w.hero]
	if now>level and level>0:
		_notice("ULTIMATE LIBERADA" if now==12 else "NÍVEL  %d"%now,UI.GOLD,"coin")
	elif gold>=0 and balance>gold:
		audio.play("coin")
	elif gold>=0 and balance<gold:
		audio.play("buy")
	if not moon and w.blood_moon_active:
		_notice("LUA DE SANGUE",Color("ff7b82"),"blood_moon")
	for i in 2:
		if level>0 and w.towers(i)<towers[i]:
			_notice("TORRE ALIADA PERDIDA" if team==i else "TORRE INIMIGA DESTRUÍDA",TEAMS[1-i],"tower")
		towers[i] = w.towers(i)
	moon = w.blood_moon_active
	gold = balance
	level = now
	life = maxf(0,life-delta)
	time += delta
	hp_tail = maxf(float(s.hp)/s.maximum,move_toward(hp_tail,0,delta*0.55))
	queue_redraw()

func _text(x: float,y: float,caption: String,ink: Color,px := 14,width := -1.0,align := HORIZONTAL_ALIGNMENT_LEFT) -> void:
	var font := ThemeDB.fallback_font
	if width>0:
		while px>10 and font.get_string_size(caption,HORIZONTAL_ALIGNMENT_LEFT,-1,px).x>width:
			px -= 1
	draw_string(font,Vector2(x,y),caption,align,width,px,ink)

func _bar(x: float,y: float,length: float,h: float,fraction: float,tint: Color) -> void:
	draw_rect(Rect2(x,y,length,h),Color("38304c"))
	draw_rect(Rect2(x,y,length*clampf(fraction,0,1),h),tint)

func _skill(i: int,x: float,y: float) -> void:
	var spell = s.slots[i]
	var wait: float = s.cooldowns.get(spell,0.0)
	var locked := i==2 and level<12
	var tint: Color = [UI.CYAN,Color("c6a1ff"),UI.GOLD][i]
	var ready_now: bool = wait<=0 and not locked and s.hp>spell.cost
	var ink := tint if ready_now else Color("afa5c3")
	draw_rect(Rect2(x,y,148,55),Color("211d36"))
	draw_rect(Rect2(x,y,148,55),Color(ink,0.48),false,1)
	if not locked:
		_bar(x,y+52,148,3,1.0-wait/spell.cooldown,tint)
	var key: String = ["Q · LB","E · RB","ESPAÇO · Y"][i]
	_text(x+9,y+18,key,ink,12)
	var state := "Nv. 12" if locked else ("%.1f s"%wait if wait>0 else ("Pronta" if ready_now else "Sem vida"))
	_text(x+85,y+18,state,ink,12,55,HORIZONTAL_ALIGNMENT_RIGHT)
	_text(x+9,y+40,spell.title,UI.PALE if ready_now else ink,15,131)

func _draw() -> void:
	if level==0 or not s.hero:
		return
	var team: int = progress.local_team
	var tint: Color = TEAMS[team]
	var wide := size.x
	var cx := wide*0.5
	var base := size.y-68
	var hp: float = float(s.hp)/s.maximum
	var pulse := 0.5 if music.reduced_motion else 0.5+0.5*sin(time*4)
	if hp<0.25 and hp>0 and not w.finished:
		draw_rect(Rect2(0,0,wide,size.y),Color(1,0.15,0.24,0.18+0.2*pulse),false,4)
	draw_rect(Rect2(0,0,wide,35),Color("0e0b1a"))
	draw_line(Vector2(0,34),Vector2(wide,34),Color("493657"))
	_text(20,23,"ONDA  %02d"%w.wave,UI.PALE,15)
	_text(126,23,"Próxima em %d s"%ceili(w.countdown),Color("b1a8cc"),14)
	_text(cx-231,23,"AZUL    ↑ %d    ↓ %d"%[w.towers(0,0),w.towers(0,1)],TEAMS[0],14,160,HORIZONTAL_ALIGNMENT_RIGHT)
	draw_rect(Rect2(cx-52,0,104,35),Color("262037"))
	_text(cx-51,24,get_parent()._clock(w.elapsed),Color.WHITE,18,102,HORIZONTAL_ALIGNMENT_CENTER)
	_text(cx+71,23,"↑ %d    ↓ %d    VERMELHO"%[w.towers(1,0),w.towers(1,1)],TEAMS[1],14)
	var caption := "M   Visão geral     •     Esc   Menu"
	if w.online_match:
		caption = "M   Visão geral     •     Esc   Sair"
	if moon or w.blood_moon_warning:
		caption = ("Lua de Sangue  +%d%%   "%roundi(w.rules.blood_moon_bonus*100) if moon else "Lua de Sangue em ")+str(ceili(w.blood_moon_timer))+" s"
	_text(wide-308,23,caption,Color("ff8d9d") if moon or w.blood_moon_warning else Color("cfc4e6"),14,245,HORIZONTAL_ALIGNMENT_RIGHT)
	draw_line(Vector2(0,base),Vector2(wide,base),Color("655078"))
	draw_texture_rect(UI.PORTRAITS[s.hero.kit],Rect2(9,base+4,58,58),false)
	_text(74,base+19,s.hero.hero_name+"   ·   Nv. "+str(level),tint,15,132)
	_text(207,base+19,"%d / %d"%[s.hp,s.maximum],Color.WHITE,13,94,HORIZONTAL_ALIGNMENT_RIGHT)
	_bar(74,base+26,227,9,hp_tail,UI.GOLD)
	draw_rect(Rect2(74,base+26,227*hp,9),tint if hp>0.25 else Color("ff536b"))
	var step: int = progress.rules.xp_step
	_text(284,23,"XP "+str(progress.xp[team]%step)+"/"+str(step) if level<15 else "XP MÁX",Color("c2b0fd"),13,93)
	_bar(74,base+39,227,3,1.0 if level==15 else float(progress.xp[team]%step)/step,Color("bd97ff"))
	var passive: String = s.hero.passive
	if s.hero.kit==HeroDefinition.Kit.CERBERUS:
		passive += " · "+s.extra.ELEMENTS[s.extra.head]
	_text(74,base+58,passive,Color("d4cce6"),12,152)
	_text(229,base+58,"T  Trocar" if not w.has_method("trade") else "Talentos %d/4"%progress.talents.size(),UI.GOLD,12,72,HORIZONTAL_ALIGNMENT_RIGHT)
	for i in 3:
		_skill(i,317+i*154,base+7)
	var x := wide-362
	_text(x,base+21,"%d ouro"%gold,UI.GOLD,16,115)
	_text(x+121,base+21,"F   •   Escolha um talento" if progress.next_choice() else "F   •   Loja na base",UI.CYAN,14)
	var bag = s.inventory
	for i in 6:
		var rect := Rect2(x+i*37,base+27,33,33)
		draw_rect(rect,Color("241e33"))
		draw_rect(rect,Color("5b506e"),false,1)
		if i<bag.slots.size():
			draw_texture_rect(bag.slots[i].icon,rect.grow(-1),false)
		else:
			_text(rect.position.x,base+49,"+",Color("79708b"),17,33,HORIZONTAL_ALIGNMENT_CENTER)
	var combat = s.get_parent()
	var left: float = combat.remaining
	_text(x+233,base+45,"Ataque  "+("%.1f s"%left if left>0 else "pronto"),UI.PALE,13,116)
	_bar(x+233,base+52,108,4,1.0-left/combat.definition.cooldown,tint)
	if w.finished or w.overview:
		return
	if life>0 and w.respawn<=0:
		var a := minf(1,life*3)
		var y := 125.0 if music.reduced_motion else 125-10*maxf(0,life-1.85)*2
		draw_rect(Rect2(cx-151,y-22,302,32),Color(UI.INK,0.89*a))
		_text(cx-145,y,banner,Color(banner_color,a),15,290,HORIZONTAL_ALIGNMENT_CENTER)
	if w.recall>0:
		_bar(cx-100,base-28,200,6,w.recall/w.rules.recall_seconds,UI.CYAN)
