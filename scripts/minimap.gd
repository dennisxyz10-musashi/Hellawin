class_name Minimap
extends Control

const PORTRAITS = preload("res://scripts/interface_style.gd").PORTRAITS
const MAP_W := 3344.0
const MAP_H := 1880.0
const PAD := 6.0

const SELF := 99
const HERO := 98
const INK := Color("100d22")
const TEAMS := [Color("55dcff"),Color("ff647e"),Color("c58bff")]
var world

func _ready() -> void:
	custom_minimum_size = Vector2(234, 132)
	size = custom_minimum_size
	mouse_filter = Control.MOUSE_FILTER_IGNORE

func _process(_delta: float) -> void:
	if is_instance_valid(world):
		visible = not (world.overview or world.finished or world.get_node("Display/BuildMenu").visible)
		if visible:
			queue_redraw()

func map_to_mini(pos: Vector2) -> Vector2:
	var inner := size - Vector2(PAD * 2.0, PAD * 2.0)
	return Vector2(
		PAD + clampf(pos.x / MAP_W, 0.0, 1.0) * inner.x,
		PAD + clampf(pos.y / MAP_H, 0.0, 1.0) * inner.y
	)

func _known(unit,side: int) -> bool:
	if side==world.progress.local_team:
		return true
	if world.has_method("team_sees"):
		# O convidado usa apenas os dados que o anfitrião liberou.
		if not world.authority:
			return unit.visible
		return world.team_sees(world.progress.local_team,unit.position)
	return world.hero.visible and world.sees(world.hero.position,unit.position)

func visible_markers() -> Array:
	var markers := []
	if not is_instance_valid(world) or not is_instance_valid(world.hero):
		return markers
	for unit in world.units:
		if is_instance_valid(unit) and unit.hp>0 and _known(unit,unit.team):
			var icon := {"pos":map_to_mini(unit.position),"kind":unit.kind,"team":unit.team}
			if unit.is_structure():
				if unit.kind==world.Kind.CORE:
					icon.exposed = world.open_core(unit.team)
				icon.health = clampf(float(unit.hp)/maxi(1,unit.max_hp),0,1)
			markers.append(icon)
	for p in world.players_in_world():
		if p==world.hero or not p.visible or p.hp<=0:
			continue
		var side: int = world.progress.teams[p]
		if _known(p,side):
			markers.append({"pos":map_to_mini(p.position),"kind":HERO,"team":side,"kit":p.get_node("Combat").definition.kit})
	if world.hero.visible and world.skills.hp>0:
		markers.append({"pos":map_to_mini(world.hero.position),"kind":SELF,"team":world.progress.local_team,"kit":world.skills.hero.kit})
	return markers

func _draw() -> void:
	if not is_instance_valid(world) or not is_instance_valid(world.hero):
		return
	var bounds := Rect2(Vector2.ZERO,size)
	draw_rect(bounds,Color("100d22f2"))
	draw_rect(bounds,Color("79639b"),false,1.5)
	var font := ThemeDB.fallback_font
	draw_string(font,Vector2(10,19),"PHARAOH.EXE" if world.egyptian else "NEON GRAVEYARD",HORIZONTAL_ALIGNMENT_LEFT,-1,12,Color("e5def8"))
	draw_circle(Vector2(size.x-55,15),4,Color("ffd262"))
	draw_string(font,Vector2(size.x-46,19),"VOCÊ",HORIZONTAL_ALIGNMENT_LEFT,-1,11,Color("ffd262"))
	draw_line(Vector2(8,26),Vector2(size.x-8,26),Color("483960"))
	for y in world.FLOORS:
		draw_line(map_to_mini(Vector2(120,y)),map_to_mini(Vector2(MAP_W-120,y)),Color("695483"),3)
	for side in 2:
		var x: float = world._mirror(side,755)
		draw_line(map_to_mini(Vector2(x,720)),map_to_mini(Vector2(x,1620)),Color("524368"),2)
		draw_line(map_to_mini(Vector2(world._mirror(side,120),1180)),map_to_mini(Vector2(world._mirror(side,1240),1180)),Color("695483"),2)
	if world.egyptian:
		var sand := Color("ffc56f")
		for y in [1010,1320]:
			draw_line(map_to_mini(Vector2(1260,y)),map_to_mini(Vector2(2084,y)),sand,1.5)
		for x in [1025,1672,2319]:
			draw_line(map_to_mini(Vector2(x,720)),map_to_mini(Vector2(x,1620)),Color("68e9de92"),1.5)
		for x in [1536,1808]:
			draw_circle(map_to_mini(Vector2(x,1010)),2,INK)
	for fog in world.FOG:
		var tl := map_to_mini(fog.position)
		draw_rect(Rect2(tl,map_to_mini(fog.end)-tl),Color("ffad547a") if world.egyptian else Color("ac65fb7a"))
	var camera: Camera2D = world.hero.get_node("Camera2D")
	var half := get_viewport_rect().size/camera.zoom*0.5
	var center := camera.get_screen_center_position()
	var corner := map_to_mini(center-half)
	var frame := Rect2(corner,map_to_mini(center+half)-corner).intersection(Rect2(5,29,size.x-10,size.y-34))
	if frame.has_area():
		draw_rect(frame,Color("dfecff12"))
		draw_rect(frame,Color("dfecff70"),false,1)
	if not world.online_match:
		for home in world.camps:
			var point := map_to_mini(home)
			var remaining: float = world.camps[home]
			var ready := 1-clampf(remaining/maxf(0.01,world.rules.neutral_return),0,1)
			draw_circle(point,5,INK)
			draw_arc(point,4,-PI/2,-PI/2+TAU*ready,16,Color("ffcc79") if world.egyptian else Color("83fff0"),1.6,true)
	var faces := []
	for m in visible_markers():
		var col: Color = TEAMS[m.team]
		var pos: Vector2 = m.pos
		if m.has("health") and m.health<1.0:
			var bar := Rect2(pos-Vector2(6,11),Vector2(12,3))
			draw_rect(bar.grow(1),INK)
			draw_rect(bar,Color("49344e"))
			bar.size.x = maxf(1.0,roundf(12*m.health))
			draw_rect(bar,col)
		match m.kind:
			SELF,HERO:
				faces.push_front(m)
			world.Kind.CORE:
				if m.exposed:
					draw_arc(pos,9,0,TAU,28,Color("ffd262"),1.6,true)
				else:
					draw_texture_rect(preload("res://assets/shared/icons/lock.svg"),Rect2(pos-Vector2(7,7),Vector2(14,14)),false,col)
					continue
				draw_colored_polygon(PackedVector2Array([pos+Vector2.UP*7,pos+Vector2.RIGHT*6,pos+Vector2.DOWN*7,pos+Vector2.LEFT*6]),col)
				draw_circle(pos,2,INK)
			world.Kind.TOWER:
				draw_rect(Rect2(pos-Vector2(4,5),Vector2(8,10)),INK)
				draw_rect(Rect2(pos-Vector2(3,4),Vector2(6,8)),col)
			_:
				draw_circle(pos,3 if m.team==2 else 1.8,col)
	var occupied := []
	for face in faces:
		var point := _face_slot(face.pos,occupied)
		occupied.append(point)
		var color: Color = TEAMS[face.team]
		if point.distance_to(face.pos)>5:
			draw_line(face.pos,point,color,1.5)
			draw_circle(face.pos,2,color)
	# Desenha os retratos sobre todas as linhas, mantendo o jogador em primeiro plano.
	for i in range(faces.size()-1,-1,-1):
		var face: Dictionary = faces[i]
		var point: Vector2 = occupied[i]
		var color: Color = TEAMS[face.team]
		draw_circle(point,10,INK)
		draw_texture_rect(PORTRAITS[face.kit],Rect2(point-Vector2(8,8),Vector2(16,16)),false)
		draw_arc(point,10,0,TAU,24,color,1.6,true)
		if face.kind==SELF:
			draw_arc(point,12,0,TAU,24,Color("ffd262"),2,true)

func _face_slot(origin: Vector2, occupied: Array) -> Vector2:
	var point := origin.clamp(Vector2(13,40),size-Vector2(13,13)).round()
	for ring in 3:
		for direction in (1 if ring==0 else 8):
			var candidate := (point+Vector2.RIGHT.rotated(direction*PI/4)*ring*23).round()
			if not Rect2(12,38,size.x-23,size.y-49).has_point(candidate):
				continue
			var clear := true
			for taken in occupied:
				if candidate.distance_squared_to(taken)<22*22:
					clear = false
					break
			if clear:
				return candidate
	return point
