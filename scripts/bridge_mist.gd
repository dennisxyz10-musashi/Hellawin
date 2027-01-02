extends Node2D

@export var mist: Texture2D = preload("res://assets/shared/vfx/textures/smoke_04.png")
@onready var settings = get_node("/root/Music")
var clock := 0.0

func _process(delta: float) -> void:
	if not get_node("/root/Music").reduced_motion:
		clock += delta
	queue_redraw()

func _draw_return(map) -> void:
	if map.finished or map.overview or map.respawn>0 or not map.hero.visible:
		return
	var returning: bool = map.recall>0
	if not returning and not map.at_base():
		return
	var tint := Color("66ecff") if map.progress.local_team==0 else Color("ff8491")
	var charge := clampf(map.recall/map.rules.recall_seconds,0,1) if returning else 1.0
	var foot: Vector2 = map.hero.global_position+Vector2(0,22)
	draw_set_transform(foot,0,Vector2(1,0.29))
	draw_arc(Vector2.ZERO,39,-PI/2,TAU*charge-PI/2,48,tint,3,true)
	if settings.detail>0:
		draw_texture_rect(preload("res://assets/shared/vfx/textures/magic_01.png"),Rect2(-39,-39,78,78),false,Color(tint,0.55))
	draw_set_transform(Vector2.ZERO)
	if settings.detail==2 and (returning or map.skills.hp<map.skills.maximum):
		for i in 8:
			var u := fposmod(clock*0.8+i*0.375,1)
			var mark := foot+Vector2(sin(i*3.7)*32,-u*74)
			var color := Color(tint,sin(PI*u)*0.78)
			if returning:
				draw_line(mark,mark+Vector2(0,-4-10*charge),color,2,true)
			else:
				draw_line(mark-Vector2(3,0),mark+Vector2(3,0),color,2)
				draw_line(mark-Vector2(0,3),mark+Vector2(0,3),color,2)

func _graveyard(map) -> void:
	var bounds := get_global_transform_with_canvas().affine_inverse()*get_viewport_rect()
	var moon: bool = map.blood_moon_active
	var flare := preload("res://assets/shared/vfx/textures/flare_01.png")
	var glow := Color("ff674d") if moon else Color("83fff0")
	for i in [0,22,54][settings.detail]:
		var u := fposmod(i*0.618+clock*0.14,1)
		var point := Vector2(56+i*617%3220+sin(clock+i)*13,700+i*271%920-70*u)
		if not bounds.has_point(point):
			continue
		var strength := sin(u*PI)
		draw_texture_rect(flare,Rect2(point-Vector2.ONE*13,Vector2.ONE*26),false,Color(glow,0.38*strength))
		draw_circle(point,1.4,Color(glow,strength))
	# Os altares indicam os pontos de retorno da selva sem expor inimigos.
	if not map.online_match:
		for home in map.camps:
			if not bounds.has_point(home):
				continue
			var seconds: float = map.camps[home]
			var ratio := clampf(1-seconds/maxf(0.01,map.rules.neutral_return),0,1)
			var seal: Vector2 = home+Vector2.DOWN*28
			draw_circle(seal,16,Color("130e26ed"))
			draw_arc(seal,14,-PI/2,-PI/2+ratio*TAU,28,glow,2.2,true)
			draw_string(ThemeDB.fallback_font,seal+Vector2(-14,5),str(ceili(seconds)),HORIZONTAL_ALIGNMENT_CENTER,28,13,Color.WHITE)
	if settings.detail<=0:
		return
	for area in map.FOG:
		if not bounds.intersects(area):
			continue
		for edge in [area.position.x,area.end.x]:
			var foot := Vector2(edge,area.end.y-5)
			var lamp := foot-Vector2(0,38)
			draw_line(foot,lamp,Color("21132c"),4,true)
			draw_circle(lamp,7,Color("231935"))
			draw_arc(lamp,6,0,TAU,4,glow,1.5,true)
			draw_texture_rect(flare,Rect2(lamp-Vector2.ONE*24,Vector2.ONE*48),false,Color(glow,0.7))
			draw_circle(lamp,2.5,Color.WHITE)

func _passage_cues(map) -> void:
	if map.overview or map.finished or map.respawn>0:
		return
	var hero = map.hero
	if not hero.is_on_floor() or not hero.visible:
		return
	for i in hero.get_slide_collision_count():
		var contact = hero.get_slide_collision(i)
		var floor_body = contact.get_collider()
		if not floor_body or contact.get_normal().y>=-0.9:
			continue
		var up: bool = floor_body.has_meta("jump_height")
		var down: bool = floor_body.is_in_group("one_way")
		if not up and not down:
			continue
		var feet: Vector2 = hero.position+Vector2.DOWN*24
		for side in [-1,1]:
			if (side<0 and not up) or (side>0 and not down):
				continue
			var center := feet+Vector2(side*34,side*13)
			var col := Color("ffde85") if side<0 else Color("78fff6")
			draw_circle(center,10,Color("120b25dd"))
			var tip := center+Vector2(0,side*4)
			draw_polyline(PackedVector2Array([tip+Vector2(-5,-side*5),tip,tip+Vector2(5,-side*5)]),col,2.5,true)
		break

func _draw() -> void:
	var map = get_parent()
	if map.get("hero") and map.get("progress"):
		_draw_return(map)
	if map.get("egyptian")!=null:
		_passage_cues(map)
		if not map.egyptian:
			_graveyard(map)
	if map.get("egyptian")==true and settings.detail>0:
		var storm: bool = map.blood_moon_active
		var bounds := get_global_transform_with_canvas().affine_inverse()*get_viewport_rect()
		for x in [755,1025,1672,2319,2589]:
			for i in 6:
				var y := 720+fposmod(i*150-clock*74,900)
				if x==1672 and y>1010 and y<1320:
					continue
				var mote := Vector2(x+30*sin(i*7+x+clock),y)
				if bounds.has_point(mote):
					draw_line(mote,mote+Vector2.DOWN*7,Color("8cfff68c"),1.6,true)
		for i in (88 if storm else 28):
			var speed := (145 if storm else 28)+i%6*7
			var x := fposmod(i*757+clock*speed,3344)
			var y := 470+fposmod(i*317+clock*13,1200)+12*sin(clock+i)
			var pos := Vector2(x,y)
			if bounds.has_point(pos):
				draw_line(pos,pos+Vector2(17 if storm else 4,-2),Color(1,0.73,0.33,0.62),2)
		if storm:
			var origin := Vector2(1672,905)
			draw_set_transform(origin,clock*0.7)
			draw_texture_rect(preload("res://assets/shared/vfx/textures/twirl_01.png"),Rect2(-102,-102,204,204),false,Color("ffbf5160"))
			draw_set_transform(Vector2.ZERO)
	var sand: bool = map.get("egyptian")==true
	var fog_color := Color("f6b352") if sand else Color("b979ff")
	var mote_color := Color("fff2a6") if sand else Color("e5c4ff")
	for area in map.FOG:
		var local: bool = area.has_point(get_parent().get_node("Hero").global_position)
		if not get_viewport_rect().intersects(get_global_transform_with_canvas()*area):
			continue
		for i in [0,4,7][settings.detail]:
			var u := fposmod(clock*0.067+i*0.297,1.0)
			var at := Vector2(area.position.x+area.size.x*u,area.end.y-47+sin(i+clock)*14)
			draw_texture_rect(mist,Rect2(at-Vector2(83,57),Vector2(166,114)),false,Color(fog_color,sin(PI*u)*(0.13 if local else 0.34)))
		for i in 28:
			var x: float = area.position.x+20+fposmod(i*47+clock*14,area.size.x-40)
			var y: float = area.end.y-23-(i%4)*14+sin(clock+i)*7
			draw_circle(Vector2(x,y),29+i%4*6,Color(fog_color,0.06 if local else 0.135))
		for i in [0,8,16][settings.detail]:
			var t := fposmod(clock*0.32 + i*0.31,1.0)
			var p := Vector2(area.position.x+12+fposmod(i*71,area.size.x-24)+sin(clock+i)*6,area.end.y-10-t*80)
			draw_circle(p,1.8,Color(mote_color,sin(PI*t)*0.85))
		for edge in [area.position.x,area.end.x]:
			var base := Vector2(edge,area.end.y-4)
			var side := 1 if edge==area.position.x else -1
			draw_polyline(PackedVector2Array([base-Vector2(0,9),base,base+Vector2(side*24,0)]),mote_color,2)
