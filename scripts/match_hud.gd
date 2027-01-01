extends Control

const UI = preload("res://scripts/interface_style.gd")
const TEAMS := [Color("59dcff"),Color("ff788f")]
@onready var w = get_parent().get_parent()
@onready var s = w.get_node("Hero/Combat/Skills")
@onready var progress = w.get_node("Progression")
@onready var audio = get_node("/root/Sfx")
@onready var music = get_node("/root/Music")
var gained := 0
var gold_time := 0.0
var attack_duration := 0.0
var cooldown_totals := [0.0,0.0,0.0]
var ready_glow := [0.0,0.0,0.0]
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
		gained = (gained if gold_time>0.55 else 0)+balance-gold
		gold_time = 1.2
		audio.play("coin")
	elif gold>=0 and balance<gold:
		audio.play("buy")
	if not moon and w.blood_moon_active:
		_notice("RITUAL SOLAR" if w.egyptian else "LUA DE SANGUE",Color("ff7b82"),"blood_moon")
	for i in 2:
		if level>0 and w.towers(i)<towers[i]:
			_notice("TORRE ALIADA PERDIDA" if team==i else "TORRE INIMIGA DESTRUÍDA",TEAMS[1-i],"tower")
		towers[i] = w.towers(i)
	moon = w.blood_moon_active
	gold = balance
	level = now
	life = maxf(0,life-delta)
	time += delta
	gold_time = maxf(0,gold_time-delta)
	var attack: float = s.get_parent().remaining
	attack_duration = maxf(attack_duration,attack) if attack>0 else 0.0
	for i in 3:
		var left: float = s.cooldowns.get(s.slots[i],0.0)
		ready_glow[i] = maxf(0,ready_glow[i]-delta)
		if left>0:
			cooldown_totals[i] = maxf(cooldown_totals[i],left)
		elif cooldown_totals[i]>0:
			cooldown_totals[i] = 0.0
			ready_glow[i] = 0.45
	hp_tail = maxf(float(s.hp)/s.maximum,move_toward(hp_tail,0,delta*0.55))
	queue_redraw()

func _text(x: float,y: float,caption: String,ink: Color,px := 14,width := -1.0,align := HORIZONTAL_ALIGNMENT_LEFT) -> void:
	var font := preload("res://assets/shared/ui/fonts/Exo2.ttf")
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
	var invalid_floor: bool = i==2 and s.hero.kit==HeroDefinition.Kit.FRANK and not w.hero.get_meta("on_floor",w.hero.is_on_floor())
	var stunned: bool = w.hero.get("stun")!=null and w.hero.stun>0
	var ready_now: bool = not stunned and wait<=0 and not locked and s.hp>s.health_cost(spell) and s.silence<=0 and not invalid_floor
	var ink := tint if ready_now else Color("afa5c3")
	var fill := clampf(1.0-wait/maxf(0.001,cooldown_totals[i]),0,1)
	var queued: bool = s.pending_slot==i
	var window: bool = wait>0 and wait<=s.input_grace and not locked and not stunned and s.silence<=0 and s.hp>s.health_cost(spell)
	if queued or window:
		ink = UI.GOLD
	var glow: float = 0.0 if music.reduced_motion else ready_glow[i]
	draw_rect(Rect2(x,y,148,55),Color("19162c"))
	if not locked:
		draw_rect(Rect2(x,y,148*fill,55),Color(tint,0.11+0.35*glow))
		if ready_now:
			draw_line(Vector2(x,y),Vector2(x+148,y),tint,2)
		elif wait>0:
			draw_line(Vector2(x+148*fill,y+1),Vector2(x+148*fill,y+51),Color(tint,0.35),1)
	draw_rect(Rect2(x,y,148,55),Color(ink,1.0 if queued or window else 0.48),false,2 if queued else 1)
	if not locked:
		_bar(x,y+52,148,3,fill,tint)
	var key: String = ["Q · LB","E · RB","ESPAÇO · Y"][i]
	_text(x+9,y+18,key,ink,12)
	var state := "Nv. 12" if locked else ("%.1f s"%wait if wait>0 else ("Pronta" if ready_now else "Falta HP"))
	if not locked and wait<=0:
		if stunned:
			state = "Atordoado"
		elif s.silence>0:
			state = "Silêncio"
		elif invalid_floor:
			state = "No chão"
		elif not ready_now:
			state = "Falta HP"
		else:
			var active: float = s.ultimate if i==2 else (s.buff if i==1 else 0.0)
			if active>0:
				state = "%.1f s"%active
	if window:
		state = "Antecipe"
	if queued:
		state = "Na fila"
		ink = UI.GOLD
	if w.respawn>0:
		state = "Aguarde"
	elif ready_now and s.health_cost(spell)>0:
		state = "−%d HP"%s.health_cost(spell)
		ink = Color("ffb3bf")
	_text(x+85,y+18,state,ink,12,55,HORIZONTAL_ALIGNMENT_RIGHT)
	var center := Vector2(x+132,y+35)
	draw_arc(center,9,0,TAU,32,Color(tint,0.2),3,true)
	var progress_ratio := clampf((level-1)/11.0,0,1) if locked else fill
	if progress_ratio>0:
		draw_arc(center,9,-PI/2,TAU*progress_ratio-PI/2,32,tint,2,true)
	if locked:
		draw_texture_rect(preload("res://assets/shared/icons/lock.svg"),Rect2(center-Vector2(6,6),Vector2(12,12)),false,ink)
	elif ready_now:
		draw_colored_polygon(PackedVector2Array([center+Vector2.UP*6,center+Vector2.RIGHT*4,center+Vector2.DOWN*6,center+Vector2.LEFT*4]),tint)
	_text(x+9,y+40,spell.title,UI.PALE if ready_now else ink,15,109)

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
	if w.egyptian:
		caption = caption.replace("Lua de Sangue","Ritual solar")
	_text(wide-308,23,caption,Color("ff8d9d") if moon or w.blood_moon_warning else Color("cfc4e6"),14,245,HORIZONTAL_ALIGNMENT_RIGHT)
	draw_line(Vector2(0,base),Vector2(wide,base),Color("655078"))
	draw_circle(Vector2(38,base+33),30,Color(tint,0.12))
	draw_arc(Vector2(38,base+33),30,-PI/2,-PI/2+TAU*hp,40,tint,2,true)
	draw_texture_rect(UI.PORTRAITS[s.hero.kit],Rect2(9,base+4,58,58),false)
	_text(74,base+19,s.hero.hero_name+"   ·   Nv. "+str(level),tint,15,132)
	_text(207,base+19,"%d / %d"%[s.hp,s.maximum],Color.WHITE,13,94,HORIZONTAL_ALIGNMENT_RIGHT)
	_bar(74,base+26,227,9,hp_tail,UI.GOLD)
	draw_rect(Rect2(74,base+26,227*hp,9),tint if hp>0.25 else Color("ff536b"))
	for mark in range(1,10):
		var cut := 74+22.7*mark
		draw_line(Vector2(cut,base+26),Vector2(cut,base+35),Color("08061788"),1)
	var step: int = progress.rules.xp_step
	_text(284,23,"XP "+str(progress.xp[team]%step)+"/"+str(step) if level<15 else "XP MÁX",Color("c2b0fd"),13,93)
	_bar(74,base+39,227,3,1.0 if level==15 else float(progress.xp[team]%step)/step,Color("bd97ff"))
	var passive: String = s.hero.passive
	if s.hero.kit==HeroDefinition.Kit.CERBERUS:
		passive += " · "+s.extra.ELEMENTS[s.extra.head]
	elif s.hero.kit==HeroDefinition.Kit.BANSHEE:
		passive += " · %d/%d"%[s.extra.resonance,s.hero.resonance_hits]
	elif s.hero.kit in [HeroDefinition.Kit.FRANK,HeroDefinition.Kit.SACI,HeroDefinition.Kit.JACK,HeroDefinition.Kit.TAURUS]:
		passive += " · %d%%"%floori(s.charge*100)
		_bar(74,base+62,152,2,s.charge,UI.GOLD)
		if s.charge>1:
			draw_rect(Rect2(74,base+62,152*(s.charge-1),2),UI.CYAN)
	_text(74,base+58,passive,Color("d4cce6"),12,152)
	_text(229,base+58,"T  Trocar" if not w.has_method("trade") else "Talentos %d/4"%progress.talents.size(),UI.GOLD,12,72,HORIZONTAL_ALIGNMENT_RIGHT)
	for i in 3:
		_skill(i,317+i*154,base+7)
	var x := wide-362
	draw_texture_rect(preload("res://assets/shared/icons/coins.svg"),Rect2(x-2,base+5,19,19),false,UI.GOLD)
	draw_line(Vector2(74,base+26),Vector2(74+227*hp,base+26),Color(1,1,1,0.5),1)
	_text(x+21,base+21,"%d ouro"%gold,UI.GOLD,16,96)
	if gold_time>0 and not w.overview:
		var y := base-12 if music.reduced_motion else base-12-16*(1.2-gold_time)
		draw_rect(Rect2(x-3,y-17,90,23),Color(UI.INK,minf(0.9,gold_time*3)))
		_text(x,y,"+%d ouro"%gained,Color(UI.GOLD,minf(1.0,gold_time*3)),13,84,HORIZONTAL_ALIGNMENT_CENTER)
	_text(x+121,base+21,"G   •   Talento disponível" if progress.next_choice() else "F  Loja   ·   Tab  Builds   ·   G  Talentos",UI.CYAN,13,233)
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
	_text(x+233,base+45,"Ataque  "+("%.1f s"%(ceilf(left*10)/10) if left>0 else "pronto"),UI.PALE,13,116)
	_bar(x+233,base+52,108,4,1.0-left/maxf(0.001,attack_duration),tint)
	if w.finished or w.overview:
		return
	if w.respawn<=0:
		_statuses(base)
	if w.respawn<=0:
		for unit in w.units:
			if unit.kind==w.Kind.CORE and unit.team!=team and unit.warning>0 and w.hero.position.distance_to(unit.marked)<=w.SLAM_RADIUS:
				draw_rect(Rect2(cx-142,151,284,32),Color("380f21ee"))
				_text(cx-140,172,"Saia da área   •   %.1f s"%unit.warning,Color("ffbe96"),16,280,HORIZONTAL_ALIGNMENT_CENTER)
				_bar(cx-142,181,284,3,unit.warning/maxf(w.rules.warning_time,0.01),Color("ff6767"))
				break
	if life>0 and w.respawn<=0:
		var a := minf(1,life*3)
		var y := 125.0 if music.reduced_motion else 125-10*maxf(0,life-1.85)*2
		draw_rect(Rect2(cx-151,y-22,302,32),Color(UI.INK,0.95*a))
		if music.detail>0:
			var flare := preload("res://assets/shared/vfx/textures/flare_01.png")
			draw_texture_rect(flare,Rect2(cx-145,y-30,290,50),false,Color(banner_color,0.32*a))
		var emblem := preload("res://assets/shared/icons/trophy.svg")
		if banner.begins_with("TORRE"):
			emblem = preload("res://assets/shared/icons/shield.svg")
		elif banner.contains("LUA") or banner.contains("RITUAL"):
			emblem = preload("res://assets/shared/icons/flame.svg")
		draw_texture_rect(emblem,Rect2(cx-140,y-16,19,19),false,Color(banner_color,a))
		draw_line(Vector2(cx-151,y+10),Vector2(cx+151,y+10),Color(banner_color,0.65*a),2)
		for side in [-1,1]:
			var point := Vector2(cx+side*151,y-6)
			draw_colored_polygon(PackedVector2Array([point+Vector2.UP*16,point+Vector2(side*12,0),point+Vector2.DOWN*16]),Color(banner_color,a))
		_text(cx-118,y,banner,Color(banner_color,a),15,251,HORIZONTAL_ALIGNMENT_CENTER)
	if w.recall>0:
		var ratio := clampf(w.recall/w.rules.recall_seconds,0,1)
		draw_rect(Rect2(cx-118,base-54,236,44),Color("100e20f4"))
		_text(cx-108,base-34,"Voltando à base  •  %.1f s"%maxf(0,w.rules.recall_seconds-w.recall),UI.CYAN,14,216,HORIZONTAL_ALIGNMENT_CENTER)
		_bar(cx-100,base-24,200,6,ratio,UI.CYAN)
		draw_circle(Vector2(cx-100+200*ratio,base-21),4,Color.WHITE)

func _statuses(base: float) -> void:
	var effects := []
	var hero = w.hero
	if hero.get("stun")!=null and hero.stun>0:
		effects.append(["Atordoado",hero.stun,TEAMS[1]])
	if hero.rooted>0:
		effects.append(["Imóvel",hero.rooted,TEAMS[1]])
	if hero.get("snare")!=null and hero.snare>0:
		effects.append(["Preso",hero.snare,TEAMS[1]])
	if s.silence>0:
		effects.append(["Silêncio",s.silence,TEAMS[1]])
	if s.slow_time>0:
		effects.append(["Lentidão",s.slow_time,TEAMS[1]])
	if s.shield>0 and s.shield_time>0:
		effects.append(["Escudo +%d"%s.shield,s.shield_time,UI.CYAN])
	if s.grab_time>0:
		effects.append(["Arremesso",s.grab_time,UI.GOLD])
	if s.ultimate>0:
		effects.append([s.hero.ultimate.title,s.ultimate,UI.GOLD])
	if s.buff>0 and s.hero.kit!=HeroDefinition.Kit.FRANK:
		effects.append([s.hero.skill_b.title,s.buff,UI.CYAN])
	for i in mini(4,effects.size()):
		var effect: Array = effects[i]
		var x := 12+i*163
		var y := base-35.0 if w.recall<=0 else base-60.0
		draw_rect(Rect2(x,y,156,27),Color("110d21ea"))
		draw_rect(Rect2(x,y,3,27),effect[2])
		_text(x+9,y+18,effect[0],effect[2],13,100)
		_text(x+106,y+18,"%.1fs"%effect[1],Color.WHITE,12,43,HORIZONTAL_ALIGNMENT_RIGHT)
